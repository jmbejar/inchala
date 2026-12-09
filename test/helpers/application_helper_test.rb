require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "day header does not repeat the date" do
    travel_to Date.new(2026, 12, 9) do
      assert_equal "Hoy", day_title(Date.current)
      assert_equal "miércoles 9 de diciembre · Abierto", day_subtitle(Date.current, closed: false)
      assert_equal "Ayer", day_title(Date.yesterday)

      sunday = Date.new(2026, 12, 6)
      assert_equal "Domingo 6", day_title(sunday)
      assert_equal "de diciembre · Cerrado", day_subtitle(sunday, closed: true)
      assert_equal "de diciembre de 2025 · Abierto", day_subtitle(Date.new(2025, 12, 6), closed: false)
    end
  end
end
