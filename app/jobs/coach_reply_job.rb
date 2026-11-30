# Generates the coach's reply in the background and streams it to the page.
class CoachReplyJob < ApplicationJob
  queue_as :default
  # each attempt costs API quota; a failure is shown to the student instead of retried
  discard_on ActiveJob::DeserializationError

  BROADCAST_EVERY = 0.12 # seconds

  def perform(message)
    chat = message.chat
    message.update!(status: "streaming")
    text = +""
    last_push = 0.0

    full = Coach.new.reply(chat) do |piece|
      text << piece
      now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      next if now - last_push < BROADCAST_EVERY
      last_push = now
      broadcast_live(chat, message, text)
    end

    plan_ready = full.include?(Message::PLAN_MARKER)
    message.update!(content: full.gsub(Message::PLAN_MARKER, "").strip, status: "done")

    if plan_ready && chat.plan_status.in?(%w[none failed])
      chat.update!(plan_status: "building")
      BuildPlanJob.perform_later(chat)
    end
  rescue StandardError => e
    Rails.logger.error("[CoachReplyJob] #{e.class}: #{e.message}")
    message.update_columns(status: "failed", content: text.presence)
  ensure
    broadcast_desk(chat) if chat
  end

  private
    def broadcast_live(chat, message, text)
      Turbo::StreamsChannel.broadcast_replace_to(
        chat, target: "sf-qlive",
        partial: "chats/live", locals: { text: text.gsub(Message::PLAN_MARKER, ""), streaming: true }
      )
    end

    def broadcast_desk(chat)
      chat.reload
      Turbo::StreamsChannel.broadcast_replace_to(
        chat, target: "sf-desk", partial: "chats/desk", locals: { chat: chat }
      )
    end
end
