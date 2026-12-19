require "application_system_test_case"

class StudioWritingTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
    @author = Author.create!(name: "Pingo")
    AuthorMembership.create!(author: @author, user: @user)
  end

  test "an author creates a draft, autosave keeps it, and it stays off the blog" do
    sign_in_through_form @user

    click_button "Novo post"
    assert_text "Rascunho"

    find("[name='post[title]']").set("Pingo testa o salvamento")

    post = Post.order(:id).last
    assert wait_until { post.reload.title == "Pingo testa o salvamento" }, "autosave did not persist the title"
    assert post.draft?

    visit post_path(post.slug)
    assert_no_text "Pingo testa o salvamento"
  end

  private

  def wait_until(timeout: 10)
    deadline = Time.current + timeout
    until (result = yield)
      return false if Time.current > deadline
      sleep 0.2
    end
    result
  end
end
