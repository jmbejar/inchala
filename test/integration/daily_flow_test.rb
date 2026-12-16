require "test_helper"

class DailyFlowTest < ActionDispatch::IntegrationTest
  test "requires login" do
    get root_path
    assert_redirected_to new_session_path
  end

  test "daily routine" do
    sign_in_as users(:one)

    get root_path
    assert_response :success
    assert_select "h1", "Hoy"
    assert_select ".alert", /Cambio de parcela/
    assert_equal 0, DailyLog.count # solo mirar no crea el día

    post day_ticks_path(Date.current), params: { item_id: items(:oregano).id, on: "1" }
    assert_redirected_to day_path(Date.current)
    log = DailyLog.find_by!(date: Date.current)
    assert log.ticked?(items(:oregano))

    patch day_path(Date.current), params: { daily_log: { water_ok: "1", notes: "Todo bien" } }
    assert log.reload.water_ok

    post close_day_path(Date.current), params: { daily_log: { eggs_morning: "", eggs_afternoon: "" } }
    assert log.reload.closed?
    assert_equal 0, log.eggs_total

    post reopen_day_path(Date.current)
    assert_not log.reload.closed?

    post close_day_path(Date.current), params: { daily_log: { eggs_morning: "50", eggs_afternoon: "10" } }
    assert log.reload.closed?
    assert_equal 60, log.eggs_total

    post reopen_day_path(Date.current)
    assert_not log.reload.closed?

    get days_path
    assert_response :success
    get summary_path
    assert_response :success
    get summary_path(fecha: "2026-01-01")
    assert_response :success
  end

  test "future and invalid dates go home" do
    sign_in_as users(:one)
    get day_path(Date.current + 1)
    assert_redirected_to root_path
    get "/dias/nope"
    assert_redirected_to root_path
  end

  test "settings and items" do
    sign_in_as users(:one)
    get edit_settings_path
    assert_response :success

    patch settings_path, params: { setting: { hens_count: 120, grams_per_hen: 100, price_per_kg: "25.5", eggs_per_tray: 30 } }
    assert_equal 120, Setting.current.hens_count

    post items_path, params: { item: { name: "Ajo", kind: "supplement" } }
    ajo = Item.find_by!(name: "Ajo")

    patch item_path(items(:parcela)), params: { item: { frequency_days: 10 } }
    assert_equal 10, items(:parcela).reload.frequency_days

    delete item_path(ajo)
    assert_not Item.exists?(ajo.id)

    DailyLog.for(Date.current).toggle!(items(:oregano), true)
    delete item_path(items(:oregano))
    assert_not items(:oregano).reload.active
  end
end
