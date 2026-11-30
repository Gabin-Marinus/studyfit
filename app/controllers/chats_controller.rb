class ChatsController < ApplicationController
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to chats_path, alert: "You've started a lot of interviews. Try again in a few minutes." }

  def index
    @chats = Current.user.chats.includes(:messages, plans: :check_ins).order(updated_at: :desc)
  end

  def create
    if Current.user.over_daily_interview_limit?
      return redirect_to chats_path, alert: "That's the limit of #{User::DAILY_INTERVIEW_LIMIT} new interviews for today. Pick up an existing one, or come back tomorrow."
    end

    chat = Chat.start_for(Current.user)
    redirect_to chat_path(chat)
  end

  def show
    @chat = Current.user.chats.includes(:messages).find_by!(token: params[:id])
  end
end
