# Parámetros actuales (fila única). Cada día guarda una copia de estos valores.
class Setting < ApplicationRecord
  validates :hens_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :grams_per_hen, numericality: { only_integer: true, greater_than: 0 }
  validates :price_per_kg, numericality: { greater_than_or_equal_to: 0 }
  validates :eggs_per_tray, numericality: { only_integer: true, greater_than: 0 }

  after_update_commit :propagate_to_open_today

  def self.current
    first_or_create!
  end

  def daily_feed_kg
    hens_count * grams_per_hen / 1000.0
  end

  private
    # Si se cambian los parámetros, el día de hoy (si está abierto) toma los nuevos valores.
    def propagate_to_open_today
      log = DailyLog.find_by(date: Date.current, closed_at: nil)
      log&.update!(hens_count:, grams_per_hen:, price_per_kg:)
    end
end
