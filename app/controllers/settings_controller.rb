class SettingsController < ApplicationController
  def edit
    @setting = Setting.current
    @items = Item.ordered.group_by(&:kind)
  end

  def update
    @setting = Setting.current
    if @setting.update(params.expect(setting: %i[ hens_count grams_per_hen price_per_kg eggs_per_tray ]))
      redirect_to edit_settings_path, notice: "Parámetros guardados."
    else
      redirect_to edit_settings_path, alert: @setting.errors.full_messages.to_sentence
    end
  end
end
