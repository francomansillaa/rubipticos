require "test_helper"

module Admin
  class PlayersControllerTest < ActionDispatch::IntegrationTest
    setup do
      @admin = User.create!(email_address: "admin_be5@example.com", password: "password123", role: :admin)
      @editor = User.create!(email_address: "editor_be5@example.com", password: "password123", role: :score_editor)
      @player = players(:ana)
    end

    test "unauthenticated visitor is redirected to login" do
      get admin_players_path
      assert_redirected_to new_session_path

      patch hide_admin_player_path(@player)
      assert_redirected_to new_session_path

      post reset_leaderboard_admin_players_path
      assert_redirected_to new_session_path
    end

    test "score_editor cannot access player management" do
      sign_in_as(@editor)

      get admin_players_path
      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]

      patch hide_admin_player_path(@player)
      assert_redirected_to admin_scoring_path
      assert_not @player.reload.blocked?

      patch unhide_admin_player_path(@player)
      assert_redirected_to admin_scoring_path

      assert_no_changes -> { Setting.first&.leaderboard_reset_at } do
        post reset_leaderboard_admin_players_path
      end
      assert_redirected_to admin_scoring_path
    end

    test "admin can view players list with points and streaks" do
      @player.update!(current_streak: 4, best_streak: 9, last_played_on: Date.current)
      games(:ana_facil).update!(points: 250, finished_at: Time.current)

      sign_in_as(@admin)
      get admin_players_path

      assert_response :success
      assert_includes response.body, @player.name
      assert_includes response.body, "250"
      assert_includes response.body, "4"
      assert_includes response.body, "9"
    end

    test "admin can hide and unhide a player from the ranking" do
      sign_in_as(@admin)

      patch hide_admin_player_path(@player)
      assert_redirected_to admin_players_path
      assert @player.reload.blocked?

      ranking = LeaderboardQuery.call(tab: "all_time")
      assert_not_includes ranking.rows.map(&:player_id), @player.id

      patch unhide_admin_player_path(@player)
      assert_redirected_to admin_players_path
      assert_not @player.reload.blocked?
    end

    test "admin can reset the leaderboard non-destructively" do
      games(:ana_facil).update!(points: 300, finished_at: 1.hour.ago)
      sign_in_as(@admin)

      assert_no_difference "Game.count" do
        post reset_leaderboard_admin_players_path
      end

      assert_redirected_to admin_players_path
      assert_not_nil Setting.first.leaderboard_reset_at

      ranking = LeaderboardQuery.call(tab: "all_time")
      assert_empty ranking.rows
    end

    private
      def sign_in_as(user)
        post session_path, params: { email_address: user.email_address, password: "password123" }
        assert_redirected_to(user.score_editor? ? admin_scoring_path : admin_root_path)
      end
  end
end
