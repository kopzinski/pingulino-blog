# Pingulino seeds.
#
# Development and test: loads the FICTIONAL sample trip from db/seeds/sample_trip.rb
# (invented places, prices and exchange rates). Real trip content never goes into the repository.
#
# Production (db:prepare runs seeds on a fresh database): no sample data and no default password.
# The first admin is created only when ADMIN_EMAIL and ADMIN_PASSWORD are set.

if Rails.env.local?
  load Rails.root.join("db/seeds/sample_trip.rb")
elsif ENV["ADMIN_EMAIL"].present? && ENV["ADMIN_PASSWORD"].present?
  User.find_or_create_by!(email_address: ENV["ADMIN_EMAIL"]) do |u|
    u.name = ENV.fetch("ADMIN_NAME", "Admin")
    u.role = :admin
    u.password = ENV["ADMIN_PASSWORD"]
  end
  puts "Production admin ensured."
else
  puts "Production seeds: nothing to do (set ADMIN_EMAIL and ADMIN_PASSWORD to create the first admin)."
end
