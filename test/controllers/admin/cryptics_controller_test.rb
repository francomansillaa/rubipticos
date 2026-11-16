require "test_helper"

module Admin
  class CrypticsControllerTest < ActionDispatch::IntegrationTest
    include CrypticBuilderTestHelper

    setup do
      @admin = users(:one)
      @score_editor = users(:two)
    end

    test "an unauthenticated visitor is redirected to the login page" do
      get admin_cryptics_path

      assert_redirected_to new_session_path
    end

    test "a score editor cannot list the cryptics" do
      sign_in_as(@score_editor)

      get admin_cryptics_path

      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]
    end

    test "a score editor cannot update a cryptic" do
      cryptic = create_cryptic!(source_id: "ac-editor")
      sign_in_as(@score_editor)

      patch admin_cryptic_path(cryptic), params: { cryptic: { active: false } }

      assert_redirected_to admin_scoring_path
      assert cryptic.reload.active?
    end

    test "an admin sees every cryptic" do
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_response :success
      assert_select "tbody tr", count: Cryptic.count
    end

    test "filters by difficulty" do
      create_cryptic!(source_id: "ac-filter", difficulty: "avanzado")
      sign_in_as(@admin)

      get admin_cryptics_path(difficulty: "avanzado")

      assert_select "tbody tr", count: Cryptic.where(difficulty: "avanzado").count
      assert_select "td", text: "ac-filter"
    end

    test "ignores filters that arrive as arrays" do
      sign_in_as(@admin)

      get admin_cryptics_path(difficulty: [ "facil" ])

      assert_response :success
      assert_select "tbody tr", count: Cryptic.count
    end

    test "shows the stats of a played cryptic" do
      cryptic = create_cryptic!(source_id: "ac-stats")
      player = Player.create!(name: "Estadistica Uno")
      finished_at = Time.current
      player.games.create!(cryptic: cryptic, status: "solved", started_at: finished_at - 90.seconds, finished_at: finished_at)
      sign_in_as(@admin)

      get admin_cryptics_path

      row = css_select("tbody tr").find { |element| element.text.include?("ac-stats") }
      assert_includes row.text, "100%"
      assert_includes row.text, "1:30"
    end

    test "an admin deactivates a cryptic" do
      cryptic = create_cryptic!(source_id: "ac-deactivate")
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { active: false } }

      assert_redirected_to admin_cryptics_path
      assert_not cryptic.reload.active?
      assert_equal I18n.t("admin.cryptics.update.updated", source_id: "ac-deactivate"), flash[:notice]
    end

    test "an admin activates a cryptic" do
      cryptic = create_cryptic!(source_id: "ac-activate")
      cryptic.update!(active: false)
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { active: true } }

      assert cryptic.reload.active?
    end

    test "an admin marks and unmarks a cryptic as eligible for the daily cryptic" do
      cryptic = create_cryptic!(source_id: "ac-daily")
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { daily_eligible: true } }
      assert cryptic.reload.daily_eligible?

      patch admin_cryptic_path(cryptic), params: { cryptic: { daily_eligible: false } }
      assert_not cryptic.reload.daily_eligible?
    end

    test "only the toggles can be changed" do
      cryptic = create_cryptic!(source_id: "ac-permit")
      original_answer = cryptic.answer
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { answer: "OTRA", active: false } }

      assert_equal original_answer, cryptic.reload.answer
      assert_not cryptic.active?
    end

    test "an update without the cryptic params is a bad request" do
      cryptic = create_cryptic!(source_id: "ac-missing")
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic)

      assert_response :bad_request
    end
  end
end
