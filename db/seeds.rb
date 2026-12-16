# Seeds do Pingulino.
#
# Em desenvolvimento e teste: carrega a viagem de EXEMPLO FICTÍCIA de db/seeds/exemplo.rb
# (lugares, preços e cotações inventados). Conteúdo real de viagens nunca entra no repositório.
#
# Em produção (o db:prepare roda os seeds num banco novo): não cria dados de exemplo nem senha padrão.
# Só cria o primeiro admin se ADMIN_EMAIL e ADMIN_PASSWORD estiverem definidos no ambiente.

if Rails.env.local?
  load Rails.root.join("db/seeds/exemplo.rb")
elsif ENV["ADMIN_EMAIL"].present? && ENV["ADMIN_PASSWORD"].present?
  User.find_or_create_by!(email_address: ENV["ADMIN_EMAIL"]) do |u|
    u.name = ENV.fetch("ADMIN_NAME", "Admin")
    u.role = :admin
    u.password = ENV["ADMIN_PASSWORD"]
  end
  puts "Admin de produção garantido."
else
  puts "Seeds de produção: nada a fazer (defina ADMIN_EMAIL e ADMIN_PASSWORD para criar o primeiro admin)."
end
