require "test_helper"

class CoachReplyJobTest < ActiveJob::TestCase
  setup do
    @chat = chats(:one)
    @chat.messages.create!(role: "user", content: "About 10 hours.")
    @reply = @chat.messages.create!(role: "assistant", status: "pending")
  end

  test "saves the streamed reply" do
    CoachReplyJob.perform_now(@reply)
    assert_equal "done", @reply.reload.status
    assert_equal "How long can you focus before drifting?", @reply.content
  end

  test "a plan reply hides the marker and starts building the timetable" do
    FakeLLM.reply_chunks = [ "Here is your plan.\n", Message::PLAN_MARKER ]
    assert_enqueued_with(job: BuildPlanJob) { CoachReplyJob.perform_now(@reply) }
    assert_equal "Here is your plan.", @reply.reload.content
    assert_equal "building", @chat.reload.plan_status
  end

  test "an API error marks the reply failed instead of crashing" do
    FakeLLM.error = RuntimeError.new("quota exceeded")
    CoachReplyJob.perform_now(@reply)
    assert_equal "failed", @reply.reload.status
  end
end
