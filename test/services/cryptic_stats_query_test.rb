require "test_helper"

class CrypticStatsQueryTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "computes played, finished and solved counts, percentage and average time" do
    cryptic = create_cryptic!(source_id: "cs-main")
    create_game!(cryptic: cryptic, status: "solved", elapsed_seconds: 100)
    create_game!(cryptic: cryptic, status: "solved", elapsed_seconds: 200)
    create_game!(cryptic: cryptic, status: "surrendered", elapsed_seconds: 30)
    create_game!(cryptic: cryptic, status: "in_progress")

    stats = CrypticStatsQuery.call(cryptic_ids: [ cryptic.id ])[cryptic.id]

    assert_equal 4, stats.played_count
    assert_equal 3, stats.finished_count
    assert_equal 2, stats.solved_count
    assert_equal 67, stats.solved_percentage
    assert_equal 150, stats.average_seconds
  end

  test "omits cryptics that were never played" do
    cryptic = create_cryptic!(source_id: "cs-unplayed")

    assert_empty CrypticStatsQuery.call(cryptic_ids: [ cryptic.id ])
  end

  test "ignores games that never started" do
    cryptic = create_cryptic!(source_id: "cs-pending")
    create_game!(cryptic: cryptic, status: "pending")

    assert_empty CrypticStatsQuery.call(cryptic_ids: [ cryptic.id ])
  end

  test "has no average time when no game was solved" do
    cryptic = create_cryptic!(source_id: "cs-surrendered")
    create_game!(cryptic: cryptic, status: "surrendered", elapsed_seconds: 40)

    stats = CrypticStatsQuery.call(cryptic_ids: [ cryptic.id ])[cryptic.id]

    assert_equal 0, stats.solved_percentage
    assert_nil stats.average_seconds
  end

  test "only reports the requested cryptics" do
    requested = create_cryptic!(source_id: "cs-requested")
    other = create_cryptic!(source_id: "cs-other")
    create_game!(cryptic: requested, status: "solved", elapsed_seconds: 10)
    create_game!(cryptic: other, status: "solved", elapsed_seconds: 10)

    assert_equal [ requested.id ], CrypticStatsQuery.call(cryptic_ids: [ requested.id ]).keys
  end

  test "includes a blocked player's resolved game in all stats" do
    cryptic = create_cryptic!(source_id: "cs-blocked")
    create_game!(cryptic: cryptic, status: "solved", elapsed_seconds: 120, blocked: true)

    stats = CrypticStatsQuery.call(cryptic_ids: [ cryptic.id ])[cryptic.id]

    assert_equal 1, stats.played_count
    assert_equal 1, stats.finished_count
    assert_equal 1, stats.solved_count
    assert_equal 120, stats.average_seconds
  end

  private
    def create_game!(cryptic:, status:, elapsed_seconds: 0, blocked: false)
      player = Player.create!(name: "Jugador #{SecureRandom.hex(4)}", blocked: blocked)
      now = Time.current

      player.games.create!(
        cryptic: cryptic,
        status: status,
        started_at: status == "pending" ? nil : now - elapsed_seconds.seconds,
        finished_at: Game::OPEN_STATUSES.include?(status) ? nil : now
      )
    end
end
