require "test_helper"

class DailyLogTest < ActiveSupport::TestCase
  test "for snapshots current settings" do
    log = DailyLog.for(Date.current)
    assert_equal [ 100, 110, 20 ], [ log.hens_count, log.grams_per_hen, log.price_per_kg.to_i ]
    assert_in_delta 11.0, log.feed_kg
    assert_in_delta 220.0, log.feed_cost
  end

  test "manual feed override wins and blank clears it" do
    log = DailyLog.for(Date.current)
    log.update!(feed_kg_override: "12.5")
    assert_in_delta 12.5, log.feed_kg
    log.update!(feed_kg_override: "")
    assert_in_delta 11.0, log.feed_kg
  end

  test "price changes keep past days and update today" do
    past = DailyLog.for(Date.yesterday)
    today = DailyLog.for(Date.current)
    Setting.current.update!(price_per_kg: 30)
    assert_equal 20, past.reload.price_per_kg.to_i
    assert_equal 30, today.reload.price_per_kg.to_i
  end

  test "closed today is not touched by settings" do
    today = DailyLog.for(Date.current)
    today.update!(eggs_morning: 1)
    today.close!
    Setting.current.update!(price_per_kg: 30)
    assert_equal 20, today.reload.price_per_kg.to_i
  end

  test "eggs and laying rate" do
    log = DailyLog.for(Date.current)
    assert_nil log.eggs_total
    log.update!(eggs_morning: 60, eggs_afternoon: 20)
    assert_equal 80, log.eggs_total
    assert_in_delta 80.0, log.laying_rate
  end

  test "toggle ticks" do
    log = DailyLog.for(Date.current)
    log.toggle!(items(:oregano), true)
    log.toggle!(items(:oregano), true)
    assert_equal 1, log.ticks.count
    assert log.ticked?(items(:oregano))
    log.toggle!(items(:oregano), false)
    assert_not log.ticked?(items(:oregano))
  end
end
