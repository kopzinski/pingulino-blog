class Post < ApplicationRecord
  include Sluggable
  slug_from :title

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
end
