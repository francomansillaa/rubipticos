require "test_helper"

class AverageSolveTimeByCrypticTypeQueryTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "averages the official solve time of solved games grouped by cryptic type, ordered ascending" do
    player = create_player
    solve_game!(player: player, cryptic_type: "homofono", elapsed_seconds: 100)
    solve_game!(player: player, cryptic_type: "homofono", elapsed_seconds: 300)
    solve_game!(player: player, cryptic_type: "supresion", elapsed_seconds: 50)

    rows = AverageSolveTimeByCrypticTypeQuery.call
    homofono_row = rows.find { |row| row.cryptic_type == "homofono" }
    supresion_row = rows.find { |row| row.cryptic_type == "supresion" }

    assert_equal 200, homofono_row.avg_seconds
    assert_equal 50, supresion_row.avg_seconds
    assert_operator rows.index(supresion_row), :<, rows.index(homofono_row)
  end

  test "excludes surrendered games from the average" do
    player = create_player
    cryptic = create_cryptic!(source_id: "at-surrendered", cryptic_type: "simbolos")
    player.games.create!(cryptic: cryptic, status: "surrendered", started_at: 1.hour.ago, finished_at: Time.current)

    row = AverageSolveTimeByCrypticTypeQuery.call.find { |row| row.cryptic_type == "simbolos" }

    assert_nil row
  end

  test "includes a blocked player's resolved game in the average" do
    player = create_player(blocked: true)
    solve_game!(player: player, cryptic_type: "charada", elapsed_seconds: 80)

    row = AverageSolveTimeByCrypticTypeQuery.call.find { |row| row.cryptic_type == "charada" }

    assert_equal 80, row.avg_seconds
  end

  private
    def create_player(blocked: false)
      Player.create!(name: "Jugador #{SecureRandom.hex(4)}", blocked: blocked)
    end

    def solve_game!(player:, cryptic_type:, elapsed_seconds:)
      cryptic = create_cryptic!(source_id: "at-#{SecureRandom.hex(4)}", cryptic_type: cryptic_type)
      finished_at = Time.current
      player.games.create!(cryptic: cryptic, status: "solved", started_at: finished_at - elapsed_seconds.seconds, finished_at: finished_at)
    end
end
