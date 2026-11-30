require "test_helper"

class LeaderboardScreensTest < ActionDispatch::IntegrationTest
  setup do
    post player_path, params: { player: { name: "Jugadora Tabla" } }
    @player = Player.find_by!(name: "Jugadora Tabla")
  end

  test "the heading and the lead describe the table" do
    get leaderboards_url

    assert_response :success
    assert_select "h1.leaderboard-title", text: "Tabla de posiciones"
    assert_select "p.leaderboard-lead",
                  text: "Los #{LeaderboardQuery::TOP_LIMIT} mejores jugadores. Tu fila aparece resaltada."
  end

  test "the frame advances the url so the period and the difficulty stay in it" do
    get leaderboards_url(tab: "all_time", difficulty: "medio")

    assert_response :success
    assert_select "turbo-frame#leaderboard[data-turbo-action='advance']", 1
  end

  test "the period control marks the current period with aria-current" do
    get leaderboards_url(tab: "all_time")

    assert_response :success
    assert_select "nav.leaderboard-segment[aria-label=?]", "Período de la tabla" do
      assert_select "a.leaderboard-segment-option", LeaderboardQuery::TABS.size
      assert_select "a.leaderboard-segment-option.active[aria-current='page']", text: "Histórico"
      assert_select "a.leaderboard-segment-option[aria-current]", 1
      assert_select "a[href=?]", leaderboards_path(tab: "weekly"), text: "Esta semana"
      assert_select "a[href=?]", leaderboards_path(tab: "best_streaks"), text: "Mejores rachas"
    end
    assert_select "[role='tab']", count: 0
    assert_select "[role='tablist']", count: 0
  end

  test "the difficulty filter keeps its label and marks the chosen difficulty" do
    get leaderboards_url(tab: "all_time", difficulty: "medio")

    assert_response :success
    assert_select ".leaderboard-filter .leaderboard-filter-label#leaderboard-difficulty-label", text: "Dificultad"
    assert_select ".leaderboard-filter .leaderboard-segment[role='group'][aria-labelledby='leaderboard-difficulty-label']" do
      assert_select "a.leaderboard-segment-option", Cryptic::DIFFICULTIES.size + 1
      assert_select "a.leaderboard-segment-option.active[aria-current='page']", text: "Medio"
      assert_select "a[href=?]", leaderboards_path(tab: "all_time"), text: "Todas"
    end
  end

  test "the streaks period hides the difficulty filter" do
    get leaderboards_url(tab: "best_streaks")

    assert_response :success
    assert_select ".leaderboard-filter", count: 0
  end

  test "the table is inside a responsive card with a hidden caption naming the period" do
    get leaderboards_url(tab: "weekly")

    assert_response :success
    assert_select ".leaderboard-card .table-responsive table.leaderboard-table" do
      assert_select "caption.visually-hidden", text: "Tabla de posiciones · Esta semana"
      assert_select "thead th", 7
    end
  end

  test "the own row is highlighted with aria-current and a text marker" do
    create_solved_game(player: @player, cryptic: cryptics(:avanzado), points: 500)

    get leaderboards_url(tab: "all_time")

    assert_response :success
    assert_select "tbody tr.leaderboard-row-self[aria-current='true']", 1 do
      assert_select "td.leaderboard-position", text: "1"
      assert_select ".player-chip.player-chip-indigo", text: "Vos"
    end
    assert_select "tfoot", count: 0
  end

  test "the best streak is shown as a neutral chip next to the current streak" do
    create_solved_game(player: @player, cryptic: cryptics(:avanzado), points: 500)
    @player.update!(best_streak: 7)

    get leaderboards_url(tab: "all_time")

    assert_response :success
    assert_select "tr.leaderboard-row-self .player-chip.player-chip-neutral[title=?]", "Mejor racha: 7", text: "Mejor: 7"
  end

  test "a player outside the top keeps a full highlighted row in the table footer" do
    LeaderboardQuery::TOP_LIMIT.times do |index|
      create_solved_game(player: Player.create!(name: "Jugadora Top #{index}"), cryptic: cryptics(:facil), points: 1000 - index)
    end
    create_solved_game(player: @player, cryptic: cryptics(:avanzado), points: 1)

    get leaderboards_url(tab: "all_time")

    assert_response :success
    assert_select "tbody tr", LeaderboardQuery::TOP_LIMIT
    assert_select "tbody tr.leaderboard-row-self", count: 0
    assert_select "tfoot tr.leaderboard-row-self[aria-current='true']", 1 do
      assert_select "td.leaderboard-position", text: (LeaderboardQuery::TOP_LIMIT + 1).to_s
      assert_select "td", 7
      assert_select ".player-chip.player-chip-indigo", text: "Vos"
    end
  end

  test "a period without games keeps the empty message inside the table card" do
    get leaderboards_url(tab: "weekly", difficulty: "avanzado")

    assert_response :success
    assert_select ".leaderboard-card table.leaderboard-table tbody td.leaderboard-empty[colspan='7']",
                  text: "Todavía no hay nadie en la tabla de posiciones."
  end

  private
    def create_solved_game(player:, cryptic:, points:)
      player.games.create!(
        cryptic: cryptic,
        status: "solved",
        started_at: 1.hour.ago,
        finished_at: 1.hour.ago + 1.minute,
        points: points
      )
    end
end
