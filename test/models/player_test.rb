require "test_helper"

class PlayerTest < ActiveSupport::TestCase
  test "active_streak returns the current streak when the player played today" do
    player = players(:ana)
    player.update!(current_streak: 5, best_streak: 5, last_played_on: Date.current)

    assert_equal 5, player.active_streak
  end

  test "active_streak returns the current streak when the player last played yesterday" do
    player = players(:ana)
    player.update!(current_streak: 3, best_streak: 3, last_played_on: Date.current - 1.day)

    assert_equal 3, player.active_streak
  end

  test "active_streak returns 0 when the player last played before yesterday" do
    player = players(:ana)
    player.update!(current_streak: 3, best_streak: 3, last_played_on: Date.current - 2.days)

    assert_equal 0, player.active_streak
  end

  test "active_streak returns 0 when the player never played" do
    player = players(:ana)
    player.update!(current_streak: 0, best_streak: 0, last_played_on: nil)

    assert_equal 0, player.active_streak
  end

  test "active_streak accepts an explicit reference date" do
    player = players(:ana)
    reference_date = Date.new(2026, 11, 10)
    player.update!(current_streak: 4, best_streak: 4, last_played_on: reference_date - 1.day)

    assert_equal 4, player.active_streak(on: reference_date)
    assert_equal 0, player.active_streak(on: reference_date + 1.day)
  end

  test "uses the configured time zone instead of UTC when checking today" do
    player = players(:ana)
    player.update!(current_streak: 2, best_streak: 2, last_played_on: Date.new(2026, 11, 8))

    travel_to Time.utc(2026, 11, 10, 1, 0, 0) do
      assert_equal 2, player.active_streak
    end
  end

  test "open_game returns nil when the player has no games at all" do
    player = Player.create!(name: "Jugadora Sin Juegos")

    assert_nil player.open_game
  end

  test "open_game returns the pending game" do
    assert_equal games(:carla_facil), players(:carla).open_game
  end

  test "open_game returns the in_progress game" do
    assert_equal games(:diego_facil), players(:diego).open_game
  end

  test "open_game ignores solved and surrendered games" do
    player = players(:ana)
    player.games.create!(cryptic: cryptics(:facil_dos), status: :solved, started_at: 1.day.ago, finished_at: 1.day.ago)
    player.games.create!(cryptic: cryptics(:medio), status: :surrendered, started_at: 1.day.ago, finished_at: 1.day.ago, points: 0)

    assert_nil player.open_game
  end

  test "open_game ignores other players' open games" do
    player = Player.create!(name: "Jugadora Sin Juegos")

    assert_nil player.open_game
    assert_not_nil players(:carla).open_game
  end
end
