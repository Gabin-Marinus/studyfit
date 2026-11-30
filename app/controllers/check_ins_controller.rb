class CheckInsController < ApplicationController
  rate_limit to: 20, within: 1.hour, only: :create,
             with: -> { redirect_to chat_plan_path(params[:chat_id]), alert: "Too many check-ins at once. Try again later." }

  def create
    chat = Current.user.chats.find_by!(token: params[:chat_id])
    plan = chat.current_plan or return redirect_to(chat_plan_path(chat))
    check_in = plan.check_ins.build(params.expect(check_in: [ :feeling, :minutes, :note ]))

    if check_in.save
      redirect_to chat_plan_path(chat), notice: "Session logged. When you're ready, update next week's plan."
    else
      redirect_to chat_plan_path(chat), alert: check_in.errors.full_messages.to_sentence
    end
  end
end
