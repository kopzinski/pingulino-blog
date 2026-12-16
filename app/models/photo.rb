class Photo < ApplicationRecord
  include ActionText::Attachable # pode ser incorporada no texto do post

  belongs_to :trip, optional: true
  belongs_to :place, optional: true
  has_one_attached :image

  validates :alt_text, presence: true
end
