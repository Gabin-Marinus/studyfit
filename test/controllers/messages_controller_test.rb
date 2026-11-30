require "test_helper"

class MessagesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "an answer is saved and the reply is generated in the background" do
    assert_enqueued_with(job: CoachReplyJob) do
      post chat_messages_url(chats(:one)), params: { message: { content: "About 10 hours." } }, as: :turbo_stream
    end
    assert_response :success
    assert_equal [ "user", "assistant" ], chats(:one).messages.last(2).map(&:role)
    assert_equal "pending", chats(:one).messages.last.status
  end

  test "can't answer while a reply is still coming" do
    chats(:one).messages.create!(role: "assistant", status: "pending")
    assert_no_enqueued_jobs do
      post chat_messages_url(chats(:one)), params: { message: { content: "again" } }, as: :turbo_stream
    end
    assert_response :unprocessable_content
  end

  test "daily message limit stops new answers" do
    User::DAILY_MESSAGE_LIMIT.times { |i| chats(:one).messages.create!(role: "user", content: "a#{i}") }
    assert_no_enqueued_jobs do
      post chat_messages_url(chats(:one)), params: { message: { content: "one more" } }
    end
    assert_redirected_to chat_url(chats(:one))
  end

  test "can't post into someone else's interview" do
    post chat_messages_url(chats(:two)), params: { message: { content: "hello" } }
    assert_response :not_found
  end

  test "retry asks again after a failed reply" do
    failed = chats(:one).messages.create!(role: "assistant", status: "failed")
    assert_enqueued_with(job: CoachReplyJob) { post retry_chat_messages_url(chats(:one)) }
    assert_equal "pending", failed.reload.status
  end
end
