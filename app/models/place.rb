# Destination tree (country > state > region > city > spot) plus the place's practical info card.
class Place < ApplicationRecord
  include Sluggable
  slug_from :name, scope: :parent_id

  belongs_to :parent, class_name: "Place", optional: true
  has_many :children, class_name: "Place", foreign_key: :parent_id, dependent: :restrict_with_error, inverse_of: :parent
  has_many :stops, dependent: :nullify
  has_many :prices, dependent: :destroy
  has_many :tips, dependent: :nullify
  has_many :photos, dependent: :nullify

  enum :kind, { country: "country", state: "state", region: "region", city: "city", spot: "spot" }, default: "spot"
  enum :category, { museum: "museum", park: "park", viewpoint: "viewpoint", cafe: "cafe", restaurant: "restaurant",
                    shop: "shop", lodging: "lodging", event: "event", attraction: "attraction" }, prefix: true
  enum :vehicle, { any: "any", four_by_four: "four_by_four", on_foot: "on_foot" }, prefix: true
  enum :admission, { free_access: "free_access", free: "free", paid: "paid", unknown: "unknown" }, prefix: true, default: "unknown"

  validates :name, presence: true
  validates :slug, uniqueness: { scope: :parent_id }
  validates :latitude, numericality: { in: -90..90 }, allow_nil: true
  validates :longitude, numericality: { in: -180..180 }, allow_nil: true

  before_validation :extract_coordinates_from_maps_url

  # Brasil › Tocantins › Jalapão
  def ancestors
    parent ? parent.ancestors + [ parent ] : []
  end

  def path = (ancestors + [ self ]).map(&:slug).join("/")

  def info_stale?(today: Date.current) = info_checked_on.present? && info_checked_on < today - 12.months

  # Accepts Google Maps links with "@lat,lng" or "!3dlat!4dlng" (the latter is the exact pin of the place).
  def self.coordinates_from_maps_url(url)
    return if url.blank?
    if (m = url.match(/!3d(-?\d+\.\d+)!4d(-?\d+\.\d+)/)) || (m = url.match(/@(-?\d+\.\d+),(-?\d+\.\d+)/)) ||
       (m = url.match(/[?&](?:q|ll|query)=(-?\d+\.\d+),\s*(-?\d+\.\d+)/))
      [ m[1].to_d, m[2].to_d ]
    end
  end

  private

  def extract_coordinates_from_maps_url
    return unless maps_url_changed? && latitude.blank? && longitude.blank?
    self.latitude, self.longitude = self.class.coordinates_from_maps_url(maps_url)
  end
end
