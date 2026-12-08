require "test_helper"

class ItemTest < ActiveSupport::TestCase
  setup { @item = items(:parcela) }

  test "never done" do
    assert_equal :never, @item.status
    assert_nil @item.days_since
  end

  test "status follows frequency" do
    DailyLog.for(Date.current - 3).toggle!(@item, true)
    assert_equal 3, @item.days_since
    assert_equal :ok, @item.status

    assert_equal :soon, @item.status(Date.current + 3)
    assert_equal :due, @item.status(Date.current + 4)
    assert_equal :due, @item.status(Date.current + 10)
  end

  test "done today resets counter" do
    DailyLog.for(Date.current).toggle!(@item, true)
    assert_equal 0, @item.days_since
    assert_equal :ok, @item.status
  end

  test "items without frequency are always ok" do
    assert_equal :ok, items(:oregano).status
  end
end
