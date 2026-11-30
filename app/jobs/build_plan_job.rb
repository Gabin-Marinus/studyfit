# Turns the plan the coach wrote in the chat into a structured Plan (the timetable).
class BuildPlanJob < ApplicationJob
  queue_as :default

  def perform(chat)
    data = Coach.new.extract_plan(chat)
    raise "empty plan" unless data.is_a?(Hash) && data["week"].present?

    next_version = (chat.plans.maximum(:version) || 0) + 1
    chat.plans.create!(version: next_version, data: data)
    chat.update!(plan_status: "ready")
  rescue StandardError => e
    Rails.logger.error("[BuildPlanJob] #{e.class}: #{e.message}")
    chat.update_columns(plan_status: "failed")
  ensure
    Turbo::StreamsChannel.broadcast_replace_to(chat, target: "sf-desk", partial: "chats/desk", locals: { chat: chat.reload })
    Turbo::StreamsChannel.broadcast_refresh_to(chat, :plan)
  end
end
