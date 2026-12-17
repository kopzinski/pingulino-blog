require "test_helper"

class PriceTest < ActiveSupport::TestCase
  setup do
    @trip = Trip.create!(title: "Sample trip", main_currency: "ARS")
    @day = Date.new(2026, 7, 10)
    @trip.exchange_rates.create!(rate_on: @day, base_currency: "USD", quote_currency: "ARS", rate: 1250, kind: :official)
    @trip.exchange_rates.create!(rate_on: @day, base_currency: "USD", quote_currency: "BRL", rate: 5.4, kind: :official)
    @place = Place.create!(name: "Sample museum", category: :museum)
  end

  test "stores the amount in cents and in the original currency" do
    price = Price.create!(place: @place, trip: @trip, label: "inteira", amount_cents: 1_500_000, currency: "ARS", observed_on: @day)
    assert_equal "ARS", price.reload.currency
    assert_equal 1_500_000, price.amount_cents
    assert_equal BigDecimal("15000"), price.amount
  end

  test "converts with the trip's rate, not a current one" do
    price = Price.new(place: @place, trip: @trip, label: "inteira", amount_cents: 1_250_000, currency: "ARS", observed_on: @day)
    assert_equal BigDecimal("10"), price.amount_in("USD")
    assert_in_delta 54, price.amount_in("BRL"), 0.001
    assert_equal price.amount, price.amount_in("ARS")
  end

  test "returns nil without a trip to take the rate from" do
    price = Price.new(place: @place, label: "inteira", amount_cents: 100, currency: "ARS", observed_on: @day)
    assert_nil price.amount_in("USD")
  end

  test "needs a place or a stop" do
    price = Price.new(label: "inteira", amount_cents: 100, currency: "BRL", observed_on: @day)
    assert_not price.valid?
    assert_includes price.errors[:base], "precisa de um lugar ou de uma parada"
  end

  test "goes stale after 12 months" do
    price = Price.new(observed_on: Date.new(2025, 1, 1))
    assert price.stale?(today: Date.new(2026, 6, 1))
  end
end
