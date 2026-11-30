require "test_helper"

class AdaptPlanJobTest < ActiveJob::TestCase
  test "writes the next version from the check-ins" do
    plan = plans(:planned_v1)
    plan.check_ins.create!(feeling: "hard", minutes: 15, note: "lost focus fast")
    plan.chat.update!(adapting: true)
    FakeLLM.parsed = { "changes_summary" => "Sessions are 15 minutes now.", "plan" => sample_plan_data }

    AdaptPlanJob.perform_now(plan)

    latest = plan.chat.reload.current_plan
    assert_equal 2, latest.version
    assert_equal "Sessions are 15 minutes now.", latest.changes_summary
    assert_not plan.chat.adapting?
    assert_match "lost focus fast", FakeLLM.calls.find { |k, _| k == :ask }.last
  end
end
