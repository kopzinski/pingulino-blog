class ItineraryDay < ApplicationRecord
  belongs_to :trip
  belongs_to :overnight_place, class_name: "Place", optional: true
  has_many :stops, -> { order(:position) }, dependent: :destroy, inverse_of: :itinerary_day
  has_rich_text :notes

  validates :position, presence: true, numericality: { greater_than: 0 }, uniqueness: { scope: :trip_id }
end
