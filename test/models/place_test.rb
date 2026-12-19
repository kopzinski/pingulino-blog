require "test_helper"

class PlaceTest < ActiveSupport::TestCase
  test "extracts the exact pin from a Google Maps link" do
    url = "https://www.google.com/maps/place/X/@-26.74,-49.17,15z/data=!3m1!4b1!4m6!3m5!1s0x0:0x0!8m2!3d-26.7412345!4d-49.1765432"
    place = Place.create!(name: "Museu", maps_url: url)
    assert_equal BigDecimal("-26.7412345"), place.latitude
    assert_equal BigDecimal("-49.1765432"), place.longitude
  end

  test "falls back to @lat,lng when there is no pin" do
    assert_equal [ BigDecimal("-26.74"), BigDecimal("-49.17") ], Place.coordinates_from_maps_url("https://maps.google.com/@-26.74,-49.17,15z")
  end

  test "builds the tree path" do
    br = Place.create!(name: "Brasil", kind: :country)
    sc = Place.create!(name: "Santa Catarina", kind: :state, parent: br)
    city = Place.create!(name: "Puerto Escarcha", kind: :city, parent: sc)
    assert_equal "brasil/santa-catarina/puerto-escarcha", city.path
  end

  test "info goes stale after 12 months" do
    assert Place.new(info_checked_on: Date.new(2025, 1, 1)).info_stale?(today: Date.new(2026, 6, 1))
    assert_not Place.new(info_checked_on: Date.new(2026, 1, 1)).info_stale?(today: Date.new(2026, 6, 1))
  end
end
