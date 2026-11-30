class Plan < ApplicationRecord
  DAYS = %w[Monday Tuesday Wednesday Thursday Friday Saturday Sunday].freeze

  belongs_to :chat
  has_many :check_ins, -> { order(:created_at) }, dependent: :destroy

  validates :version, numericality: { greater_than: 0 }

  def subject      = data["subject"].presence || "Your study plan"
  def overview     = data["overview"]
  def session_length = data["session_length"] || {}
  def best_times   = data["best_times"] || {}
  def techniques   = Array(data["techniques"])
  def stop_doing   = Array(data["stop_doing"])

  # week as { "Monday" => [sessions], ... } in calendar order
  def week
    by_day = Array(data["week"]).index_by { |d| d["day"].to_s.capitalize }
    DAYS.index_with { |day| Array(by_day.dig(day, "sessions")) }
  end

  def total_minutes
    week.values.flatten.sum { |s| s["minutes"].to_i }
  end
end
