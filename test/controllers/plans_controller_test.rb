require "test_helper"

class PlansControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "shows the timetable" do
    get chat_plan_url(chats(:planned))
    assert_response :success
    assert_select "h1", "Organic chemistry final"
    assert_select ".sf-session", 1
  end

  test "another student's plan is not found" do
    sign_in_as users(:two)
    get chat_plan_url(chats(:planned))
    assert_response :not_found
  end

  test "logging a session" do
    assert_difference("CheckIn.count") do
      post chat_plan_check_ins_url(chats(:planned)), params: { check_in: { feeling: "hard", minutes: 20, note: "phone again" } }
    end
    assert_redirected_to chat_plan_url(chats(:planned))
  end

  test "updating the plan needs at least one logged session" do
    assert_no_enqueued_jobs { post adapt_chat_plan_url(chats(:planned)) }
    plans(:planned_v1).check_ins.create!(feeling: "okay")
    assert_enqueued_with(job: AdaptPlanJob) { post adapt_chat_plan_url(chats(:planned)) }
    assert chats(:planned).reload.adapting?
  end
end
