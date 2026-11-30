class MessagesController < ApplicationController
  rate_limit to: 8, within: 1.minute, only: :create,
             with: -> { refuse("You're sending answers very fast. Wait a moment, then try again.") }

  before_action :set_chat

  def create
    return refuse("StudyFit is still replying to your last answer.") if @chat.replying?
    return refuse("That's the daily limit of #{User::DAILY_MESSAGE_LIMIT} messages. Come back tomorrow.") if Current.user.over_daily_message_limit?

    message = @chat.messages.build(params.expect(message: [ :content ]).merge(role: "user"))
    unless message.save
      return refuse(message.errors.full_messages.to_sentence)
    end

    reply = @chat.messages.create!(role: "assistant", status: "pending")
    CoachReplyJob.perform_later(reply)

    respond_to do |format|
      # the page already shows the answer filed and a writing indicator; the reply streams in
      format.turbo_stream { render turbo_stream: turbo_stream.update("sf-notice", "") }
      format.html { redirect_to chat_path(@chat) }
    end
  end

  # ask again after a failed reply, without sending the answer twice
  def retry
    failed = @chat.messages.select { |m| m.assistant? && m.failed? }.last
    if failed && @chat.messages.last == failed && !Current.user.over_daily_message_limit?
      failed.update!(status: "pending", content: nil, updated_at: Time.current)
      CoachReplyJob.perform_later(failed)
    end
    redirect_to chat_path(@chat)
  end

  private
    def set_chat
      @chat = Current.user.chats.find_by!(token: params[:chat_id])
    end

    def refuse(text)
      @chat ||= Current.user.chats.find_by(token: params[:chat_id])
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace("sf-desk", partial: "chats/desk", locals: { chat: @chat.reload, notice: text }),
                 status: :unprocessable_content
        end
        format.html { redirect_to chat_path(@chat), alert: text }
      end
    end
end
