require "test_helper"
require "capybara/cuprite"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  # Cuprite drives Chrome over CDP (no chromedriver). BROWSER_PATH points to Chromium in Docker;
  # on CI runners Cuprite finds the preinstalled Chrome on its own.
  driven_by :cuprite, screen_size: [ 1280, 900 ], options: {
    browser_path: ENV["BROWSER_PATH"], process_timeout: 30, timeout: 15,
    browser_options: { "no-sandbox" => nil, "disable-dev-shm-usage" => nil }
  }

  def sign_in_through_form(user, password: "password")
    visit new_session_path
    fill_in "E-mail", with: user.email_address
    fill_in "Senha", with: password
    click_button "Entrar"
    assert_current_path studio_root_path
  end
end
