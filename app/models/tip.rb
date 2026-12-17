# "Dica do Pingo": a tip, warning or trivia. Linked to a place so it can resurface in other posts.
class Tip < ApplicationRecord
  include ActionText::Attachable

  belongs_to :place, optional: true
  belongs_to :post, optional: true

  enum :kind, { tip: "tip", warning: "warning", trivia: "trivia" }, default: "tip"

  validates :body, presence: true
end
