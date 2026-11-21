require "test_helper"

module Admin
  class SignOutTest < ActionDispatch::IntegrationTest
    setup do
      @admin = users(:one)
      @score_editor = users(:two)
    end

    test "admin layout shows the sign out button on every admin screen" do
      sign_in_as(@admin)

      [ admin_root_path, admin_scoring_path, admin_cryptics_path, admin_statistics_path,
        admin_players_path, admin_users_path, admin_synchronizations_path ].each do |path|
        get path

        assert_response :success
        assert_select "nav form[action=?][method=?]", session_path, "post" do
          assert_select "input[name=_method][value=?]", "delete"
          assert_select "button[type=submit]", text: I18n.t("admin.navigation.sign_out")
        end
      end
    end

    test "admin layout shows the sign out button for a score editor" do
      sign_in_as(@score_editor)

      get admin_scoring_path

      assert_response :success
      assert_select "nav form[action=?]", session_path do
        assert_select "button[type=submit]", text: I18n.t("admin.navigation.sign_out")
      end
    end

    test "signing out from the admin terminates the session" do
      sign_in_as(@admin)

      assert_difference -> { @admin.sessions.count }, -1 do
        delete session_path
      end

      assert_redirected_to new_session_path
      assert_empty cookies[:session_id]
    end

    test "the admin is unreachable after signing out" do
      sign_in_as(@admin)
      delete session_path

      get admin_root_path

      assert_redirected_to new_session_path
    end
  end
end
