require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "requires a valid, unique email and an 8+ character password" do
    assert_not User.new(email_address: "nope", password: "longenough").valid?
    assert_not User.new(email_address: "one@example.com", password: "longenough").valid?
    assert_not User.new(email_address: "new@example.com", password: "short").valid?
    assert User.new(email_address: "new@example.com", password: "longenough").valid?
  end

  test "daily message limit counts only today's answers" do
    user = users(:one)
    assert_not user.over_daily_message_limit?
    chat = chats(:one)
    User::DAILY_MESSAGE_LIMIT.times { |i| chat.messages.create!(role: "user", content: "answer #{i}") }
    assert user.over_daily_message_limit?
  end
end
