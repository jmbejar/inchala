class DailyLog < ApplicationRecord
  has_many :ticks, dependent: :destroy
  has_many :items, through: :ticks

  validates :date, presence: true, uniqueness: true
  validates :hens_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :grams_per_hen, numericality: { only_integer: true, greater_than: 0 }
  validates :price_per_kg, numericality: { greater_than_or_equal_to: 0 }
  validates :feed_kg_override, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :eggs_morning, :eggs_afternoon, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  scope :closed, -> { where.not(closed_at: nil) }
  scope :between, ->(range) { where(date: range) }
  scope :before, ->(date) { where(date: ...date) }

  normalizes :feed_kg_override, with: ->(v) { v.presence }

  def self.for(date)
    find_by(date:) || begin
      s = Setting.current
      create!(date:, hens_count: s.hens_count, grams_per_hen: s.grams_per_hen, price_per_kg: s.price_per_kg)
    end
  rescue ActiveRecord::RecordNotUnique
    find_by!(date:)
  end

  def calculated_feed_kg
    hens_count * grams_per_hen / 1000.0
  end

  def feed_kg
    (feed_kg_override || calculated_feed_kg).to_f
  end

  def feed_overridden?
    feed_kg_override.present?
  end

  def feed_cost
    feed_kg * price_per_kg.to_f
  end

  def eggs_total
    return nil if eggs_morning.nil? && eggs_afternoon.nil?
    eggs_morning.to_i + eggs_afternoon.to_i
  end

  def laying_rate
    return nil if eggs_total.nil? || hens_count.zero?
    eggs_total * 100.0 / hens_count
  end

  def closed?
    closed_at.present?
  end

  def close!
    update!(closed_at: Time.current)
  end

  def reopen!
    update!(closed_at: nil)
  end

  def ticked?(item)
    tick_item_ids.include?(item.id)
  end

  def tick_item_ids
    @tick_item_ids ||= ticks.map(&:item_id)
  end

  def toggle!(item, on)
    if on
      ticks.find_or_create_by!(item:)
    else
      ticks.where(item:).destroy_all
    end
    @tick_item_ids = nil
    ticks.reset
  end
end
