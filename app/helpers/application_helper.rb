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
