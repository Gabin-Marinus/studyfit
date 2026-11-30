require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "signing up creates an account and signs you in" do
    assert_difference("User.count") do
      post registration_url, params: { user: { email_address: "new@example.com", password: "studyhard", password_confirmation: "studyhard" } }
    end
    assert_redirected_to chats_url
    assert cookies[:session_id].present?
  end

  test "invalid sign-up shows errors" do
    assert_no_difference("User.count") do
      post registration_url, params: { user: { email_address: "one@example.com", password: "short", password_confirmation: "short" } }
    end
    assert_response :unprocessable_content
  end
end
