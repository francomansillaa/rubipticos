require "test_helper"

class MostPlayedCrypticTypeQueryTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "counts games started within the period grouped by cryptic type, ordered by count descending" do
    player = create_player
    create_started_game!(player: player, cryptic_type: "supresion", started_at: 1.day.ago)
    create_started_game!(player: player, cryptic_type: "supresion", started_at: 2.days.ago)
    create_started_game!(player: player, cryptic_type: "homofono", started_at: 3.days.ago)

    rows = MostPlayedCrypticTypeQuery.call(days: 30).rows
    supresion_row = rows.find { |row| row.cryptic_type == "supresion" }
    homofono_row = rows.find { |row| row.cryptic_type == "homofono" }

    assert_equal 2, supresion_row.games_count
    assert_equal 1, homofono_row.games_count
    assert_operator rows.index(supresion_row), :<, rows.index(homofono_row)
  end

  test "excludes games started outside the requested period" do
    player = create_player
    create_started_game!(player: player, cryptic_type: "sustitucion", started_at: 10.days.ago)

    rows = MostPlayedCrypticTypeQuery.call(days: 7).rows

    assert_nil rows.find { |row| row.cryptic_type == "sustitucion" }
  end

  test "does not count games that were never started" do
    player = create_player
    cryptic = create_cryptic!(source_id: "mp-pending", cryptic_type: "simbolos")
    player.games.create!(cryptic: cryptic, status: "pending")

    rows = MostPlayedCrypticTypeQuery.call(days: 30).rows

    assert_nil rows.find { |row| row.cryptic_type == "simbolos" }
  end

  test "falls back to the default of 30 days when days is not an allowed value" do
    player = create_player
    create_started_game!(player: player, cryptic_type: "combinada", started_at: 20.days.ago)

    result = MostPlayedCrypticTypeQuery.call(days: 999)

    assert_equal 30, result.days
    assert_equal 1, result.rows.find { |row| row.cryptic_type == "combinada" }.games_count
  end

  test "with days all it includes games started more than 365 days ago" do
    player = create_player
    create_started_game!(player: player, cryptic_type: "homofono", started_at: 400.days.ago)

    result = MostPlayedCrypticTypeQuery.call(days: MostPlayedCrypticTypeQuery::ALL_TIME)

    assert_equal MostPlayedCrypticTypeQuery::ALL_TIME, result.days
    assert_equal 1, result.rows.find { |row| row.cryptic_type == "homofono" }.games_count
  end

  test "counts a blocked player's game" do
    player = create_player(blocked: true)
    create_started_game!(player: player, cryptic_type: "inversion", started_at: 1.day.ago)

    rows = MostPlayedCrypticTypeQuery.call(days: 30).rows

    assert_equal 1, rows.find { |row| row.cryptic_type == "inversion" }.games_count
  end

  test "orders types with the same count by cryptic type name" do
    player = create_player
    2.times { create_started_game!(player: player, cryptic_type: "supresion", started_at: 1.day.ago) }
    2.times { create_started_game!(player: player, cryptic_type: "homofono", started_at: 1.day.ago) }
    create_started_game!(player: player, cryptic_type: "inversion", started_at: 1.day.ago)

    created_types = [ "supresion", "homofono", "inversion" ]
    rows = MostPlayedCrypticTypeQuery.call(days: 30).rows.select { |row| created_types.include?(row.cryptic_type) }

    assert_equal [ "homofono", "supresion", "inversion" ], rows.map(&:cryptic_type)
    assert_equal [ 2, 2, 1 ], rows.map(&:games_count)
  end

  private
    def create_player(blocked: false)
      Player.create!(name: "Jugador #{SecureRandom.hex(4)}", blocked: blocked)
    end

    def create_started_game!(player:, cryptic_type:, started_at:)
      cryptic = create_cryptic!(source_id: "mp-#{SecureRandom.hex(4)}", cryptic_type: cryptic_type)
      player.games.create!(cryptic: cryptic, status: "solved", started_at: started_at, finished_at: started_at + 5.minutes)
    end
end
