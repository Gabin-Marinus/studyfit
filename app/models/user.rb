class User < ApplicationRecord
  DAILY_MESSAGE_LIMIT = 120
  DAILY_INTERVIEW_LIMIT = 10

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :chats, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP, message: "doesn't look like an email address" }
  validates :password, length: { minimum: 8, maximum: 72 }, allow_nil: true

  def messages_sent_today
    Message.joins(:chat).where(chats: { user_id: id }, role: "user")
           .where(created_at: Time.current.all_day).count
  end

  def over_daily_message_limit?
    messages_sent_today >= DAILY_MESSAGE_LIMIT
  end

  def over_daily_interview_limit?
    chats.where(created_at: Time.current.all_day).count >= DAILY_INTERVIEW_LIMIT
  end
end
