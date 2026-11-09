require "test_helper"

class GameTest < ActiveSupport::TestCase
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
end
