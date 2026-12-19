# Full-page screenshots of the main screens at desktop and mobile sizes.
# Usage: bin/pingo screenshots             (default pages)
#        bin/pingo screenshots /painel /   (only the given paths)
# Needs the app running; saves to tmp/screenshots. Messages are pt-BR for non-technical users.
desc "Take desktop and mobile screenshots of the blog"
task screenshots: :environment do
  abort "Os prints só rodam em desenvolvimento." unless Rails.env.development?

  require "capybara"
  require "capybara/cuprite"

  base_url = ENV.fetch("SCREENSHOT_URL", "http://localhost:#{ENV.fetch("PORT", 3000)}")
  email = ENV.fetch("SCREENSHOT_EMAIL", "admin@pingulino.test")
  password = ENV.fetch("SCREENSHOT_PASSWORD", ENV.fetch("SEED_ADMIN_PASSWORD", "pingulino-dev"))
  out = Rails.root.join("tmp/screenshots")
  FileUtils.mkdir_p(out)

  pages = ENV["SCREENSHOT_PAGES"].to_s.split.presence
  pages ||= begin
    post = Post.order(:id).first
    [ "/", "/painel", ("/painel/posts/#{post.id}/edit" if post), ("/painel/posts/#{post.id}/preview" if post) ].compact
  end

  sizes = { "desktop" => [ 1280, 900 ], "mobile" => [ 390, 844 ] }

  Capybara.register_driver(:screenshots) do |app|
    Capybara::Cuprite::Driver.new(app, headless: true, window_size: sizes["desktop"], process_timeout: 30,
                                       timeout: 20, browser_path: ENV["BROWSER_PATH"],
                                       browser_options: { "no-sandbox" => nil, "disable-dev-shm-usage" => nil })
  end
  Capybara.run_server = false
  Capybara.app_host = base_url
  session = Capybara::Session.new(:screenshots)

  session.visit "/session/new"
  session.fill_in "E-mail", with: email
  session.fill_in "Senha", with: password
  session.click_button "Entrar"
  unless session.has_no_current_path?("/session/new", wait: 15)
    abort "Não consegui entrar com #{email}. Confira a senha (SEED_ADMIN_PASSWORD)."
  end

  saved = []
  sizes.each do |label, (width, height)|
    session.current_window.resize_to(width, height)
    pages.each do |path|
      session.visit path
      sleep 0.8 # let web fonts and the editor finish loading
      name = path.delete_prefix("/").tr("/", "-").presence || "home"
      file = out.join("#{name}-#{label}.png")
      session.save_screenshot(file.to_s, full: true)
      saved << file.relative_path_from(Rails.root).to_s
    end
  end

  session.driver.quit
  puts saved
end
