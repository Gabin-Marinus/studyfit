require "test_helper"

class ChatTest < ActiveSupport::TestCase
  test "start_for creates an owned chat with a random token and the greeting" do
    chat = Chat.start_for(users(:one))
    assert_equal users(:one), chat.user
    assert_equal 24, chat.token.length
    assert_equal chat.token, chat.to_param
    assert_equal [ "assistant" ], chat.messages.map(&:role)
  end

  test "replying? is true while an assistant message is pending" do
    chat = chats(:one)
    assert_not chat.replying?
    chat.messages.create!(role: "assistant", status: "pending")
    assert chat.reload.replying?
  end

  test "history for the model skips unfinished and failed messages" do
    chat = chats(:one)
    chat.messages.create!(role: "assistant", status: "failed")
    assert chat.reload.history_for_model.all?(&:done?)
  end

  test "a reply stuck in progress for minutes counts as failed" do
    chat = chats(:one)
    stuck = chat.messages.create!(role: "assistant", status: "streaming")
    stuck.update_columns(updated_at: 5.minutes.ago)
    assert stuck.reload.failed?
    assert_not chat.reload.replying?
  end
end
