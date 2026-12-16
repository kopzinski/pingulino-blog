class AuthorMembership < ApplicationRecord
  belongs_to :author
  belongs_to :user

  validates :user_id, uniqueness: { scope: :author_id }
end
