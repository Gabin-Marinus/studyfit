class PlansController < ApplicationController
  rate_limit to: 6, within: 1.hour, only: %i[create adapt],
             with: -> { redirect_to chat_plan_path(params[:chat_id]), alert: "That's a lot of updates in an hour. Try again later." }

  before_action :set_chat

  def show
    @plan = @chat.current_plan
    @check_in = CheckIn.new
  end

  # build the timetable by hand if it wasn't built automatically
  def create
    unless @chat.plan_status.in?(%w[building])
      @chat.update!(plan_status: "building")
      BuildPlanJob.perform_later(@chat)
    end
    redirect_to chat_plan_path(@chat)
  end

  def adapt
    plan = @chat.current_plan
    if plan.nil? || plan.check_ins.empty?
      redirect_to chat_plan_path(@chat), alert: "Log at least one session first, so there's something to adjust from."
    elsif @chat.adapting?
      redirect_to chat_plan_path(@chat)
    else
      @chat.update!(adapting: true)
      AdaptPlanJob.perform_later(plan)
      redirect_to chat_plan_path(@chat)
    end
  end

  private
    def set_chat
      @chat = Current.user.chats.find_by!(token: params[:chat_id])
    end
end
