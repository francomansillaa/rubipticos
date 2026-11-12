require "test_helper"

class LeaderboardQueryTest < ActiveSupport::TestCase
  test "ties in points are broken by the lower average time" do
    slow = create_player(name: "Jugador Lento")
    fast = create_player(name: "Jugador Rápido")
    create_solved_game(player: slow, cryptic: cryptics(:facil), points: 200, elapsed_seconds: 300)
    create_solved_game(player: fast, cryptic: cryptics(:medio), points: 200, elapsed_seconds: 100)

    rows = LeaderboardQuery.call(tab: "all_time").rows
    fast_position = rows.find { |row| row.player_id == fast.id }.position
    slow_position = rows.find { |row| row.player_id == slow.id }.position

    assert fast_position < slow_position
  end

  test "excludes blocked players from the rankings" do
    blocked = create_player(name: "Jugador Vetado", blocked: true)
    create_solved_game(player: blocked, cryptic: cryptics(:facil), points: 900, elapsed_seconds: 10)

    rows = LeaderboardQuery.call(tab: "all_time").rows

    assert_not_includes rows.map(&:player_id), blocked.id
  end

  test "only counts games finished after the leaderboard reset" do
    settings(:one).update!(leaderboard_reset_at: 1.day.ago)
    player = create_player(name: "Jugador Reseteado")
    create_solved_game(player: player, cryptic: cryptics(:facil), points: 500, elapsed_seconds: 60, finished_at: 2.days.ago)
    create_solved_game(player: player, cryptic: cryptics(:medio), points: 50, elapsed_seconds: 60, finished_at: 1.hour.ago)

    row = LeaderboardQuery.call(tab: "all_time").rows.find { |r| r.player_id == player.id }

    assert_equal 50, row.points
    assert_equal 1, row.solved_count
  end

  test "the weekly tab only counts games finished this week" do
    player = create_player(name: "Jugador Semanal")
    create_solved_game(player: player, cryptic: cryptics(:facil), points: 500, elapsed_seconds: 60, finished_at: 2.weeks.ago)
    create_solved_game(player: player, cryptic: cryptics(:medio), points: 70, elapsed_seconds: 60, finished_at: Time.current)

    row = LeaderboardQuery.call(tab: "weekly").rows.find { |r| r.player_id == player.id }

    assert_equal 70, row.points
    assert_equal 1, row.solved_count
  end

  test "a player outside the top 20 shows up with their real position" do
    top_players = Array.new(20) { |index| create_player(name: "Jugador Top #{index}") }
    top_players.each_with_index do |player, index|
      create_solved_game(player: player, cryptic: cryptics(:facil), points: 1000 - index, elapsed_seconds: 60)
    end
    outsider = create_player(name: "Jugador Afuera")
    create_solved_game(player: outsider, cryptic: cryptics(:medio), points: 1, elapsed_seconds: 60)

    result = LeaderboardQuery.call(tab: "all_time", current_player: outsider)

    assert_equal 20, result.rows.size
    assert_not_includes result.rows.map(&:player_id), outsider.id
    assert_equal 21, result.current_player_row.position
  end

  private
    def create_player(name:, blocked: false)
      Player.create!(name: name, blocked: blocked)
    end

    def create_solved_game(player:, cryptic:, points:, elapsed_seconds:, hints_used: 0, finished_at: Time.current)
      player.games.create!(
        cryptic: cryptic,
        status: :solved,
        started_at: finished_at - elapsed_seconds.seconds,
        finished_at: finished_at,
        points: points,
        hints_used: hints_used
      )
    end
end
