module PostsHelper
  OUTCOME_CLASSES = {
    "done" => "text-[#1d7a46]",
    "turned_back" => "bg-beak text-white",
    "next_time" => "bg-sand text-sand-ink"
  }.freeze

  def trip_period(trip)
    return unless trip.starts_on
    return l(trip.starts_on, format: "%-d de %B de %Y") unless trip.ends_on && trip.ends_on != trip.starts_on
    if trip.starts_on.month == trip.ends_on.month
      "#{trip.starts_on.day} a #{l(trip.ends_on, format: "%-d de %B de %Y")}"
    else
      "#{l(trip.starts_on, format: "%-d de %B")} a #{l(trip.ends_on, format: "%-d de %B de %Y")}"
    end
  end

  # "cerca de R$ 38 inteira", plus conversions at the trip's exchange rate when the currency is not BRL.
  def price_line(price)
    parts = []
    value = price.free? ? "grátis" : money(price.amount, price.currency)
    parts << [ (price.approximate? && !price.free? ? "cerca de " : ""), value ].join
    parts << price.label
    line = parts.join(" ")
    line = "#{line} (#{price.notes})" if price.notes.present? && !line.include?(price.notes.delete_prefix("grátis ").strip)

    if price.currency != "BRL" && !price.free?
      conversions = %w[USD BRL].excluding(price.currency).filter_map do |cur|
        converted = price.amount_in(cur)
        "≈ #{money(converted.round(0), cur)}" if converted
      end
      line += conversions.any? ? " · #{conversions.join(" · ")} pela cotação da viagem" : " · cotação não registrada"
    end
    line
  end

  def price_period(prices)
    dates = prices.map(&:observed_on).uniq
    return if dates.empty?
    months = dates.map { month_year(it) }.uniq
    months.one? ? months.first : "#{month_year(dates.min)} a #{month_year(dates.max)}"
  end

  def maps_link(place)
    url = place.maps_url.presence ||
          ("https://www.google.com/maps/search/?api=1&query=#{place.latitude},#{place.longitude}" if place.latitude && place.longitude)
    link_to "Ver no mapa", url, target: "_blank", rel: "noopener", class: "font-bold text-ice hover:underline" if url
  end
end
