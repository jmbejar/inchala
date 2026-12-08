class ItemsController < ApplicationController
  def create
    item = Item.new(item_params)
    if item.save
      redirect_to edit_settings_path(anchor: item.kind), notice: "“#{item.name}” agregado."
    else
      redirect_to edit_settings_path(anchor: item.kind), alert: item.errors.full_messages.to_sentence
    end
  end

  def update
    item = Item.find(params[:id])
    if item.update(item_params)
      redirect_to edit_settings_path(anchor: item.kind)
    else
      redirect_to edit_settings_path(anchor: item.kind), alert: item.errors.full_messages.to_sentence
    end
  end

  # Si ya tiene historial se archiva en vez de borrar, para no perder la rotación.
  def destroy
    item = Item.find(params[:id])
    if item.ticks.exists?
      item.update!(active: false)
    else
      item.destroy!
    end
    redirect_to edit_settings_path(anchor: item.kind)
  end

  private
    def item_params
      params.expect(item: %i[ name kind frequency_days active ])
    end
end
