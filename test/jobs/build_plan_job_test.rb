require "test_helper"

class BuildPlanJobTest < ActiveJob::TestCase
  test "stores the structured plan as version 1" do
    chat = chats(:one)
    FakeLLM.parsed = sample_plan_data
    BuildPlanJob.perform_now(chat)
    assert_equal "ready", chat.reload.plan_status
    assert_equal 1, chat.current_plan.version
    assert_equal "Organic chemistry final", chat.current_plan.subject
  end

  test "marks the chat failed when nothing usable comes back" do
    chat = chats(:one)
    FakeLLM.parsed = { "subject" => "x" }
    BuildPlanJob.perform_now(chat)
    assert_equal "failed", chat.reload.plan_status
    assert_nil chat.current_plan
  end
end
