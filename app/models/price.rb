# An observed price: always in the currency it was charged in, with date and source.
class Price < ApplicationRecord
  belongs_to :place, optional: true
  belongs_to :trip, optional: true
  belongs_to :stop, optional: true

  enum :unit, { per_person: "per_person", per_group: "per_group", per_night: "per_night", per_vehicle: "per_vehicle" },
       default: "per_person"
  enum :source, { paid: "paid", official_site: "official_site", on_site_sign: "on_site_sign", estimate: "estimate",
                  reported: "reported" }, default: "paid"

  validates :label, :observed_on, presence: true
  validates :amount_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :currency, format: { with: /\A[A-Z]{3}\z/ }
  validate { errors.add(:base, :place_or_stop_required) if place_id.nil? && stop_id.nil? }

  before_validation { self.trip ||= stop&.trip }

  def amount = amount_cents.to_d / 100
  def free? = amount_cents.zero?

  # Amount in another currency using the trip's recorded rate (never today's rate).
  def amount_in(currency)
    return amount if currency == self.currency
    return unless trip
    ExchangeRate.convert(amount, from: self.currency, to: currency, on: observed_on, rates: trip.exchange_rates.to_a)
  end

  def stale?(today: Date.current) = observed_on < today - 12.months
end
