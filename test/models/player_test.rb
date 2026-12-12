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

  test "name_matching finds players regardless of case" do
    assert_includes Player.name_matching("ANA"), players(:ana)
    assert_includes Player.name_matching("ana fixture"), players(:ana)
  end

  test "name_matching finds players regardless of case, even with accented characters" do
    player = Player.create!(name: "Ñoño Ángel")

    assert_includes Player.name_matching("ÑOÑO"), player
    assert_includes Player.name_matching("ángel"), player
  end

  test "name_matching escapes % and _ wildcards" do
    Player.create!(name: "Ana_Wild")

    assert_empty Player.name_matching("ana%wild")
    assert_includes Player.name_matching("ana_wild"), Player.find_by!(name: "Ana_Wild")
  end

  test "name_matching returns all players when the term is blank" do
    assert_equal sorted_players, Player.name_matching("").to_a.sort_by(&:id)
    assert_equal sorted_players, Player.name_matching(nil).to_a.sort_by(&:id)
  end

  test "with_status visible returns players that are not blocked" do
    players(:ana).update!(blocked: true)

    result = Player.with_status("visible")

    assert_not_includes result, players(:ana)
    assert_includes result, players(:bruno)
  end

  test "with_status hidden returns manually blocked players whose name is not blocked" do
    players(:ana).update!(blocked: true)

    result = Player.with_status("hidden")

    assert_includes result, players(:ana)
    assert_not_includes result, players(:bruno)
  end

  test "with_status blocked returns players blocked through a blocked name" do
    player = Player.create!(name: "NombrePorBloquear")
    BlockedName.block!(player.name)

    result = Player.with_status("blocked")

    assert_includes result, player.reload
    assert_not_includes result, players(:ana)
  end

  test "a player blocked manually becomes hidden again once its name is unblocked" do
    blocked = BlockedName.create!(name: players(:ana).name)
    players(:ana).update_column(:blocked, true)

    assert_includes Player.with_status("blocked"), players(:ana)

    blocked.destroy!

    assert_includes Player.with_status("hidden"), players(:ana)
    assert_not_includes Player.with_status("blocked"), players(:ana)
  end

  test "with_status ignores invalid statuses and returns all players" do
    assert_equal sorted_players, Player.with_status("unknown").to_a.sort_by(&:id)
    assert_equal sorted_players, Player.with_status(nil).to_a.sort_by(&:id)
    assert_equal sorted_players, Player.with_status("").to_a.sort_by(&:id)
  end

  test "ransackable_scopes only exposes the name and status filters" do
    assert_equal %i[ name_matching with_status ], Player.ransackable_scopes
    assert_equal Player.ransackable_scopes, Player.ransackable_scopes_skip_sanitize_args
    assert_empty Player.ransackable_attributes
    assert_empty Player.ransackable_associations
  end

  test "ransack combines the name and status filters" do
    players(:ana).update!(blocked: true)

    result = Player.ransack(name_matching: "fixture", with_status: "hidden").result

    assert_includes result, players(:ana)
    assert_not_includes result, players(:bruno)
  end

  test "ransack ignores blank or invalid filter values" do
    assert_equal sorted_players, Player.ransack(name_matching: "", with_status: "invalid").result.to_a.sort_by(&:id)
    assert_equal sorted_players, Player.ransack(nil).result.to_a.sort_by(&:id)
  end

  test "ransack does not break when a scope filter arrives as a list" do
    assert_empty Player.ransack(name_matching: [ "one", "two" ]).result
    assert_equal sorted_players, Player.ransack(with_status: [ "hidden" ]).result.to_a.sort_by(&:id)
  end

  test "ransack searches names that look like booleans or numbers" do
    numeric = Player.create!(name: "Jugador 1")
    boolean = Player.create!(name: "true")

    assert_equal [ numeric ], Player.ransack(name_matching: "1").result.to_a
    assert_equal [ boolean ], Player.ransack(name_matching: "true").result.to_a
    assert_empty Player.ransack(name_matching: "0").result
  end

  test "ransack ignores attributes outside the allowlist" do
    assert_equal sorted_players, Player.ransack(token_eq: "nope", name_cont: "zzz").result.to_a.sort_by(&:id)
  end

  test "status is visible for a player that is not blocked" do
    assert_equal "visible", players(:ana).status
  end

  test "status is hidden for a blocked player whose name is not in the blocked names list" do
    players(:ana).update!(blocked: true)

    assert_equal "hidden", players(:ana).status
  end

  test "status is blocked for a blocked player whose name is in the blocked names list" do
    BlockedName.block!(players(:ana).name)

    assert_equal "blocked", players(:ana).reload.status
  end

  private
    def sorted_players
      Player.all.to_a.sort_by(&:id)
    end
end
