require "test_helper"

class FoldingTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "sections start open and fold once done" do
    get root_path
    assert_select "details.fold[open]", 3

    post day_ticks_path(Date.current), params: { item_id: items(:oregano).id, on: "1" }
    post day_ticks_path(Date.current), params: { item_id: items(:cerco).id, on: "1" }
    post day_ticks_path(Date.current), params: { item_id: items(:parcela).id, on: "1" }

    get root_path
    assert_select "details.fold[open]", 0
    assert_select "details.fold--done", 3
    assert_select ".fold__status", /Orégano/
    assert_select "textarea[name='daily_log[notes]']" # observaciones siempre visibles
  end
end
