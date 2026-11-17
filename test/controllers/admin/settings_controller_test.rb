require "test_helper"

module Admin
  class SettingsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @setting = settings(:one)
    end

    test "admin updates the general settings" do
      sign_in_as(users(:one))

      patch admin_setting_path, params: { setting: { source_url: "https://example.com/new", welcome_text: "Hola" } }

      assert_redirected_to admin_root_path
      assert_equal "https://example.com/new", @setting.reload.source_url
      assert_equal "Hola", @setting.welcome_text
    end

    test "rejects an invalid source url" do
      sign_in_as(users(:one))

      patch admin_setting_path, params: { setting: { source_url: "ftp://example.com" } }

      assert_response :unprocessable_entity
      assert_equal "https://example.com/source-one", @setting.reload.source_url
    end

    test "keeps the source url when only the welcome text is sent" do
      sign_in_as(users(:one))

      patch admin_setting_path, params: { setting: { welcome_text: "Hola" } }

      assert_redirected_to admin_root_path
      assert_equal "https://example.com/source-one", @setting.reload.source_url
      assert_equal "Hola", @setting.welcome_text
    end

    test "score editor cannot update the general settings" do
      sign_in_as(users(:two))

      patch admin_setting_path, params: { setting: { welcome_text: "Hackeado" } }

      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]
      assert_nil @setting.reload.welcome_text
    end

    test "anonymous user is redirected to login" do
      patch admin_setting_path, params: { setting: { welcome_text: "Hackeado" } }

      assert_redirected_to new_session_path
      assert_nil @setting.reload.welcome_text
    end

    test "responds with bad request when the setting params are missing" do
      sign_in_as(users(:one))

      patch admin_setting_path, params: {}

      assert_response :bad_request
    end
  end
end
