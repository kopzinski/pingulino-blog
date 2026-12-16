class Tag < ApplicationRecord
  include Sluggable
  slug_from :name

  has_many :post_tags, dependent: :destroy
  has_many :posts, through: :post_tags

  validates :name, presence: true
  validates :slug, uniqueness: true
end
