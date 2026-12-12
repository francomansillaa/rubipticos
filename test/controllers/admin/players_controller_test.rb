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

    test "hiding a player keeps the current filter and page" do
      sign_in_as(@admin)
      referer = admin_players_path(q: { with_status: "visible" }, page: 2)

      patch hide_admin_player_path(@player), headers: { "HTTP_REFERER" => referer }

      assert_redirected_to referer
    end

    test "unhiding a player keeps the current filter and page" do
      @player.update!(blocked: true)
      sign_in_as(@admin)
      referer = admin_players_path(q: { with_status: "hidden" }, page: 2)

      patch unhide_admin_player_path(@player), headers: { "HTTP_REFERER" => referer }

      assert_redirected_to referer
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

    test "admin sees every player without filters" do
      sign_in_as(@admin)

      get admin_players_path

      assert_response :success
      assert_select "turbo-frame#players tbody tr", count: Player.count
    end

    test "filters by name" do
      sign_in_as(@admin)

      get admin_players_path(q: { name_matching: "ana" })

      assert_includes response.body, players(:ana).name
      assert_not_includes response.body, players(:bruno).name
    end

    test "filters by status" do
      players(:bruno).update!(blocked: true)
      sign_in_as(@admin)

      get admin_players_path(q: { with_status: "hidden" })

      assert_includes response.body, players(:bruno).name
      assert_not_includes response.body, players(:ana).name
    end

    test "filters by blocked status" do
      BlockedName.block!(players(:bruno).name)
      sign_in_as(@admin)

      get admin_players_path(q: { with_status: "blocked" })

      assert_includes response.body, players(:bruno).name
      assert_not_includes response.body, players(:ana).name
    end

    test "combines name and status filters" do
      players(:bruno).update!(blocked: true)
      players(:ana).update!(blocked: true)
      sign_in_as(@admin)

      get admin_players_path(q: { name_matching: "bruno", with_status: "hidden" })

      assert_includes response.body, players(:bruno).name
      assert_not_includes response.body, players(:ana).name
    end

    test "pagination links keep the current filters and per_page" do
      15.times { |n| Player.create!(name: "filtrado_#{n}") }
      sign_in_as(@admin)

      get admin_players_path(q: { name_matching: "filtrado" }, per_page: "10")

      assert_select "a.page-link[href*='q%5Bname_matching%5D=filtrado'][href*='per_page=10']", minimum: 1
    end

    test "clear button only appears when filters are active" do
      sign_in_as(@admin)

      get admin_players_path
      assert_select "a", text: I18n.t("admin.shared.filters.clear"), count: 0

      get admin_players_path(q: { name_matching: "ana" })
      assert_select "a", text: I18n.t("admin.shared.filters.clear"), count: 1
    end

    test "an attribute outside the allowlist is ignored" do
      sign_in_as(@admin)

      get admin_players_path(q: { token_eq: "nope", name_cont: "zzz" })

      assert_response :success
      assert_select "turbo-frame#players tbody tr", count: Player.count
    end

    test "malformed filter params do not break the listing" do
      sign_in_as(@admin)

      get admin_players_path(q: [ "x" ])
      assert_response :success
      assert_select "turbo-frame#players tbody tr", count: Player.count

      get admin_players_path(q: "x")
      assert_response :success
      assert_select "turbo-frame#players tbody tr", count: Player.count

      get admin_players_path(q: { name_matching: "", with_status: "invalido" })
      assert_response :success
      assert_select "turbo-frame#players tbody tr", count: Player.count

      get admin_players_path(q: { name_matching: [ "ana", "bruno" ] })
      assert_response :success
    end

    test "searches names that look like booleans or numbers" do
      numeric = Player.create!(name: "Jugador 1")
      boolean = Player.create!(name: "true")
      sign_in_as(@admin)

      get admin_players_path(q: { name_matching: "1" })
      assert_select "turbo-frame#players tbody tr", count: 1
      assert_includes response.body, numeric.name

      get admin_players_path(q: { name_matching: "true" })
      assert_select "turbo-frame#players tbody tr", count: 1
      assert_includes response.body, boolean.name

      get admin_players_path(q: { name_matching: "0" })
      assert_includes response.body, I18n.t("admin.players.index.empty_players_filtered")
    end

    test "shows a message for no players registered when there are none and no filters are active" do
      Game.delete_all
      Player.delete_all
      sign_in_as(@admin)

      get admin_players_path

      assert_includes response.body, I18n.t("admin.players.index.empty_players")
    end

    test "shows a message for no matches when filters are active and none match" do
      sign_in_as(@admin)

      get admin_players_path(q: { name_matching: "sin_coincidencias" })

      assert_includes response.body, I18n.t("admin.players.index.empty_players_filtered")
    end

    test "badge shows visible for a player that is not blocked" do
      sign_in_as(@admin)

      get admin_players_path

      assert_select "tbody tr", text: /#{Regexp.escape(@player.name)}/ do
        assert_select "span.badge", text: I18n.t("admin.players.index.statuses.visible")
      end
    end

    test "badge shows hidden for a blocked player whose name is not blocked" do
      @player.update!(blocked: true)
      sign_in_as(@admin)

      get admin_players_path

      assert_select "tbody tr", text: /#{Regexp.escape(@player.name)}/ do
        assert_select "span.badge", text: I18n.t("admin.players.index.statuses.hidden")
      end
    end

    test "badge shows blocked for a player whose name is blocked" do
      BlockedName.block!(@player.name)
      sign_in_as(@admin)

      get admin_players_path

      assert_select "tbody tr", text: /#{Regexp.escape(@player.name)}/ do
        assert_select "span.badge", text: I18n.t("admin.players.index.statuses.blocked")
      end
    end

    test "score, streaks and order stay correct with filters and pagination" do
      games(:ana_facil).update!(points: 250, finished_at: Time.current)
      players(:ana).update!(current_streak: 4, best_streak: 9, last_played_on: Date.current)
      sign_in_as(@admin)

      get admin_players_path(q: { name_matching: "fixture" }, per_page: "10")

      assert_response :success
      assert_select "tbody tr", text: /#{Regexp.escape(players(:ana).name)}/ do
        assert_select "td", text: players(:ana).name
        assert_select "td", text: "250"
        assert_select "td", text: "4"
        assert_select "td", text: "9"
      end
      assert_operator response.body.index(players(:ana).name), :<, response.body.index(players(:bruno).name)
    end

    test "the number of queries used to render the listing does not grow with the number of blocked players" do
      sign_in_as(@admin)
      BlockedName.block!(players(:bruno).name)

      baseline = count_queries { get admin_players_path(q: { with_status: "blocked" }, per_page: "all") }

      9.times do |n|
        player = Player.create!(name: "MasBloqueada#{n}")
        BlockedName.block!(player.name)
      end

      assert_queries_count(baseline) { get admin_players_path(q: { with_status: "blocked" }, per_page: "all") }
    end

    test "the total shown matches the filtered count" do
      players(:bruno).update!(blocked: true)
      sign_in_as(@admin)

      get admin_players_path(q: { with_status: "hidden" })

      assert_response :success
      assert_includes response.body, I18n.t("helpers.page_entries_info.one_page.display_entries", count: 1)
    end

    test "the listing does not run an extra count query" do
      sign_in_as(@admin)

      queries = capture_queries { get admin_players_path }

      assert_empty queries.grep(/SELECT COUNT/i)
    end

    test "rows of players whose name is blocked show no actions" do
      BlockedName.block!(@player.name)
      sign_in_as(@admin)

      get admin_players_path

      assert_player_row_actions @player, []
    end

    test "rows of visible players keep the hide and block name actions" do
      sign_in_as(@admin)

      get admin_players_path

      assert_player_row_actions @player, %w[ hide block_name ]
    end

    test "rows of hidden players keep the unhide and block name actions" do
      @player.update!(blocked: true)
      sign_in_as(@admin)

      get admin_players_path

      assert_player_row_actions @player, %w[ unhide block_name ]
    end

    test "unhide does not show a player whose name is blocked" do
      BlockedName.block!(@player.name)
      sign_in_as(@admin)

      patch unhide_admin_player_path(@player)

      assert_redirected_to admin_players_path
      assert_equal I18n.t("admin.players.unhide.name_blocked", name: @player.name), flash[:alert]
      assert @player.reload.blocked?
    end

    test "unhide still shows a hidden player whose name is free" do
      @player.update!(blocked: true)
      sign_in_as(@admin)

      patch unhide_admin_player_path(@player)

      assert_redirected_to admin_players_path
      assert_equal I18n.t("admin.players.unhide.notice", name: @player.name), flash[:notice]
      assert_not @player.reload.blocked?
    end

    test "the blocked names 422 still renders the players list" do
      sign_in_as(@admin)

      post admin_blocked_names_path, params: { blocked_name: { name: "" } }

      assert_response :unprocessable_entity
      assert_includes response.body, players(:ana).name
      assert_includes response.body, I18n.t("admin.players.index.title")
    end

    ROW_ACTIONS = %w[ hide unhide block_name ].freeze

    private
      def assert_player_row_actions(player, expected)
        assert_select "turbo-frame#players tbody tr", text: /#{Regexp.escape(player.name)}/ do
          ROW_ACTIONS.each do |action|
            assert_select "button",
                          text: I18n.t("admin.players.index.actions.#{action}"),
                          count: expected.include?(action) ? 1 : 0
          end
        end
      end

      def sign_in_as(user)
        post session_path, params: { email_address: user.email_address, password: "password123" }
        assert_redirected_to(user.score_editor? ? admin_scoring_path : admin_root_path)
      end

      def capture_queries(&block)
        counter = ActiveRecord::Assertions::QueryAssertions::SQLCounter.new
        ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
        counter.log
      end

      def count_queries(&block)
        capture_queries(&block).size
      end
  end
end
