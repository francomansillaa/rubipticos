require "test_helper"

module Admin
  class DashboardControllerTest < ActionDispatch::IntegrationTest
    test "renders the dashboard title for an admin" do
      sign_in_as(users(:one))

      get admin_root_path

      assert_response :success
      assert_select "h1", text: I18n.t("admin.dashboard.show.title")
      assert_select "p", text: I18n.t("admin.dashboard.show.subtitle")
    end
  end
end
