require "test_helper"

module Admin
  class ScoringsControllerTest < ActionDispatch::IntegrationTest
    test "renders the scoring editor title for an admin" do
      sign_in_as(users(:one))

      get admin_scoring_path

      assert_response :success
      assert_select "h1", text: I18n.t("admin.scorings.show.title")
      assert_select "p", text: I18n.t("admin.scorings.show.subtitle")
    end

    test "renders the scoring editor title for a score editor" do
      sign_in_as(users(:two))

      get admin_scoring_path

      assert_response :success
      assert_select "h1", text: I18n.t("admin.scorings.show.title")
    end
  end
end
