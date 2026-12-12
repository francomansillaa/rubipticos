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

  test "current_player_row is nil when the player is already within the top 20" do
    player = create_player(name: "Jugador Dentro")
    create_solved_game(player: player, cryptic: cryptics(:facil), points: 500, elapsed_seconds: 60)

    result = LeaderboardQuery.call(tab: "all_time", current_player: player)

    assert_includes result.rows.map(&:player_id), player.id
    assert_nil result.current_player_row
  end

  test "a player without solved games does not appear in the points tabs" do
    idle_player = create_player(name: "Jugador Inactivo")

    result = LeaderboardQuery.call(tab: "all_time", current_player: idle_player)

    assert_not_includes result.rows.map(&:player_id), idle_player.id
    assert_nil result.current_player_row
  end

  test "the best_streaks tab only includes players with an active streak, ranked by streak and tiebroken by best streak" do
    leader = create_player(name: "Jugador Racha Larga")
    leader.update!(current_streak: 5, best_streak: 10, last_played_on: Date.current)

    tied_high_best = create_player(name: "Jugador Mejor Racha")
    tied_high_best.update!(current_streak: 3, best_streak: 9, last_played_on: Date.current - 1.day)

    tied_low_best = create_player(name: "Jugador Racha Corta")
    tied_low_best.update!(current_streak: 3, best_streak: 4, last_played_on: Date.current)

    inactive = create_player(name: "Jugador Sin Racha")
    inactive.update!(current_streak: 7, best_streak: 7, last_played_on: Date.current - 2.days)

    rows = LeaderboardQuery.call(tab: "best_streaks").rows

    assert_equal [ leader.id, tied_high_best.id, tied_low_best.id ], rows.map(&:player_id)
    assert_not_includes rows.map(&:player_id), inactive.id
  end

  test "filters the points tabs by difficulty" do
    player = create_player(name: "Jugador Dificultad")
    create_solved_game(player: player, cryptic: cryptics(:facil), points: 100, elapsed_seconds: 60)
    create_solved_game(player: player, cryptic: cryptics(:medio), points: 200, elapsed_seconds: 60)

    row = LeaderboardQuery.call(tab: "all_time", difficulty: "facil").rows.find { |r| r.player_id == player.id }

    assert_equal 100, row.points
    assert_equal 1, row.solved_count
  end

  test "ties in points and average time are broken by the player id" do
    first = create_player(name: "Jugador Empate A")
    second = create_player(name: "Jugador Empate B")
    create_solved_game(player: second, cryptic: cryptics(:facil), points: 300, elapsed_seconds: 120)
    create_solved_game(player: first, cryptic: cryptics(:medio), points: 300, elapsed_seconds: 120)

    rows = LeaderboardQuery.call(tab: "all_time").rows
    first_row = rows.find { |row| row.player_id == first.id }
    second_row = rows.find { |row| row.player_id == second.id }

    assert_equal first_row.points, second_row.points
    assert_equal first_row.avg_seconds, second_row.avg_seconds
    assert_operator first_row.position, :<, second_row.position
  end

  test "no_hint_percentage is the rounded share of solved games without hints" do
    player = create_player(name: "Jugador Pistas")
    create_solved_game(player: player, cryptic: cryptics(:facil), points: 100, elapsed_seconds: 60)
    create_solved_game(player: player, cryptic: cryptics(:medio), points: 100, elapsed_seconds: 60, hints_used: 1)
    create_solved_game(player: player, cryptic: cryptics(:avanzado), points: 100, elapsed_seconds: 60, hints_used: 2)

    row = LeaderboardQuery.call(tab: "all_time").rows.find { |r| r.player_id == player.id }

    assert_equal 3, row.solved_count
    assert_equal 33, row.no_hint_percentage
  end

  test "a blocked player gets no row of their own" do
    blocked = create_player(name: "Jugador Tapado", blocked: true)
    create_solved_game(player: blocked, cryptic: cryptics(:facil), points: 900, elapsed_seconds: 10)

    result = LeaderboardQuery.call(tab: "all_time", current_player: blocked)

    assert_not_includes result.rows.map(&:player_id), blocked.id
    assert_nil result.current_player_row
  end

  test "builds the leaderboard without a query per player" do
    5.times do |index|
      player = create_player(name: "Jugador Consultas #{index}")
      create_solved_game(player: player, cryptic: cryptics(:facil), points: 100 + index, elapsed_seconds: 60)
    end

    assert_equal 5, LeaderboardQuery.call(tab: "all_time").rows.count { |row| row.name.start_with?("Jugador Consultas") }
    assert_queries_count(3) { ActiveRecord::Base.uncached { LeaderboardQuery.call(tab: "all_time") } }
  end

  test "ties in points are broken by the exact average time, not the rounded one" do
    higher_average = create_player(name: "Jugador Exacto B")
    lower_average = create_player(name: "Jugador Exacto A")
    create_solved_game(player: lower_average, cryptic: cryptics(:facil), points: 300, elapsed_seconds: 100)
    create_solved_game(player: higher_average, cryptic: cryptics(:facil), points: 100, elapsed_seconds: 100)
    create_solved_game(player: higher_average, cryptic: cryptics(:medio), points: 100, elapsed_seconds: 100)
    create_solved_game(player: higher_average, cryptic: cryptics(:avanzado), points: 100, elapsed_seconds: 101)

    rows = LeaderboardQuery.call(tab: "all_time").rows
    lower_average_row = rows.find { |row| row.player_id == lower_average.id }
    higher_average_row = rows.find { |row| row.player_id == higher_average.id }

    assert_equal [ 300, 300 ], [ lower_average_row.points, higher_average_row.points ]
    assert_equal [ 100, 100 ], [ lower_average_row.avg_seconds, higher_average_row.avg_seconds ]
    assert_operator higher_average.id, :<, lower_average.id
    assert_operator lower_average_row.position, :<, higher_average_row.position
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
