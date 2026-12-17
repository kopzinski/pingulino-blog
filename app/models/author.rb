# Public byline that signs posts (e.g. Pingo). Several logins can write as the same author.
class Author < ApplicationRecord
  include Sluggable
  slug_from :name

  has_many :author_memberships, dependent: :destroy
  has_many :users, through: :author_memberships
  has_many :posts, dependent: :restrict_with_error
  has_one_attached :avatar

  validates :name, presence: true
  validates :slug, uniqueness: true
end
