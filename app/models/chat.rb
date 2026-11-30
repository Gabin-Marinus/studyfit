class Chat < ApplicationRecord
  GREETING = "Hi, I'm StudyFit! I'll ask you 10 quick questions so I can build a study plan that fits you. You can skip any of them. First one: what are you studying for, and when is it?"
  PLAN_STATUSES = %w[none building ready failed].freeze

  belongs_to :user, optional: true
  has_many :messages, -> { order(:created_at, :id) }, dependent: :destroy
  has_many :plans, -> { order(:version) }, dependent: :destroy

  has_secure_token :token, length: 24

  validates :plan_status, inclusion: { in: PLAN_STATUSES }

  # URLs use the random token, never the sequential id
  def to_param = token

  def self.start_for(user)
    transaction do
      chat = user.chats.create!(title: "My study interview")
      chat.messages.create!(role: "assistant", content: GREETING)
      chat
    end
  end

  def current_plan = plans.last

  def replying?
    messages.any? { |m| m.assistant? && m.in_progress? }
  end

  def answers
    messages.select(&:user?)
  end

  # Messages the model should see: finished ones only, in order.
  def history_for_model
    messages.select(&:done?)
  end

  def transcript
    history_for_model.map { |m| "#{m.user? ? 'Student' : 'StudyFit'}: #{m.content}" }.join("\n\n")
  end
end
