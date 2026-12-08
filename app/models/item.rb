# Algo que se puede tildar en el día: suplemento, tarea de limpieza/parcela o control.
class Item < ApplicationRecord
  KINDS = {
    "supplement" => "Suplementos y prevención",
    "chore" => "Limpieza y parcela",
    "control" => "Controles"
  }.freeze

  has_many :ticks, dependent: :destroy
  has_many :daily_logs, through: :ticks

  validates :name, presence: true
  validates :kind, inclusion: { in: KINDS.keys }
  validates :frequency_days, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position, :id) }
  KINDS.each_key { |k| scope k.pluralize, -> { where(kind: k) } }

  before_create { self.position = (Item.where(kind:).maximum(:position) || 0) + 1 if position.zero? }

  def kind_label = KINDS[kind]

  # Última fecha en que se tildó (opcionalmente hasta una fecha dada).
  def last_done_on(until_date = Date.current)
    daily_logs.where(date: ..until_date).maximum(:date)
  end

  def days_since(on = Date.current)
    last = last_done_on(on)
    last && (on - last).to_i
  end

  # :never, :ok, :soon (falta 1 día o menos), :due (vencida)
  def status(on = Date.current)
    return :ok unless frequency_days
    d = days_since(on)
    return :never if d.nil?
    return :due if d >= frequency_days
    return :soon if frequency_days - d <= 1
    :ok
  end

  def days_left(on = Date.current)
    d = days_since(on)
    frequency_days && d && frequency_days - d
  end
end
