# Gera o slug a partir de um atributo (title/name) quando estiver em branco.
module Sluggable
  extend ActiveSupport::Concern

  class_methods do
    def slug_from(attribute)
      before_validation { self.slug = send(attribute).to_s.parameterize if slug.blank? }
      validates :slug, presence: true, format: { with: /\A[a-z0-9-]+\z/ }
    end
  end

  def to_param = slug
end
