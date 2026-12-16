# Cliques que medem utilidade: abrir o mapa, o site do lugar, a reserva.
class UsefulClick < ApplicationRecord
  belongs_to :post
  belongs_to :place, optional: true

  enum :kind, { map: "map", website: "website", booking: "booking", instagram: "instagram" }, prefix: :to
end
