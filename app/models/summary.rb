# Resumen de un período (semana o mes).
# Ración y gasto: todos los días registrados. Postura y costo por huevo: solo días cerrados.
class Summary
  attr_reader :range, :label

  def self.week(date = Date.current)
    new(date.beginning_of_week..date.end_of_week, "Semana del #{I18n.l(date.beginning_of_week, format: :short)}")
  end

  def self.month(date = Date.current)
    new(date.beginning_of_month..date.end_of_month, I18n.l(date, format: :month).capitalize)
  end

  def initialize(range, label)
    @range = range
    @label = label
  end

  def logs
    @logs ||= DailyLog.between(range).where(date: ..Date.current).order(:date).to_a
  end

  def closed_logs = logs.select(&:closed?)
  def days_logged = logs.size
  def days_closed = closed_logs.size
  def feed_kg = logs.sum(&:feed_kg)
  def feed_cost = logs.sum(&:feed_cost)
  def eggs = closed_logs.sum { _1.eggs_total.to_i }
  def hen_days = closed_logs.sum(&:hens_count)

  def laying_rate
    hen_days.zero? ? nil : eggs * 100.0 / hen_days
  end

  def cost_per_egg
    return nil if eggs.zero?
    closed_logs.sum(&:feed_cost) / eggs
  end

  def cost_per_tray
    cost_per_egg && cost_per_egg * Setting.current.eggs_per_tray
  end

  def trays
    eggs.to_f / Setting.current.eggs_per_tray
  end

  def avg_eggs_per_day
    days_closed.zero? ? nil : eggs.to_f / days_closed
  end
end
