require "test_helper"

class ExchangeRateTest < ActiveSupport::TestCase
  setup do
    @trip = Trip.create!(title: "Argentina 2026", main_currency: "ARS")
    @day = Date.new(2026, 3, 10)
    @trip.exchange_rates.create!(rate_on: @day, base_currency: "USD", quote_currency: "ARS", rate: 1230, kind: :blue)
    @trip.exchange_rates.create!(rate_on: @day, base_currency: "USD", quote_currency: "ARS", rate: 1150, kind: :official,
                                 reference_only: true)
    @trip.exchange_rates.create!(rate_on: @day, base_currency: "USD", quote_currency: "BRL", rate: 5.40, kind: :card)
    @rates = @trip.exchange_rates.to_a
  end

  test "converte pela cotação usada, ignorando a que é só referência" do
    usd = ExchangeRate.convert(45_000.to_d, from: "ARS", to: "USD", on: @day, rates: @rates)
    assert_in_delta 36.59, usd, 0.01
  end

  test "passa pelo dólar quando não há par direto" do
    brl = ExchangeRate.convert(45_000.to_d, from: "ARS", to: "BRL", on: @day, rates: @rates)
    assert_in_delta 197.56, brl, 0.01
  end

  test "usa a cotação mais recente até a data do preço" do
    @trip.exchange_rates.create!(rate_on: @day + 5, base_currency: "USD", quote_currency: "ARS", rate: 1300, kind: :blue)
    rates = @trip.exchange_rates.reload.to_a
    assert_in_delta 1230, 1 / ExchangeRate.factor("ARS", "USD", @day + 2, rates), 0.001
    assert_in_delta 1300, 1 / ExchangeRate.factor("ARS", "USD", @day + 6, rates), 0.001
  end

  test "sem cotação registrada não inventa valor" do
    assert_nil ExchangeRate.convert(10.to_d, from: "EUR", to: "BRL", on: @day, rates: @rates)
  end

  test "preço converte pela cotação da viagem" do
    park = Place.create!(name: "Parque nacional")
    price = Price.create!(place: park, trip: @trip, label: "estrangeiro", amount_cents: 4_500_000, currency: "ARS",
                          observed_on: @day)
    assert_in_delta 36.59, price.amount_in("USD"), 0.01
    assert_equal 45_000, price.amount_in("ARS")
  end
end
