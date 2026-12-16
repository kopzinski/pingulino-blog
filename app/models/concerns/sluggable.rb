# Gera o slug a partir de um atributo (title/name) e garante que não repete.
module Sluggable
  extend ActiveSupport::Concern

  class_methods do
    # slug_from :title, scope: :parent_id, regenerate_if: -> { ... }
    def slug_from(attribute, scope: nil, regenerate_if: nil)
      before_validation do
        regenerate = regenerate_if && instance_exec(&regenerate_if)
        assign_unique_slug(send(attribute), scope) if slug.blank? || regenerate
      end
      validates :slug, presence: true, format: { with: /\A[a-z0-9-]+\z/ }
    end
  end

  private

  def assign_unique_slug(source, scope)
    base = source.to_s.parameterize.presence || "sem-titulo"
    candidate = base
    n = 1
    relation = self.class.where.not(id: id)
    relation = relation.where(scope => self[scope]) if scope
    candidate = "#{base}-#{n += 1}" while relation.exists?(slug: candidate)
    self.slug = candidate
  end
end
