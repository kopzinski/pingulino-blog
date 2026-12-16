require "test_helper"

class PostTest < ActiveSupport::TestCase
  setup do
    @author = Author.create!(name: "Pingo")
  end

  test "rascunho do Claude nasce como rascunho e com slug" do
    post = Post.create!(title: "Pingo em Puerto Escarcha", author: @author, created_by: users(:one), origin: :claude)
    assert post.draft?
    assert_equal "pingo-em-puerto-escarcha", post.slug
    assert_not_includes Post.visible, post
  end

  test "publicar preenche a data de publicação" do
    post = Post.create!(title: "Publicado", author: @author, created_by: users(:one), status: :published)
    assert post.published_at.present?
    assert_includes Post.visible, post
  end
end
