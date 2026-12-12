require "test_helper"

class PlayerCompletionPercentageQueryTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "computes the percentage of finished games solved per player, ordered by percentage then finished count" do
    high_percentage = create_player
    finish_game!(player: high_percentage, status: "solved")
    finish_game!(player: high_percentage, status: "solved")

    low_percentage = create_player
    finish_game!(player: low_percentage, status: "solved")
    finish_game!(player: low_percentage, status: "surrendered")

    rows = PlayerCompletionPercentageQuery.call
    high_row = rows.find { |row| row.player_id == high_percentage.id }
    low_row = rows.find { |row| row.player_id == low_percentage.id }

    assert_equal 100, high_row.percentage
    assert_equal 2, high_row.finished_count
    assert_equal 50, low_row.percentage
    assert_operator rows.index(high_row), :<, rows.index(low_row)
  end

  test "excludes open games from the finished and solved counts" do
    player = create_player
    finish_game!(player: player, status: "solved")
    open_game!(player: player)

    row = PlayerCompletionPercentageQuery.call.find { |row| row.player_id == player.id }

    assert_equal 1, row.finished_count
    assert_equal 1, row.solved_count
  end

  test "excludes players without any finished game" do
    player = create_player
    open_game!(player: player)

    assert_nil PlayerCompletionPercentageQuery.call.find { |row| row.player_id == player.id }
  end

  test "includes a blocked player with their completion percentage" do
    player = create_player(blocked: true)
    finish_game!(player: player, status: "solved")
    finish_game!(player: player, status: "surrendered")

    row = PlayerCompletionPercentageQuery.call.find { |row| row.player_id == player.id }

    assert_equal 50, row.percentage
    assert_equal 2, row.finished_count
  end

  test "orders players by percentage, then by finished count and then by id" do
    best_percentage = create_player
    3.times { finish_game!(player: best_percentage, status: "solved") }
    finish_game!(player: best_percentage, status: "surrendered")

    more_games = create_player
    2.times { finish_game!(player: more_games, status: "solved") }
    2.times { finish_game!(player: more_games, status: "surrendered") }

    fewer_games = create_player
    finish_game!(player: fewer_games, status: "solved")
    finish_game!(player: fewer_games, status: "surrendered")

    same_counts = create_player
    finish_game!(player: same_counts, status: "solved")
    finish_game!(player: same_counts, status: "surrendered")

    created_ids = [ best_percentage, more_games, fewer_games, same_counts ].map(&:id)
    rows = PlayerCompletionPercentageQuery.call.select { |row| created_ids.include?(row.player_id) }

    assert_equal [ best_percentage.id, more_games.id, fewer_games.id, same_counts.id ], rows.map(&:player_id)
    assert_equal [ 75, 50, 50, 50 ], rows.map(&:percentage)
    assert_equal [ 4, 4, 2, 2 ], rows.map(&:finished_count)
  end

  private
    def create_player(blocked: false)
      Player.create!(name: "Jugador #{SecureRandom.hex(4)}", blocked: blocked)
    end

    def finish_game!(player:, status:)
      cryptic = create_cryptic!(source_id: "pc-#{SecureRandom.hex(4)}")
      player.games.create!(cryptic: cryptic, status: status, started_at: 1.hour.ago, finished_at: Time.current)
    end

    def open_game!(player:)
      cryptic = create_cryptic!(source_id: "pc-#{SecureRandom.hex(4)}")
      player.games.create!(cryptic: cryptic, status: "in_progress", started_at: Time.current)
    end
end
