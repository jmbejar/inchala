module ApplicationHelper
  def kg(value, precision: 1)
    "#{number_with_precision(value, precision:, strip_insignificant_zeros: true)} kg"
  end

  def money(value, precision: 0)
    return "—" if value.nil?
    number_to_currency(value, precision:)
  end

  def percent(value)
    return "—" if value.nil?
    number_to_percentage(value, precision: 1, strip_insignificant_zeros: true)
  end

  # Línea bajo el título, sin repetir lo que ya dice: "Hoy" y "Ayer" llevan la fecha
  # completa; los demás días continúan el título ("Domingo 6" + "de diciembre").
  def day_subtitle(date, closed:)
    when_text =
      if date == Date.current || date == Date.yesterday
        l(date, format: :long)
      else
        "de #{l(date, format: "%B")}#{" de #{date.year}" unless date.year == Date.current.year}"
      end
    "#{when_text} · #{closed ? "Cerrado" : "Abierto"}"
  end

  def day_title(date)
    return "Hoy" if date == Date.current
    return "Ayer" if date == Date.yesterday
    l(date, format: "%A %-d").capitalize
  end

  def days_ago_text(days)
    case days
    when nil then "nunca"
    when 0 then "hoy"
    when 1 then "ayer"
    else "hace #{days} días"
    end
  end

  def chore_status_text(item, on)
    case item.status(on)
    when :never then "Sin registro"
    when :due
      late = item.days_since(on) - item.frequency_days
      late.zero? ? "Toca hoy" : "Atrasada #{late} #{"día".pluralize(late)}"
    when :soon then "Toca mañana"
    else "Faltan #{item.days_left(on)} días"
    end
  end
end
