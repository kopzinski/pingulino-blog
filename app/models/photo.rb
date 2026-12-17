class Photo < ApplicationRecord
  include ActionText::Attachable # can be embedded in the post body

  belongs_to :trip, optional: true
  belongs_to :place, optional: true
  has_one_attached :image

  validates :alt_text, presence: true
end
