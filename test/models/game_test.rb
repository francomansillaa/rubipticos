require "test_helper"

class GameTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "belongs to a cryptic" do
    game = games(:ana_facil)
    assert_equal cryptics(:facil), game.cryptic
  end

  test "a cryptic has many games" do
    assert_includes cryptics(:facil).games, games(:ana_facil)
  end

  test "open scope includes only pending and in_progress games" do
    assert_includes Game.open, games(:carla_facil)
    assert_includes Game.open, games(:diego_facil)
    assert_not_includes Game.open, games(:ana_facil)
  end

  test "start! moves a pending game to in_progress and sets started_at" do
    game = games(:carla_facil)

    assert game.start!
    assert game.in_progress?
    assert_in_delta Time.current.to_f, game.started_at.to_f, 1.0
  end

  test "start! does not raise and does not overwrite started_at for a game already in progress" do
    game = games(:diego_facil)
    original_started_at = game.started_at

    assert_not game.start!
    assert game.in_progress?
    assert_equal original_started_at, game.reload.started_at
  end

  test "start! does not raise and does not act on a solved game" do
    game = games(:ana_facil)

    assert_not game.start!
    assert game.reload.solved?
  end

  test "start! called twice does not overwrite started_at" do
    game = games(:carla_facil)

    assert game.start!
    first_started_at = game.started_at

    assert_not game.start!
    assert_equal first_started_at, game.reload.started_at
  end

  test "solve! moves an in_progress game to solved and sets finished_at" do
    game = games(:diego_facil)

    assert game.solve!
    assert game.solved?
    assert_in_delta Time.current.to_f, game.finished_at.to_f, 1.0
  end

  test "solve! does not act on a pending game" do
    game = games(:carla_facil)

    assert_not game.solve!
    assert game.reload.pending?
    assert_nil game.finished_at
  end

  test "solve! does not overwrite finished_at when called twice" do
    game = games(:diego_facil)

    assert game.solve!
    first_finished_at = game.finished_at

    assert_not game.solve!
    assert_equal first_finished_at, game.reload.finished_at
  end

  test "surrender! moves an in_progress game to surrendered, sets finished_at and zeroes points" do
    game = games(:diego_facil)

    assert game.surrender!
    assert game.surrendered?
    assert_in_delta Time.current.to_f, game.finished_at.to_f, 1.0
    assert_equal 0, game.points
  end

  test "surrender! does not act on a solved game" do
    game = games(:ana_facil)
    original_finished_at = game.finished_at

    assert_not game.surrender!
    assert game.reload.solved?
    assert_equal original_finished_at, game.finished_at
  end

  test "surrender! does not update the player's streak" do
    game = games(:diego_facil)
    player = game.player

    assert game.surrender!
    assert_equal 0, game.points
    assert_nil game.streak_days
    assert_equal 0, player.reload.current_streak
    assert_nil player.last_played_on
  end

  test "finished? is true for solved and surrendered games, false otherwise" do
    assert games(:ana_facil).finished?
    assert_not games(:carla_facil).finished?
    assert_not games(:diego_facil).finished?

    diego = games(:diego_facil)
    diego.surrender!
    assert diego.finished?
  end

  test "request_hint! increments hints_used on an in_progress game" do
    game = games(:diego_facil)

    assert game.request_hint!
    assert_equal 1, game.hints_used
    assert_equal 1, game.reload.hints_used
  end

  test "request_hint! does not act on a pending game" do
    game = games(:carla_facil)

    assert_not game.request_hint!
    assert_equal 0, game.reload.hints_used
  end

  test "request_hint! does not act on a solved game" do
    game = games(:ana_facil)

    assert_not game.request_hint!
    assert_equal 0, game.reload.hints_used
  end

  test "request_hint! does not act on a surrendered game" do
    game = games(:diego_facil)
    game.surrender!

    assert_not game.request_hint!
    assert_equal 0, game.reload.hints_used
  end

  test "request_hint! stops at the hints available for the cryptic" do
    game = games(:diego_facil)

    4.times { assert game.request_hint! }
    assert_equal 4, game.reload.hints_used

    assert_not game.request_hint!
    assert_equal 4, game.reload.hints_used
  end

  test "request_hint! stops earlier on a cryptic with fewer hints available" do
    game = double_definition_game

    3.times { assert game.request_hint! }
    assert_equal 3, game.reload.hints_used

    assert_not game.request_hint!
    assert_equal 3, game.reload.hints_used
  end

  test "a player cannot have two open games at once" do
    game = Game.new(player: players(:carla), cryptic: cryptics(:facil_tres), status: :pending)

    assert_not game.valid?
    assert_includes game.errors[:base], "ya tenés una partida sin terminar"
  end

  test "a closed game does not block a new open game for the same player" do
    game = Game.new(player: players(:ana), cryptic: cryptics(:facil_dos), status: :pending)

    assert game.valid?
  end

  test "the database rejects a second open game for the same player" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      Game.insert!({ player_id: players(:carla).id, cryptic_id: cryptics(:facil_tres).id, status: "pending" })
    end
  end

  test "elapsed_seconds is nil for a pending game" do
    game = games(:carla_facil)

    assert_nil game.elapsed_seconds
  end

  test "elapsed_seconds counts from started_at to now while in progress" do
    game = games(:diego_facil)

    travel_to game.started_at + 42.seconds do
      assert_equal 42, game.elapsed_seconds
    end
  end

  test "elapsed_seconds grows as time passes while the game is still in progress" do
    game = games(:diego_facil)

    first = travel_to(game.started_at + 10.seconds) { game.elapsed_seconds }
    second = travel_to(game.started_at + 70.seconds) { game.elapsed_seconds }

    assert_equal 10, first
    assert_equal 70, second
  end

  test "elapsed_seconds is fixed between started_at and finished_at once the game is finished" do
    game = games(:ana_facil)
    game.started_at = Time.zone.parse("2026-01-01 10:00:00")
    game.finished_at = Time.zone.parse("2026-01-01 10:03:20")

    assert_equal 200, game.elapsed_seconds
  end

  private
    def double_definition_game
      player = Player.create!(token: "game-double-#{SecureRandom.hex(4)}", name: "Jugador Doble")
      cryptic = create_cryptic!(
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
