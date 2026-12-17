module ApplicationHelper
  CURRENCY_PREFIX = { "BRL" => "R$", "USD" => "US$", "EUR" => "€" }.freeze

  # Translated label for an enum value: enum_label(post, :status) => "Rascunho"
  def enum_label(record, attribute, value = nil)
    value ||= record.public_send(attribute)
    return if value.blank?
    model = record.is_a?(Class) ? record.model_name.i18n_key : record.model_name.i18n_key
    t("enums.#{model}.#{attribute}.#{value}", default: value.to_s.humanize)
  end

  # R$ 38 · R$ 49,90 · ARS 45.000 · US$ 95
  def money(amount, currency)
    return if amount.nil?
    precision = (amount % 1).zero? ? 0 : 2
    number = number_with_precision(amount, precision: precision, delimiter: ".", separator: ",")
    "#{CURRENCY_PREFIX.fetch(currency, currency)} #{number}"
  end

  # "jun/2026"
  def month_year(date)
    l(date, format: "%b/%Y").delete(".").downcase
  end
end
