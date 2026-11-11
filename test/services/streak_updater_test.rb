require "test_helper"

class StreakUpdaterTest < ActiveSupport::TestCase
  test "starts a streak of 1 the first time a player ever plays" do
    player = players(:ana)

    streak = StreakUpdater.call(player: player, on: Date.current)

    assert_equal 1, streak
    assert_equal 1, player.reload.current_streak
    assert_equal 1, player.best_streak
    assert_equal Date.current, player.last_played_on
  end

  test "playing again on the same day does not change the streak" do
    player = players(:ana)
    today = Date.current
    StreakUpdater.call(player: player, on: today)

    streak = StreakUpdater.call(player: player, on: today)

    assert_equal 1, streak
    assert_equal 1, player.reload.current_streak
    assert_equal today, player.last_played_on
  end

  test "playing on the consecutive day increases the streak" do
    player = players(:ana)
    today = Date.current
    StreakUpdater.call(player: player, on: today)

    streak = StreakUpdater.call(player: player, on: today + 1.day)

    assert_equal 2, streak
    assert_equal 2, player.reload.current_streak
    assert_equal today + 1.day, player.last_played_on
  end

  test "skipping one or more days resets the streak to 1" do
    player = players(:ana)
    today = Date.current
    StreakUpdater.call(player: player, on: today)
    StreakUpdater.call(player: player, on: today + 1.day)

    streak = StreakUpdater.call(player: player, on: today + 3.days)

    assert_equal 1, streak
    assert_equal 1, player.reload.current_streak
  end

  test "best_streak keeps its highest value even after the current streak resets" do
    player = players(:ana)
    today = Date.current
    StreakUpdater.call(player: player, on: today)
    StreakUpdater.call(player: player, on: today + 1.day)
    StreakUpdater.call(player: player, on: today + 2.days)
    assert_equal 3, player.reload.best_streak

    StreakUpdater.call(player: player, on: today + 10.days)

    player.reload
    assert_equal 1, player.current_streak
    assert_equal 3, player.best_streak
  end

  test "uses the configured time zone instead of UTC when crossing midnight" do
    player = players(:ana)
    travel_to Time.utc(2026, 11, 10, 1, 0, 0) do
      assert_equal "2026-11-09", Date.current.to_s
      StreakUpdater.call(player: player)
    end

    travel_to Time.utc(2026, 11, 10, 4, 0, 0) do
      assert_equal "2026-11-10", Date.current.to_s
      streak = StreakUpdater.call(player: player)

      assert_equal 2, streak
    end
  end
end
