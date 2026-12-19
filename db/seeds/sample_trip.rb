# FICTIONAL sample trip, for local development only. Run with: bin/rails db:seed (idempotent).
#
# Everything here is made up: the town of Puerto Escarcha, its places, hours, prices and exchange rates.
# It exists to exercise the data model (prices in a foreign currency, a manual exchange rate from the
# day of the trip, stops that did not work out, tips tied to places). Never put real trip data here.
# Record values stay in pt-BR because they are site content.
#
# Local login: admin@pingulino.test, password from SEED_ADMIN_PASSWORD or the default below.

ActiveRecord::Base.transaction do
  admin = User.find_or_initialize_by(email_address: "admin@pingulino.test")
  admin.update!(name: "Admin local", role: :admin, password: ENV.fetch("SEED_ADMIN_PASSWORD", "pingulino-dev"))

  pingo = Author.find_or_create_by!(slug: "pingo") do |a|
    a.name = "Pingo"
    a.bio = "Personagem de exemplo para desenvolvimento local."
    a.voice_guide = "Guia de voz de exemplo: primeira pessoa, tom leve, frases curtas e uma dica prática no fim de cada seção."
  end
  AuthorMembership.find_or_create_by!(author: pingo, user: admin)

  place = ->(name, parent: nil, kind: :spot, **attrs) do
    p = Place.find_or_initialize_by(parent: parent, slug: name.parameterize)
    p.update!(name: name, kind: kind, **attrs)
    p
  end

  argentina = place.("Argentina", kind: :country)
  lakes_region = place.("Região dos Lagos Gelados", parent: argentina, kind: :region)
  escarcha_town = place.("Puerto Escarcha", parent: lakes_region, kind: :city)
  brazil = place.("Brasil", kind: :country)
  hometown = place.("Cidade de Origem", parent: brazil, kind: :city)

  checked = Date.new(2026, 7, 11)
  spot = ->(name, category, **attrs) { place.(name, parent: escarcha_town, category: category, info_checked_on: checked, **attrs) }

  ice_museum = spot.("Museu do Gelo Azul", :museum, admission: :paid, hours_text: "Ter a dom, 10h às 18h")
  viewpoint = spot.("Mirante do Pinguim Torto", :viewpoint, admission: :free_access, vehicle: :four_by_four,
                  altitude_m: 1240, access_notes: "Estrada de rípio de 9 km. Com neve, só de 4x4 ou a pé.")
  cable_car = spot.("Teleférico Cerro Branco", :attraction, admission: :paid, hours_text: "Todos os dias, 9h às 17h",
                     payment_notes: "Só cartão na bilheteria.")
  cafe_la_foca = spot.("Café La Foca", :cafe, admission: :free_access, hours_text: "Todos os dias, 8h às 20h")
  steakhouse = spot.("Parrilla Dos Hielos", :restaurant, admission: :free_access, payment_notes: "Desconto pagando em espécie.")
  hostel = spot.("Hostel Iglú", :lodging)

  trip = Trip.find_or_initialize_by(slug: "exemplo-puerto-escarcha-2026")
  trip.update!(title: "Exemplo: Puerto Escarcha, inverno 2026", starts_on: Date.new(2026, 7, 10), ends_on: Date.new(2026, 7, 13),
               origin_place: hometown, transport_mode: :plane, occasion: "férias de inverno (exemplo)",
               party: "Pingo e família (exemplo)", main_currency: "ARS",
               summary: "Viagem fictícia de quatro dias, usada como dado de desenvolvimento.")

  # Manual rates "from the day of the trip" (made up). Notation: 1 base = rate quote.
  [
    [ Date.new(2026, 7, 10), "USD", "ARS", 1250, :official, false ],
    [ Date.new(2026, 7, 10), "USD", "ARS", 1310, :blue, true ],
    [ Date.new(2026, 7, 10), "USD", "BRL", 5.4, :official, false ]
  ].each do |on, base, quote, rate, kind, ref|
    ExchangeRate.find_or_initialize_by(trip: trip, rate_on: on, base_currency: base, quote_currency: quote, kind: kind)
                .update!(rate: rate, reference_only: ref)
  end

  days = [
    [ "Sexta: chegada e chocolate quente", escarcha_town, [
      [ :transport, "Voo até Puerto Escarcha", nil ],
      [ :lodging, "Check-in no Hostel Iglú", hostel ],
      [ :cafe, "Café La Foca", cafe_la_foca ]
    ] ],
    [ "Sábado: museu e teleférico", escarcha_town, [
      [ :museum, "Museu do Gelo Azul", ice_museum ],
      [ :visit, "Teleférico Cerro Branco", cable_car ],
      [ :meal, "Jantar na Parrilla Dos Hielos", steakhouse ]
    ] ],
    [ "Domingo: o mirante que ficou pra próxima", escarcha_town, [
      [ :visit, "Mirante do Pinguim Torto", viewpoint, { outcome: :turned_back, notes: "Neve na estrada, sem 4x4." } ],
      [ :cafe, "Café La Foca de novo", cafe_la_foca ]
    ] ],
    [ "Segunda: volta pra casa", nil, [
      [ :transport, "Voo de volta", hometown ]
    ] ]
  ]

  days.each.with_index(1) do |(title, overnight, stops), i|
    day = trip.itinerary_days.find_or_initialize_by(position: i)
    day.update!(title: title, date: trip.starts_on + (i - 1), overnight_place: overnight)
    stops.each.with_index(1) do |(kind, name, pl, extra), j|
      stop = day.stops.find_or_initialize_by(position: j)
      stop.update!(kind: kind, name: name, place: pl, **(extra || {}))
    end
  end

  [
    [ ice_museum, "inteira", 1_500_000, false, :per_person, nil ],
    [ ice_museum, "até 6 anos", 0, false, :per_person, "grátis até 6 anos" ],
    [ cable_car, "ida e volta", 3_200_000, true, :per_person, nil ],
    [ hostel, "quarto família", 9_000_000, false, :per_night, nil ]
  ].each do |pl, label, cents, approx, unit, notes|
    Price.find_or_initialize_by(place: pl, label: label, observed_on: checked).update!(
      trip: trip, amount_cents: cents, currency: "ARS", approximate: approx, unit: unit, source: :paid, notes: notes
    )
  end

  post = Post.find_or_initialize_by(slug: "exemplo-pingo-em-puerto-escarcha")
  post.update!(
    title: "Exemplo: Pingo em Puerto Escarcha",
    excerpt: "Post fictício de desenvolvimento, para testar o painel e a página pública.",
    kind: :itinerary, status: :draft, origin: :claude, author: pingo, created_by: admin, trip: trip,
    body: <<~HTML
      <p>Este é um post de exemplo, com viagem, lugares e preços inventados.</p>
      <h2>Sexta: chegada e chocolate quente</h2>
      <p>Chegamos no fim da tarde e fomos direto para o Café La Foca.</p>
    HTML
  )

  [
    [ :tip, "Leve pesos em espécie: a parrilla dá desconto.", steakhouse ],
    [ :warning, "A bilheteria do teleférico só aceita cartão.", cable_car ],
    [ :warning, "Com neve, deixe o mirante pra outro dia se não tiver 4x4.", viewpoint ],
    [ :trivia, "O museu tem uma parede de gelo de verdade.", ice_museum ]
  ].each do |kind, body, pl|
    Tip.find_or_create_by!(post: post, body: body) { |t| t.kind = kind; t.place = pl }
  end

  %w[Exemplo Inverno Avião].each do |name|
    PostTag.find_or_create_by!(post: post, tag: Tag.find_or_create_by!(name: name))
  end
end

puts "Sample seed ok: #{Place.count} places, #{Stop.count} stops, #{Price.count} prices, " \
     "#{ExchangeRate.count} exchange rates, #{Tip.count} tips, #{Post.count} post."
