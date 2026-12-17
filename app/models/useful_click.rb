# Clicks that measure usefulness: opening the map, the place's website, the booking link.
class UsefulClick < ApplicationRecord
  belongs_to :post
  belongs_to :place, optional: true

  enum :kind, { map: "map", website: "website", booking: "booking", instagram: "instagram" }, prefix: :to
end
