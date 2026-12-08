class DaysController < ApplicationController
  before_action :set_date, except: :index

  def index
    @days = DailyLog.where(date: 60.days.ago.to_date..Date.current).order(date: :desc).includes(:ticks)
    @rotation_dates = (13.days.ago.to_date..Date.current).to_a.reverse
    @supplements = Item.supplements.active.ordered
    @ticks_by_date = Tick.joins(:daily_log).where(daily_logs: { date: @rotation_dates }, item: @supplements)
                         .pluck("daily_logs.date", :item_id).group_by(&:first).transform_values { _1.map(&:last) }
  end

  def show
    @log = DailyLog.find_by(date: @date) || build_log
    @setting = Setting.current
    @supplements = Item.supplements.active.ordered
    @chores = Item.chores.active.ordered
    @controls = Item.controls.active.ordered
    @rotation_dates = (6.days.ago(@date)..@date).to_a
    @recent_ticks = Tick.joins(:daily_log).where(daily_logs: { date: @rotation_dates }).pluck("daily_logs.date", :item_id).to_set
  end

  def update
    log = DailyLog.for(@date)
    if log.update(log_params)
      redirect_to day_path(@date)
    else
      redirect_to day_path(@date), alert: log.errors.full_messages.to_sentence
    end
  end

  def close
    log = DailyLog.for(@date)
    log.assign_attributes(log_params) if params[:daily_log]
    if log.eggs_total.nil?
      redirect_to day_path(@date, anchor: "cierre"), alert: "Cargá los huevos antes de cerrar el día."
    elsif log.valid?
      log.close!
      redirect_to day_path(@date), notice: "Día cerrado: #{log.eggs_total} huevos."
    else
      redirect_to day_path(@date), alert: log.errors.full_messages.to_sentence
    end
  end

  def reopen
    DailyLog.for(@date).reopen!
    redirect_to day_path(@date)
  end

  private
    def set_date
      @date = params[:date] ? Date.iso8601(params[:date]) : Date.current
      redirect_to root_path if @date > Date.current
    rescue Date::Error
      redirect_to root_path
    end

    def build_log
      s = Setting.current
      DailyLog.new(date: @date, hens_count: s.hens_count, grams_per_hen: s.grams_per_hen, price_per_kg: s.price_per_kg)
    end

    def log_params
      params.expect(daily_log: %i[ water_ok eggs_morning eggs_afternoon notes hens_count grams_per_hen feed_kg_override price_per_kg ])
    end
end
