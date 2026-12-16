require "test_helper"

class PainelPostsTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @pingo = Author.create!(name: "Pingo")
    AuthorMembership.create!(author: @pingo, user: @user)
    @post = Post.create!(title: "Rascunho do Claude", author: @pingo, created_by: @user, origin: :claude)
  end

  test "painel exige login" do
    get painel_root_path
    assert_redirected_to new_session_path
  end

  test "lista os posts dos perfis do autor" do
    sign_in_as @user
    get painel_root_path
    assert_response :success
    assert_select "h2", text: "Rascunho do Claude"
  end

  test "novo post nasce como rascunho e abre o editor" do
    sign_in_as @user
    assert_difference -> { Post.count } do
      post painel_posts_path
    end
    novo = Post.order(:id).last
    assert novo.draft?
    assert novo.panel?
    assert_redirected_to edit_painel_post_path(novo)
  end

  test "salvamento automático responde JSON e não muda o status" do
    sign_in_as @user
    patch painel_post_path(@post, format: :json), params: { post: { title: "Pingo em Puerto Escarcha" } }
    assert_response :success
    assert_equal "pingo-em-puerto-escarcha", response.parsed_body["slug"]
    assert @post.reload.draft?
  end

  test "publicar exige clique explícito e coloca o post no blog" do
    sign_in_as @user
    patch painel_post_path(@post), params: { post: { title: "Pronto" }, transition: "publish" }
    assert @post.reload.published?
    get post_path(@post.slug)
    assert_response :success
  end

  test "rascunho não aparece no blog" do
    get post_path(@post.slug)
    assert_response :not_found
  end

  test "não edita post de perfil de outra pessoa" do
    other = Author.create!(name: "Outra pessoa")
    alheio = Post.create!(title: "Alheio", author: other, created_by: users(:two))
    sign_in_as @user
    get edit_painel_post_path(alheio)
    assert_response :not_found
  end

  test "não troca a assinatura para um perfil que não é seu" do
    other = Author.create!(name: "Outra pessoa")
    sign_in_as @user
    patch painel_post_path(@post, format: :json), params: { post: { author_id: other.id } }
    assert_equal @pingo, @post.reload.author
  end
end
