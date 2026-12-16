class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    @posts = Post.visible.order(published_at: :desc).includes(:author).limit(12)
  end
end
