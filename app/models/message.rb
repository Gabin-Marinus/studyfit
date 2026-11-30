class Message < ApplicationRecord
  STATUSES = %w[pending streaming done failed].freeze
  PLAN_MARKER = "[[PLAN_READY]]"

  belongs_to :chat, touch: true

  validates :role, inclusion: { in: %w[user assistant] }
  validates :status, inclusion: { in: STATUSES }
  validates :content, presence: true, length: { maximum: 4000 }, if: :user?

  def user? = role == "user"
  def assistant? = role == "assistant"
  def done? = status == "done"
  STALE_AFTER = 3.minutes

  # a reply that has been "in progress" this long is stuck; treat it as failed
  def stale? = status.in?(%w[pending streaming]) && updated_at < STALE_AFTER.ago
  def in_progress? = status.in?(%w[pending streaming]) && !stale?
  def failed? = status == "failed" || stale?
end
