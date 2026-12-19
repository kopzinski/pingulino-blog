class PostsController < ApplicationController
  allow_unauthenticated_access

  def show
    post = Post.visible.find_by!(slug: params[:slug])
    render locals: { post: post, preview: false }
  end
end
