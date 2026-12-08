class SummariesController < ApplicationController
  def show
    @date = params[:fecha].present? ? (Date.iso8601(params[:fecha]) rescue Date.current) : Date.current
    @date = Date.current if @date > Date.current
    @week = Summary.week(@date)
    @month = Summary.month(@date)
    @setting = Setting.current
  end
end
