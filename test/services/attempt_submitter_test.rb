require "test_helper"

class AttemptSubmitterTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "a correct guess normalized with accents, case and spaces solves the game" do
    game = in_progress_game(answer: "JAMÓN")

    result = AttemptSubmitter.call(game: game, guess: "  jamon  ")

    assert result.success?
    assert result.correct
    assert game.reload.solved?
    assert_not_nil game.finished_at
  end

  test "ñ is distinct from n when comparing the guess" do
    game = in_progress_game(answer: "AÑO")

    result = AttemptSubmitter.call(game: game, guess: "ano")
    assert result.success?
    assert_not result.correct
    assert game.reload.in_progress?

    result = AttemptSubmitter.call(game: game, guess: "año")
    assert result.correct
    assert game.reload.solved?
  end

  test "a blank guess is rejected without saving or consuming an attempt" do
    game = in_progress_game

    result = AttemptSubmitter.call(game: game, guess: "   ")

    assert_not result.success?
    assert_equal :invalid_guess, result.error
    assert_equal 0, game.reload.attempts_count
  end

  test "a guess made only of punctuation is rejected without consuming an attempt" do
    game = in_progress_game

    result = AttemptSubmitter.call(game: game, guess: "¿-!?")

    assert_not result.success?
    assert_equal :invalid_guess, result.error
    assert_equal 0, game.reload.attempts_count
  end

  test "a guess with numbers is rejected without consuming an attempt and the game stays in progress" do
    game = in_progress_game(answer: "MORA")

    result = AttemptSubmitter.call(game: game, guess: "mora43")

    assert_not result.success?
    assert_equal :invalid_guess, result.error
    assert_equal 0, game.reload.attempts_count
    assert game.in_progress?

    result = AttemptSubmitter.call(game: game, guess: "mora")

    assert result.success?
    assert result.correct
    assert_equal 1, game.reload.attempts_count
    assert game.solved?
  end

  test "the fifth wrong attempt surrenders the game with zero points and reveals the answer" do
    game = in_progress_game(answer: "MORA")

    4.times { AttemptSubmitter.call(game: game, guess: "incorrecta") }
    result = AttemptSubmitter.call(game: game, guess: "incorrecta")

    assert result.success?
    assert_not result.correct
    assert game.reload.surrendered?
    assert_equal 0, game.points
    assert_equal 5, game.attempts_count
  end

  test "a correct guess on the fifth attempt solves the game instead of surrendering it" do
    game = in_progress_game(answer: "MORA")

    4.times { AttemptSubmitter.call(game: game, guess: "incorrecta") }
    result = AttemptSubmitter.call(game: game, guess: "mora")

    assert result.correct
    assert game.reload.solved?
    assert_equal 105, game.points
  end

  test "a correct guess on the fifth attempt still scores the minimum points when the factors would otherwise score less" do
    game = in_progress_game(answer: "MORA")

    GameHints.new(game).available_count.times { game.request_hint! }
    4.times { AttemptSubmitter.call(game: game, guess: "incorrecta") }
    result = travel_to(Time.current + 2.hours) { AttemptSubmitter.call(game: game, guess: "mora") }

    assert result.correct
    game.reload
    assert game.solved?
    assert_equal 5, game.attempts_count
    assert_equal ScoreCalculator::MINIMUM_POINTS, game.points
  end

  test "no further attempts are accepted after the fifth wrong attempt surrenders the game" do
    game = in_progress_game(answer: "MORA")

    5.times { AttemptSubmitter.call(game: game, guess: "incorrecta") }
    result = AttemptSubmitter.call(game: game, guess: "mora")

    assert_not result.success?
    assert_equal :not_in_progress, result.error
    assert_equal 5, game.reload.attempts_count
  end

  test "a correct guess saves points and streak_days through the full flow" do
    cryptic_type_scores(:contenedor).update!(points: 100)
    difficulty_settings(:medio).update!(multiplier: 2, reference_seconds: 180)
    fixed_now = Time.zone.parse("2026-11-10 10:00:00")
    game = nil

    travel_to fixed_now do
      player = Player.create!(token: "attempt-submitter-flow", name: "Jugador Flujo",
                               current_streak: 3, best_streak: 3, last_played_on: Date.current - 1.day)
      cryptic = create_cryptic!(source_id: "attempt-submitter-flow")
      game = player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current)
      game.request_hint!
    end

    result = travel_to(fixed_now + 240.seconds) { AttemptSubmitter.call(game: game, guess: "torno") }

    assert result.correct
    game.reload
    assert_equal 144, game.points
    assert_equal 4, game.streak_days
  end

  test "the saved attempt is marked correct when it matches and incorrect otherwise" do
    game = in_progress_game(answer: "MORA")

    wrong = AttemptSubmitter.call(game: game, guess: "incorrecta")
    assert_equal false, wrong.attempt.correct

    right = AttemptSubmitter.call(game: game, guess: "mora")
    assert_equal true, right.attempt.correct
  end

  test "a wrong attempt that is not the fifth reports the remaining attempts" do
    game = in_progress_game(answer: "MORA")

    result = AttemptSubmitter.call(game: game, guess: "incorrecta")

    assert result.success?
    assert_not result.correct
    assert_equal 4, result.remaining_attempts
    assert game.reload.in_progress?
  end

  test "rejects an attempt on a pending game" do
    result = AttemptSubmitter.call(game: games(:carla_facil), guess: "toro")

    assert_not result.success?
    assert_equal :not_in_progress, result.error
  end

  test "rejects an attempt on a solved game" do
    result = AttemptSubmitter.call(game: games(:ana_facil), guess: "mate")

    assert_not result.success?
    assert_equal :not_in_progress, result.error
  end

  test "rejects an attempt on a surrendered game" do
    game = games(:diego_facil)
    game.surrender!

    result = AttemptSubmitter.call(game: game, guess: "mora")

    assert_not result.success?
    assert_equal :not_in_progress, result.error
  end

  private
    def in_progress_game(answer: "MORA")
      player = Player.create!(token: "attempt-submitter-#{SecureRandom.hex(4)}", name: "Jugador Intentos")
      cryptic = create_cryptic!(
        source_id: "attempt-submitter-#{SecureRandom.hex(4)}",
        statement: "La palabra #{answer} aparece escondida en el enunciado de prueba",
        answer: answer,
        definitions: [ "prueba" ],
        indicators: [ "escondida" ],
        material: [ answer ],
        cryptic_type: "oculta",
        difficulty: "facil",
        hint: "La respuesta está escondida en el enunciado.",
        explanation: "Explicación de prueba."
      )
      player.games.create!(cryptic: cryptic, status: :in_progress, started_at: Time.current)
    end
end
