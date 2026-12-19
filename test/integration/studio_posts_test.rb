require "test_helper"

class StudioPostsTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @pingo = Author.create!(name: "Pingo")
    AuthorMembership.create!(author: @pingo, user: @user)
    @post = Post.create!(title: "Rascunho do Claude", author: @pingo, created_by: @user, origin: :claude)
  end

  test "studio requires login" do
    get studio_root_path
    assert_redirected_to new_session_path
  end

  test "lists posts from the user's bylines" do
    sign_in_as @user
    get studio_root_path
    assert_response :success
    assert_select "h2", text: "Rascunho do Claude"
  end

  test "a new post starts as a draft and opens the editor" do
    sign_in_as @user
    assert_difference -> { Post.count } do
      post studio_posts_path
    end
    new_post = Post.order(:id).last
    assert new_post.draft?
    assert new_post.panel?
    assert_redirected_to edit_studio_post_path(new_post)
  end

  test "autosave responds with JSON and keeps the status" do
    sign_in_as @user
    patch studio_post_path(@post, format: :json), params: { post: { title: "Pingo em Puerto Escarcha" } }
    assert_response :success
    assert_equal "pingo-em-puerto-escarcha", response.parsed_body["slug"]
    assert @post.reload.draft?
  end

  test "publishing needs an explicit action and puts the post on the blog" do
    sign_in_as @user
    patch studio_post_path(@post), params: { post: { title: "Pronto" }, transition: "publish" }
    assert @post.reload.published?
    get post_path(@post.slug)
    assert_response :success
  end

  test "drafts are not visible on the blog" do
    get post_path(@post.slug)
    assert_response :not_found
  end

  test "cannot edit a post from someone else's byline" do
    other = Author.create!(name: "Outra pessoa")
    foreign = Post.create!(title: "Alheio", author: other, created_by: users(:two))
    sign_in_as @user
    get edit_studio_post_path(foreign)
    assert_response :not_found
  end

  test "cannot switch the byline to an author you don't belong to" do
    other = Author.create!(name: "Outra pessoa")
    sign_in_as @user
    patch studio_post_path(@post, format: :json), params: { post: { author_id: other.id } }
    assert_equal @pingo, @post.reload.author
  end
end
