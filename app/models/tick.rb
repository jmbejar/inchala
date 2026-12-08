class Tick < ApplicationRecord
  belongs_to :daily_log
  belongs_to :item

  validates :item_id, uniqueness: { scope: :daily_log_id }
end
