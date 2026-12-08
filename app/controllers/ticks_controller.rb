class TicksController < ApplicationController
  def create
    date = Date.iso8601(params[:day_date])
    return redirect_to(root_path) if date > Date.current

    DailyLog.for(date).toggle!(Item.find(params[:item_id]), params[:on] == "1")
    redirect_to day_path(date)
  end
end
