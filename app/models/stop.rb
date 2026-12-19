# Each thing done (or attempted) on a day of the trip.
class Stop < ApplicationRecord
  belongs_to :itinerary_day
  belongs_to :place, optional: true
  has_many :prices, dependent: :nullify
  has_one :trip, through: :itinerary_day

  enum :kind, { visit: "visit", museum: "museum", meal: "meal", cafe: "cafe", shopping: "shopping",
                lodging: "lodging", transport: "transport", event: "event" }, default: "visit"
  enum :outcome, { done: "done", turned_back: "turned_back", next_time: "next_time" }, default: "done"

  validates :name, presence: true
  validates :position, presence: true, numericality: { greater_than: 0 }
end
