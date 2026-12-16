class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :author_memberships, dependent: :destroy
  has_many :authors, through: :author_memberships
  has_many :created_posts, class_name: "Post", foreign_key: :created_by_id, inverse_of: :created_by

  enum :role, { admin: "admin", author: "author" }, default: "author"

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true
end
