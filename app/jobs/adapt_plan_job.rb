# Writes next week's plan from the current one plus the student's check-ins.
class AdaptPlanJob < ApplicationJob
  queue_as :default

  def perform(plan)
    chat = plan.chat
    check_ins = plan.check_ins.to_a
    return if check_ins.empty?

    result = Coach.new.adapt_plan(plan, check_ins)
    raise "empty plan" unless result.is_a?(Hash) && result.dig("plan", "week").present?

    chat.plans.create!(
      version: plan.version + 1,
      data: result["plan"],
      changes_summary: result["changes_summary"]
    )
  rescue StandardError => e
    Rails.logger.error("[AdaptPlanJob] #{e.class}: #{e.message}")
    chat&.update_columns(plan_status: "ready") # keep showing the current plan
  ensure
    chat&.update_columns(adapting: false)
    Turbo::StreamsChannel.broadcast_refresh_to(chat, :plan) if chat
  end
end
