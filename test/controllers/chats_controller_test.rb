require "test_helper"

class ChatsControllerTest < ActionDispatch::IntegrationTest
  test "interviews require an account" do
    get chat_url(chats(:one))
    assert_redirected_to new_session_url
    post chats_url
    assert_redirected_to new_session_url
  end

  test "my plans lists only your own interviews" do
    sign_in_as users(:one)
    get chats_url
    assert_response :success
    assert_select "a[href=?]", chat_path(chats(:one))
    assert_select "a[href=?]", chat_path(chats(:two)), count: 0
  end

  test "starting an interview redirects to its token URL" do
    sign_in_as users(:one)
    assert_difference("Chat.count") { post chats_url }
    chat = Chat.order(:id).last
    assert_redirected_to "/chats/#{chat.token}"
  end

  test "you can open your own interview but not someone else's" do
    sign_in_as users(:one)
    get chat_url(chats(:one))
    assert_response :success

    get chat_url(chats(:two))
    assert_response :not_found
  end

  test "sequential ids don't open chats" do
    sign_in_as users(:one)
    get "/chats/#{chats(:one).id}"
    assert_response :not_found
  end
end
