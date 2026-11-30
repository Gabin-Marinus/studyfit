require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home is public and sends visitors to sign up" do
    get root_url
    assert_response :success
    assert_select "a[href=?]", new_registration_path
  end

  test "signed-in visitors can start an interview from home" do
    sign_in_as users(:one)
    get root_url
    assert_select "form[action=?]", chats_path
  end
end
