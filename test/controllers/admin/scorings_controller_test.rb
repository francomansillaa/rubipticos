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
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 1.5 } }
      }

      assert_redirected_to admin_scoring_path
      assert_equal 250, score.reload.points
      assert_equal 1.5, difficulty.reload.multiplier
    end

    test "does not save anything when a value is invalid" do
      sign_in_as(users(:one))
      score = cryptic_type_scores(:anagrama)
      difficulty = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        cryptic_type_scores: { "#{score.id}" => { points: 5 } },
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 2 } }
      }

      assert_response :unprocessable_entity
      assert_equal 100, score.reload.points
      assert_equal 1, difficulty.reload.multiplier
    end

    test "ignores attributes that are not editable" do
      sign_in_as(users(:one))
      score = cryptic_type_scores(:anagrama)
      difficulty = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        cryptic_type_scores: { "#{score.id}" => { points: 250, cryptic_type: "oculta" } },
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 2, reference_seconds: 999 } }
      }

      assert_redirected_to admin_scoring_path
      assert_equal "anagrama", score.reload.cryptic_type
      assert_equal 250, score.points
      assert_equal 2, difficulty.reload.multiplier
      assert_equal 60, difficulty.reference_seconds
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

    test "saves boundary values for points (10 and 1000) and multiplier (5)" do
      sign_in_as(users(:one))
      anagrama = cryptic_type_scores(:anagrama)
      oculta = cryptic_type_scores(:oculta)
      facil = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        cryptic_type_scores: {
          "#{anagrama.id}" => { points: 10 },
          "#{oculta.id}" => { points: 1000 }
        },
        difficulty_settings: {
          "#{facil.id}" => { multiplier: 5 }
        }
      }

      assert_redirected_to admin_scoring_path
      assert_equal 10, anagrama.reload.points
      assert_equal 1000, oculta.reload.points
      assert_equal 5, facil.reload.multiplier
    end

    test "rejects points below 10 (9)" do
      sign_in_as(users(:one))
      score = cryptic_type_scores(:anagrama)

      patch admin_scoring_path, params: {
        cryptic_type_scores: { "#{score.id}" => { points: 9 } }
      }

      assert_response :unprocessable_entity
      assert_equal 100, score.reload.points
    end

    test "rejects points above 1000 (1001)" do
      sign_in_as(users(:one))
      score = cryptic_type_scores(:anagrama)

      patch admin_scoring_path, params: {
        cryptic_type_scores: { "#{score.id}" => { points: 1001 } }
      }

      assert_response :unprocessable_entity
      assert_equal 100, score.reload.points
    end

    test "rejects multiplier equal to 0" do
      sign_in_as(users(:one))
      difficulty = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 0 } }
      }

      assert_response :unprocessable_entity
      assert_equal 1, difficulty.reload.multiplier
    end

    test "rejects multiplier above 5 (5.01)" do
      sign_in_as(users(:one))
      difficulty = difficulty_settings(:facil)

      patch admin_scoring_path, params: {
        difficulty_settings: { "#{difficulty.id}" => { multiplier: 5.01 } }
      }

      assert_response :unprocessable_entity
      assert_equal 1, difficulty.reload.multiplier
    end
  end
end
