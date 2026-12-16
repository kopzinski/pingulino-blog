# "Dica do Pingo": dica, alerta ou curiosidade. Ligada ao lugar para reaparecer em outros posts.
class Tip < ApplicationRecord
  include ActionText::Attachable

  belongs_to :place, optional: true
  belongs_to :post, optional: true

  enum :kind, { tip: "tip", warning: "warning", trivia: "trivia" }, default: "tip"

  validates :body, presence: true
end
