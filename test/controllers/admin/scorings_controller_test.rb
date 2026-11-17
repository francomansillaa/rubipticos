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

    test "score editor updates points and multipliers" do
      sign_in_as(users(:two))
      score = cryptic_type_scores(:anagrama)
      difficulty = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        cryptic_type_scores: { "#{score.id}" => { points: 250 } },
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 1.5, reference_seconds: 90 } }
      }

      assert_redirected_to admin_scoring_path
      assert_equal 250, score.reload.points
      assert_equal 1.5, difficulty.reload.multiplier
      assert_equal 90, difficulty.reload.reference_seconds
    end

    test "does not save anything when a value is invalid" do
      sign_in_as(users(:one))
      score = cryptic_type_scores(:anagrama)
      difficulty = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        cryptic_type_scores: { "#{score.id}" => { points: 5 } },
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 2, reference_seconds: 90 } }
      }

      assert_response :unprocessable_entity
      assert_equal 100, score.reload.points
      assert_equal 60, difficulty.reload.reference_seconds
    end

    test "ignores attributes that are not editable" do
      sign_in_as(users(:one))
      score = cryptic_type_scores(:anagrama)

      patch admin_scoring_path, params: { cryptic_type_scores: { "#{score.id}" => { points: 250, cryptic_type: "oculta" } } }

      assert_redirected_to admin_scoring_path
      assert_equal "anagrama", score.reload.cryptic_type
      assert_equal 250, score.points
    end

    test "responds with bad request when the params are malformed" do
      sign_in_as(users(:one))

      patch admin_scoring_path, params: { cryptic_type_scores: "invalid" }

      assert_response :bad_request
    end

    test "anonymous user cannot update the scoring" do
      score = cryptic_type_scores(:anagrama)

      patch admin_scoring_path, params: { cryptic_type_scores: { "#{score.id}" => { points: 250 } } }

      assert_redirected_to new_session_path
      assert_equal 100, score.reload.points
    end
  end
end
