# Cotação registrada à mão para a viagem. 1 base = rate quote
# (ex.: base USD, quote ARS, rate 1230 => 1 dólar = 1.230 pesos).
class ExchangeRate < ApplicationRecord
  belongs_to :trip

  enum :kind, { official: "official", blue: "blue", card: "card", exchange_house: "exchange_house" }, default: "official"

  validates :rate_on, presence: true
  validates :base_currency, :quote_currency, format: { with: /\A[A-Z]{3}\z/ }
  validates :rate, numericality: { greater_than: 0 }
  validate { errors.add(:quote_currency, "deve ser diferente da base") if base_currency == quote_currency }

  scope :usable, -> { where(reference_only: false) }

  # Converte amount de `from` para `to` usando só as cotações da viagem.
  # Usa a cotação mais recente até a data (ou a primeira depois, se não houver anterior)
  # e passa pelo dólar quando não existe par direto. Retorna nil se não houver cotação.
  def self.convert(amount, from:, to:, on:, rates:)
    return amount if from == to
    direct = factor(from, to, on, rates)
    return amount * direct if direct

    via = (rates.flat_map { [ it.base_currency, it.quote_currency ] }.uniq - [ from, to ])
    via.sort_by! { it == "USD" ? 0 : 1 }
    via.each do |mid|
      a = factor(from, mid, on, rates)
      b = a && factor(mid, to, on, rates)
      return amount * a * b if b
    end
    nil
  end

  def self.factor(from, to, on, rates)
    candidates = rates.select do |r|
      !r.reference_only && [ r.base_currency, r.quote_currency ].sort == [ from, to ].sort
    end
    rate = candidates.select { it.rate_on <= on }.max_by(&:rate_on) || candidates.min_by(&:rate_on)
    return unless rate
    rate.base_currency == from ? rate.rate : 1 / rate.rate
  end
end
