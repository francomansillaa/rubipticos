require "test_helper"

class DailyGameStarterTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "starts a pending daily game for today's cryptic" do
    daily_cryptic = create_cryptic!(source_id: "daily-starter-1", answer: "MATE", daily_eligible: true)

    result = DailyGameStarter.call(player: players(:bruno))

    assert result.success?
    assert_not result.resumed
    assert_equal daily_cryptic, result.game.cryptic
    assert result.game.daily?
    assert result.game.pending?
  end

  test "resumes the player's open game instead of starting a new one" do
    create_cryptic!(source_id: "daily-starter-2", answer: "MATE", daily_eligible: true)
    first = DailyGameStarter.call(player: players(:bruno))
    assert first.success?

    second = DailyGameStarter.call(player: players(:bruno))

    assert second.success?
    assert second.resumed
    assert_equal first.game, second.game
  end

  test "returns no_daily_cryptic when there are no eligible cryptics" do
    result = DailyGameStarter.call(player: players(:bruno))

    assert_not result.success?
    assert_equal :no_daily_cryptic, result.error
    assert_nil result.game
  end

  test "returns already_played_daily when the player already played today's cryptic" do
    daily_cryptic = create_cryptic!(source_id: "daily-starter-3", answer: "MATE", daily_eligible: true)
    players(:bruno).games.create!(cryptic: daily_cryptic, status: :solved, started_at: Time.current, finished_at: Time.current)

    result = DailyGameStarter.call(player: players(:bruno))

    assert_not result.success?
    assert_equal :already_played_daily, result.error
    assert_nil result.game
  end

  test "returns already_played_daily when the player surrendered today's cryptic" do
    daily_cryptic = create_cryptic!(source_id: "daily-starter-6", answer: "MATE", daily_eligible: true)
    players(:bruno).games.create!(cryptic: daily_cryptic, status: :surrendered, started_at: Time.current,
                                   finished_at: Time.current, points: 0)

    result = DailyGameStarter.call(player: players(:bruno))

    assert_not result.success?
    assert_equal :already_played_daily, result.error
    assert_nil result.game
  end

  test "returns already_played_daily on a concurrent race for the same cryptic" do
    daily_cryptic = create_cryptic!(source_id: "daily-starter-4", answer: "MATE", daily_eligible: true)
    player = players(:bruno)
    games = player.games
    games.define_singleton_method(:create!) do |**|
      Game.create!(player: player, cryptic: daily_cryptic, status: :solved, started_at: Time.current, finished_at: Time.current)
      raise ActiveRecord::RecordNotUnique
    end

    result = DailyGameStarter.call(player: player)

    assert_not result.success?
    assert_equal :already_played_daily, result.error
    assert_nil result.game
  end

  test "re-raises RecordInvalid when the validation error is not the duplicate open game" do
    daily_cryptic = create_cryptic!(source_id: "daily-starter-5", answer: "MATE", daily_eligible: true)
    player = players(:bruno)
    games = player.games
    games.define_singleton_method(:create!) do |**|
      invalid_game = Game.new(player: player, cryptic: daily_cryptic, status: :pending, daily: true)
      invalid_game.errors.add(:base, "otro error")
      raise ActiveRecord::RecordInvalid, invalid_game
    end

    assert_raises(ActiveRecord::RecordInvalid) do
      DailyGameStarter.call(player: player)
    end
  end
end
