require "test_helper"

class GameStarterTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "does not select today's daily cryptic even when it is the only one of that difficulty" do
    Cryptic.where(difficulty: "facil").update_all(active: false)
    create_cryptic!(source_id: "game-starter-daily", answer: "MATE", difficulty: "facil", daily_eligible: true)

    result = travel_to(Date.current) { GameStarter.call(player: players(:bruno), difficulty: "facil") }

    assert_not result.success?
    assert_equal :no_cryptics_available, result.error
  end

  test "does not select a daily eligible cryptic that is not today's daily cryptic" do
    Cryptic.where(difficulty: "facil").update_all(active: false)
    create_cryptic!(source_id: "game-starter-daily-today", answer: "TORNO", difficulty: "medio", daily_eligible: true)
    upcoming = create_cryptic!(source_id: "game-starter-daily-upcoming", answer: "MATE", difficulty: "facil", daily_eligible: true)
    date = [ Date.current, Date.current + 1.day ].find { |candidate| DailyCrypticPicker.call(date: candidate) != upcoming }

    result = travel_to(date) { GameStarter.call(player: players(:bruno), difficulty: "facil") }

    assert_not result.success?
    assert_equal :no_cryptics_available, result.error
  end

  test "selects that same cryptic when it is not today's daily cryptic" do
    Cryptic.where(difficulty: "facil").update_all(active: false)
    cryptic = create_cryptic!(source_id: "game-starter-not-daily", answer: "MATE", difficulty: "facil", daily_eligible: false)

    result = travel_to(Date.current) { GameStarter.call(player: players(:bruno), difficulty: "facil") }

    assert result.success?
    assert_equal cryptic, result.game.cryptic
  end

  test "starts a pending game without a timer for the requested difficulty" do
    result = GameStarter.call(player: players(:bruno), difficulty: "facil")

    assert result.success?
    assert_not result.resumed
    assert_equal "facil", result.game.cryptic.difficulty
    assert result.game.pending?
    assert_nil result.game.started_at
  end

  test "never selects a cryptic the player already played" do
    result = GameStarter.call(player: players(:ana), difficulty: "facil")

    assert result.success?
    assert_not_equal cryptics(:facil), result.game.cryptic
    assert_includes [ cryptics(:facil_dos), cryptics(:facil_tres) ], result.game.cryptic
  end

  test "never selects an inactive cryptic" do
    result = GameStarter.call(player: players(:ana), difficulty: "medio")

    assert result.success?
    assert_equal cryptics(:medio), result.game.cryptic
  end

  test "returns the player's open game instead of starting a new one" do
    first = GameStarter.call(player: players(:bruno), difficulty: "facil")
    assert first.success?
    assert_not first.resumed

    second = GameStarter.call(player: players(:bruno), difficulty: "facil")

    assert second.success?
    assert second.resumed
    assert_equal first.game, second.game
  end

  test "resumes the open game even when a different difficulty is requested" do
    first = GameStarter.call(player: players(:bruno), difficulty: "facil")

    second = GameStarter.call(player: players(:bruno), difficulty: "medio")

    assert second.resumed
    assert_equal first.game, second.game
  end

  test "never gives the same player the same cryptic twice across several games" do
    chosen_cryptic_ids = []

    3.times do
      result = GameStarter.call(player: players(:bruno), difficulty: "facil")
      assert result.success?
      assert_not result.resumed
      chosen_cryptic_ids << result.game.cryptic_id
      result.game.update!(status: :solved, started_at: Time.current, finished_at: Time.current)
    end

    assert_equal chosen_cryptic_ids.uniq, chosen_cryptic_ids
  end

  test "returns no cryptics available once every active cryptic of that difficulty was played" do
    result = GameStarter.call(player: players(:bruno), difficulty: "medio")

    assert_not result.success?
    assert_equal :no_cryptics_available, result.error
    assert_nil result.game
  end

  test "returns invalid difficulty without raising for an unknown difficulty" do
    result = GameStarter.call(player: players(:bruno), difficulty: "imposible")

    assert_not result.success?
    assert_equal :invalid_difficulty, result.error
    assert_nil result.game
  end

  test "retries with another cryptic when the player_id and cryptic_id index rejects a concurrent duplicate" do
    player = players(:bruno)
    attempts = 0
    games = player.games
    real_create = games.method(:create!)
    games.define_singleton_method(:create!) do |**attrs|
      attempts += 1
      raise ActiveRecord::RecordNotUnique if attempts == 1

      real_create.call(**attrs)
    end

    result = GameStarter.call(player: player, difficulty: "facil")

    assert result.success?
    assert_not result.resumed
    assert_equal 2, attempts
  end

  test "returns the concurrently created open game when the open-game index rejects the insert" do
    player = players(:bruno)
    concurrent_cryptic_id = cryptics(:facil_tres).id
    concurrent_game = nil
    games = player.games
    real_create = games.method(:create!)
    games.define_singleton_method(:create!) do |**attrs|
      concurrent_game ||= real_create.call(cryptic_id: concurrent_cryptic_id, status: :pending)
      raise ActiveRecord::RecordNotUnique
    end

    result = GameStarter.call(player: player, difficulty: "facil")

    assert result.success?
    assert result.resumed
    assert_equal concurrent_game, result.game
  end

  test "returns no cryptics available after exhausting retries on persistent collisions" do
    player = players(:bruno)
    games = player.games
    games.define_singleton_method(:create!) { |**| raise ActiveRecord::RecordNotUnique }

    result = GameStarter.call(player: player, difficulty: "facil")

    assert_not result.success?
    assert_equal :no_cryptics_available, result.error
    assert_nil result.game
  end

  test "returns the concurrently created open game when create! raises RecordInvalid" do
    player = players(:bruno)
    concurrent_cryptic_id = cryptics(:facil_tres).id
    concurrent_game = nil
    games = player.games
    real_create = games.method(:create!)
    games.define_singleton_method(:create!) do |**attrs|
      concurrent_game ||= real_create.call(cryptic_id: concurrent_cryptic_id, status: :pending)
      raise ActiveRecord::RecordInvalid, concurrent_game
    end

    result = GameStarter.call(player: player, difficulty: "facil")

    assert result.success?
    assert result.resumed
    assert_equal concurrent_game, result.game
  end

  test "propagates RecordInvalid when there is no open game to recover" do
    player = players(:bruno)
    games = player.games
    games.define_singleton_method(:create!) { |**| raise ActiveRecord::RecordInvalid, Game.new }

    assert_raises(ActiveRecord::RecordInvalid) do
      GameStarter.call(player: player, difficulty: "facil")
    end
  end
end
