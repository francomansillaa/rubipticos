require "test_helper"

class GameSolverTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  FIXED_NOW = Time.zone.parse("2026-11-10 10:00:00")

  test "the textbook example scores exactly 144 points" do
    cryptic_type_scores(:contenedor).update!(points: 100)
    difficulty_settings(:medio).update!(multiplier: 2, reference_seconds: 180)
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-example", name: "Jugador Ejemplo",
                               current_streak: 3, best_streak: 3, last_played_on: Date.current - 1.day)
      game = build_game(player: player)
      game.request_hint!
    end

    result = travel_to(FIXED_NOW + 240.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert game.solved?
    assert_equal 144, game.points
    assert_equal 4, game.streak_days
  end

  test "a daily game scores double the textbook example" do
    cryptic_type_scores(:contenedor).update!(points: 100)
    difficulty_settings(:medio).update!(multiplier: 2, reference_seconds: 180)
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-daily", name: "Jugador Diario",
                               current_streak: 3, best_streak: 3, last_played_on: Date.current - 1.day)
      game = build_game(player: player, daily: true)
      game.request_hint!
    end

    result = travel_to(FIXED_NOW + 240.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert game.solved?
    assert_equal 288, game.points
    assert_equal 4, game.streak_days
  end

  test "a daily game solved in the worst case still scores the doubled 10 point minimum" do
    cryptic_type_scores(:contenedor).update!(points: 10)
    difficulty_settings(:medio).update!(multiplier: 1, reference_seconds: 180)
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-daily-minimum", name: "Jugador Mínimo")
      game = build_game(player: player, daily: true)
      GameHints.new(game).available_count.times { game.request_hint! }
    end

    result = travel_to(FIXED_NOW + 60.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert game.solved?
    assert_equal 20, game.points
  end

  test "a non daily game does not get the doubled score" do
    cryptic_type_scores(:contenedor).update!(points: 100)
    difficulty_settings(:medio).update!(multiplier: 2, reference_seconds: 180)
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-not-daily", name: "Jugador No Diario",
                               current_streak: 3, best_streak: 3, last_played_on: Date.current - 1.day)
      game = build_game(player: player, daily: false)
      game.request_hint!
    end

    result = travel_to(FIXED_NOW + 240.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert_equal 144, game.points
  end

  test "the textbook variant without hints scores exactly 240 points" do
    cryptic_type_scores(:contenedor).update!(points: 100)
    difficulty_settings(:medio).update!(multiplier: 2, reference_seconds: 180)
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-variant", name: "Jugador Variante",
                               current_streak: 3, best_streak: 3, last_played_on: Date.current - 1.day)
      game = build_game(player: player)
    end

    result = travel_to(FIXED_NOW + 120.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert_equal 240, game.points
    assert_equal 4, game.streak_days
  end

  test "skipping a day cuts the streak and it restarts at 1" do
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-skip", name: "Jugador Salteado",
                               current_streak: 5, best_streak: 5, last_played_on: Date.current - 3.days)
      game = build_game(player: player)
    end

    result = travel_to(FIXED_NOW + 100.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert_equal 1, game.streak_days
    assert_equal 210, game.points
    assert_equal 1, game.player.reload.current_streak
  end

  test "two cryptics solved the same day get the same streak_days and the streak does not increase" do
    first_game = second_game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-same-day", name: "Jugador Mismo Día",
                               current_streak: 2, best_streak: 2, last_played_on: Date.current - 1.day)
      first_game = build_game(player: player, source_id: "game-solver-same-day-1", answer: "TORNO")
    end

    travel_to(FIXED_NOW + 50.seconds) { GameSolver.call(game: first_game) }

    travel_to FIXED_NOW do
      second_game = build_game(player: first_game.player, source_id: "game-solver-same-day-2", answer: "FORRO")
    end

    travel_to(FIXED_NOW + 50.seconds) { GameSolver.call(game: second_game) }

    first_game.reload
    second_game.reload
    assert_equal first_game.streak_days, second_game.streak_days
    assert_equal 3, first_game.streak_days
    assert_equal 3, first_game.player.reload.current_streak
  end

  test "changing the cryptic type score after solving does not change the saved points" do
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-later-change", name: "Jugador Posterior")
      game = build_game(player: player)
    end

    travel_to(FIXED_NOW + 100.seconds) { GameSolver.call(game: game) }
    game.reload
    original_points = game.points

    cryptic_type_scores(:contenedor).update!(points: 999)

    assert_equal original_points, game.reload.points
  end

  test "a game that is not in progress cannot be resolved twice" do
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-twice", name: "Jugador Dos Veces")
      game = build_game(player: player)
    end

    travel_to(FIXED_NOW + 100.seconds) { GameSolver.call(game: game) }
    game.reload
    points_after_first_solve = game.points
    streak_days_after_first_solve = game.streak_days

    result = travel_to(FIXED_NOW + 500.seconds) { GameSolver.call(game: game) }

    assert_not result
    game.reload
    assert_equal points_after_first_solve, game.points
    assert_equal streak_days_after_first_solve, game.streak_days
  end

  test "requesting every hint of a double definition applies the 0,4 hint factor instead of 0,2" do
    cryptic_type_scores(:doble_definicion).update!(points: 100)
    difficulty_settings(:facil).update!(multiplier: 1, reference_seconds: 60)
    game = nil

    travel_to FIXED_NOW do
      player = Player.create!(token: "game-solver-double", name: "Jugador Doble")
      game = build_double_definition_game(player: player)
      GameHints.new(game).available_count.times { game.request_hint! }
    end

    result = travel_to(FIXED_NOW + 60.seconds) { GameSolver.call(game: game) }

    assert result
    game.reload
    assert_equal 3, game.hints_used
    assert_equal 42, game.points
  end

  private
    def build_game(player:, source_id: "game-solver-#{SecureRandom.hex(4)}", answer: "TORNO", daily: false)
      cryptic = create_cryptic!(source_id: source_id, answer: answer)
      player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current, daily: daily)
    end

    def build_double_definition_game(player:)
      cryptic = create_cryptic!(
        source_id: "game-solver-double-#{SecureRandom.hex(4)}",
        statement: "Golpe fuerte o bebida de malta",
        answer: "PUNCH",
        definitions: [ "Golpe fuerte", "bebida de malta" ],
        indicators: [],
        material: [],
        cryptic_type: "doble_definicion",
        difficulty: "facil",
        hint: "Pensá en inglés.",
        explanation: "PUNCH significa golpe y también es una bebida de malta."
      )
      player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current)
    end
end
