class Trip < ApplicationRecord
  include Sluggable
  slug_from :title

  belongs_to :origin_place, class_name: "Place", optional: true
  has_many :itinerary_days, -> { order(:position) }, dependent: :destroy, inverse_of: :trip
  has_many :stops, through: :itinerary_days
  has_many :posts, dependent: :nullify
  has_many :photos, dependent: :nullify
  has_many :prices, dependent: :nullify
  has_many :exchange_rates, dependent: :destroy
  has_one_attached :cover

  enum :transport_mode, { car: "car", plane: "plane", bus: "bus", mixed: "mixed" }, prefix: true

  validates :title, presence: true
  validates :slug, uniqueness: true
  validates :main_currency, format: { with: /\A[A-Z]{3}\z/ }
  validate :ends_after_start

  private

  def ends_after_start
    errors.add(:ends_on, "deve ser depois do início") if starts_on && ends_on && ends_on < starts_on
  end
end
