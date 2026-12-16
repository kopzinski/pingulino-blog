class Post < ApplicationRecord
  include Sluggable
  # Enquanto não foi publicado, o endereço acompanha o título.
  slug_from :title, regenerate_if: -> { published_at.nil? && will_save_change_to_title? }

  belongs_to :author
  belongs_to :created_by, class_name: "User", inverse_of: :created_posts
  belongs_to :trip, optional: true
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags
  has_many :tips, dependent: :nullify
  has_many :post_stats, dependent: :delete_all
  has_many :useful_clicks, dependent: :delete_all
  has_rich_text :body
  has_one_attached :cover

  enum :kind, { story: "story", itinerary: "itinerary", guide: "guide" }, default: "story"
  enum :status, { draft: "draft", review: "review", published: "published", archived: "archived" }, default: "draft"
  enum :origin, { panel: "panel", claude: "claude" }, default: "panel"

  validates :title, presence: true
  validates :slug, uniqueness: true
  validates :published_at, presence: true, if: :published?

  scope :visible, -> { published.where(published_at: ..Time.current) }

  before_validation { self.published_at ||= Time.current if published? }

  # Posts que um usuário pode editar: admin vê todos; autor, os dos perfis em que escreve.
  def self.editable_by(user)
    user.admin? ? all : where(author_id: user.author_ids)
  end

  def tag_list = tags.map(&:name).join(", ")

  def tag_list=(value)
    names = value.to_s.split(",").map(&:strip).reject(&:blank?).uniq(&:downcase)
    self.tags = names.map { |name| Tag.find_by(slug: name.parameterize) || Tag.new(name: name) }
  end

  # Lugares citados no roteiro, na ordem em que aparecem.
  def itinerary_places
    return Place.none unless trip
    trip.stops.reorder("itinerary_days.position", "stops.position").includes(:place).filter_map(&:place).uniq
  end
end
