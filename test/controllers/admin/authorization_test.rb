require "test_helper"

module Admin
  class AuthorizationTest < ActionDispatch::IntegrationTest
    setup do
      @admin = users(:one)
      @score_editor = users(:two)
    end

    test "unauthenticated user is redirected to login" do
      get admin_root_path
      assert_redirected_to new_session_path

      get admin_scoring_path
      assert_redirected_to new_session_path
    end

    test "admin can access dashboard and scoring" do
      sign_in_as(@admin)

      get admin_root_path
      assert_response :success

      get admin_scoring_path
      assert_response :success
    end

    test "score editor can access scoring" do
      sign_in_as(@score_editor)

      get admin_scoring_path
      assert_response :success
    end

    test "score editor is redirected with alert when accessing admin dashboard" do
      sign_in_as(@score_editor)

      get admin_root_path
      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]
    end
  end
end
