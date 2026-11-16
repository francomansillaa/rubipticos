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

  test "played? returns true when the player has a game for the cryptic" do
    assert players(:carla).played?(cryptics(:facil_dos))
  end

  test "played? returns false when the player has no game for the cryptic" do
    assert_not players(:carla).played?(cryptics(:avanzado))
  end

  test "rejects names shorter than 3 characters" do
    player = Player.new(name: "Ab")

    assert_not player.valid?
    assert_includes player.errors[:name], "es demasiado corto (3 caracteres mínimo)"
  end

  test "rejects names longer than 20 characters" do
    player = Player.new(name: "A" * 21)

    assert_not player.valid?
    assert_includes player.errors[:name], "es demasiado largo (20 caracteres máximo)"
  end

  test "rejects a name with a leading space instead of trimming it" do
    player = Player.new(name: " Ana")

    assert_not player.valid?
    assert_includes player.errors[:name], "no puede empezar ni terminar con espacios"
  end

  test "rejects a name with a trailing space instead of trimming it" do
    player = Player.new(name: "Ana ")

    assert_not player.valid?
    assert_includes player.errors[:name], "no puede empezar ni terminar con espacios"
  end

  test "rejects a name that only differs in case from an existing player" do
    player = Player.new(name: players(:ana).name.upcase)

    assert_not player.valid?
    assert_includes player.errors[:name], "ya está en uso"
  end

  test "rejects a name that matches a blocked name regardless of case" do
    player = Player.new(name: blocked_names(:offensive_one).name.downcase)

    assert_not player.valid?
    assert_includes player.errors[:name], "no se puede usar"
  end

  test "rejects a name that only differs in case from an existing player, even with accented characters" do
    Player.create!(name: "Ángel")
    player = Player.new(name: "ÁNGEL")

    assert_not player.valid?
    assert_includes player.errors[:name], "ya está en uso"
  end

  test "rejects a name that matches a blocked name regardless of case, even with accented characters" do
    BlockedName.create!(name: "Ñandú")
    player = Player.new(name: "ÑANDÚ")

    assert_not player.valid?
    assert_includes player.errors[:name], "no se puede usar"
  end

  test "allows a name that only differs from an existing player in accents" do
    Player.create!(name: "Angel")
    player = Player.new(name: "Ángel")

    assert player.valid?
  end

  test "rejects a name in NFD when the same name already exists in NFC" do
    Player.create!(name: "\u00c1ngel")
    player = Player.new(name: "A\u0301ngel")

    assert_not player.valid?
    assert_includes player.errors[:name], "ya está en uso"
  end

  test "stores the name and the name key in NFC when the name is given in NFD" do
    player = Player.create!(name: "A\u0301ngel")

    assert_equal "\u00c1ngel", player.name
    assert_equal "\u00e1ngel", player.name_key
  end

  test "accepts a 20 character name given in NFD" do
    player = Player.new(name: ("A\u0301" * 20))

    assert player.valid?
    assert_equal 20, player.name.length
  end

  test "an existing player whose name was blocked later can still be saved" do
    player = players(:ana)
    BlockedName.create!(name: player.name)

    assert player.update(current_streak: 1)
  end

  test "rejects renaming a player to a name that is blocked" do
    player = players(:ana)

    assert_not player.update(name: blocked_names(:offensive_one).name)
    assert_includes player.errors[:name], "no se puede usar"
  end

  test "rejects renaming a player to a name already taken by another player" do
    player = players(:ana)

    assert_not player.update(name: players(:bruno).name.upcase)
    assert_includes player.errors[:name], "ya está en uso"
  end

  test "rejects renaming a player to a name with edge spaces" do
    player = players(:ana)

    assert_not player.update(name: " #{player.name}")
    assert_includes player.errors[:name], "no puede empezar ni terminar con espacios"
  end
end
