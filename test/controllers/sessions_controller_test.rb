require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @score_editor = users(:two)
  end

  test "new" do
    get new_session_path
    assert_response :success
  end

  test "create redirects admin to admin root" do
    post session_path, params: { email_address: @admin.email_address, password: "password" }

    assert_redirected_to admin_root_path
    assert cookies[:session_id]
  end

  test "create redirects score editor to admin scoring" do
    post session_path, params: { email_address: @score_editor.email_address, password: "password" }

    assert_redirected_to admin_scoring_path
    assert cookies[:session_id]
  end

  test "create with invalid credentials" do
    post session_path, params: { email_address: @admin.email_address, password: "wrong" }

    assert_redirected_to new_session_path
    assert_equal I18n.t("sessions.create.invalid_credentials"), flash[:alert]
    assert_nil cookies[:session_id]
  end

  test "destroy" do
    sign_in_as(@admin)

    delete session_path

    assert_redirected_to new_session_path
    assert_empty cookies[:session_id]
  end
end
