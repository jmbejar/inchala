require "test_helper"

class SummaryTest < ActiveSupport::TestCase
  test "week totals" do
    travel_to Date.new(2026, 12, 9) do # miércoles
      mon = DailyLog.for(Date.new(2026, 12, 7))
      mon.update!(eggs_morning: 70, eggs_afternoon: 20)
      mon.close!
      tue = DailyLog.for(Date.new(2026, 12, 8))
      tue.update!(feed_kg_override: 9, price_per_kg: 30) # abierto: cuenta ración, no postura
      DailyLog.for(Date.new(2026, 11, 30)).update!(eggs_morning: 999) # otra semana

      s = Summary.week
      assert_equal 2, s.days_logged
      assert_equal 1, s.days_closed
      assert_in_delta 20.0, s.feed_kg
      assert_in_delta 220 + 270, s.feed_cost
      assert_equal 90, s.eggs
      assert_in_delta 90.0, s.laying_rate
      assert_in_delta 220.0 / 90, s.cost_per_egg
      assert_in_delta 220.0 / 90 * 30, s.cost_per_tray
    end
  end

  test "empty period" do
    s = Summary.month
    assert_nil s.laying_rate
    assert_nil s.cost_per_egg
    assert_equal 0, s.feed_kg
  end
end
