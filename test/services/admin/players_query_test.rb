require "test_helper"

module Admin
  class PlayersQueryTest < ActiveSupport::TestCase
    include CrypticBuilderTestHelper

    SCOPE_FILTERS = { name_matching: "qpl" }.freeze

    test "assigns only the points of solved games finished since the given time" do
      player = create_player("QplPuntos")
      solve_game!(player: player, points: 30, finished_at: 10.days.ago)
      solve_game!(player: player, points: 70, finished_at: 1.day.ago)
      surrender_game!(player: player, points: 500, finished_at: 1.day.ago)

      assert_equal 70, call(since_at: 2.days.ago).first.ranking_points
    end

    test "assigns zero points to a player without points in the period" do
      without_games = create_player("QplSinJuegos")
      only_old_points = create_player("QplVieja")
      solve_game!(player: only_old_points, points: 40, finished_at: 10.days.ago)

      players = call(since_at: 2.days.ago)

      assert_equal [ 0, 0 ], [ without_games, only_old_points ].map { |player| points_for(players, player) }
    end

    test "orders by points descending and then by name ascending" do
      second = create_player("QplB")
      third = create_player("QplA")
      first = create_player("QplC")
      solve_game!(player: second, points: 50, finished_at: 1.hour.ago)
      solve_game!(player: third, points: 50, finished_at: 1.hour.ago)
      solve_game!(player: first, points: 100, finished_at: 1.hour.ago)

      players = call(since_at: 1.day.ago)

      assert_equal [ first.name, third.name, second.name ], players.map(&:name)
      assert_equal [ 100, 50, 50 ], players.map(&:ranking_points)
    end

    test "marks the players whose name is blocked" do
      blocked_name = create_player("QplBloqueada")
      free_name = create_player("QplLibre")
      BlockedName.block!(blocked_name.name)

      players = call(since_at: 1.day.ago)

      assert players.find { |player| player.id == blocked_name.id }.name_blocked?
      assert_equal "blocked", players.find { |player| player.id == blocked_name.id }.status
      assert_not players.find { |player| player.id == free_name.id }.name_blocked?
      assert_equal "visible", players.find { |player| player.id == free_name.id }.status
    end

    test "keeps the filters of the given scope" do
      visible = create_player("QplVisible")
      hidden = create_player("QplOculta", blocked: true)

      by_status = call(since_at: 1.day.ago, filters: { name_matching: "qpl", with_status: "hidden" })
      by_name = call(since_at: 1.day.ago, filters: { name_matching: "qplvisible" })

      assert_equal [ hidden.id ], by_status.map(&:id)
      assert_equal [ visible.id ], by_name.map(&:id)
    end

    test "builds the listing without a query per player" do
      5.times do |index|
        player = create_player("QplMuchos#{index}")
        solve_game!(player: player, points: index, finished_at: 1.hour.ago)
        BlockedName.block!(player.name) if index.even?
      end

      assert_equal 5, call(since_at: 1.day.ago).size
      assert_queries_count(3) { ActiveRecord::Base.uncached { call(since_at: 1.day.ago) } }
    end

    private
      def call(since_at:, filters: SCOPE_FILTERS)
        Admin::PlayersQuery.call(since_at: since_at, scope: Player.ransack(filters).result)
      end

      def points_for(players, player)
        players.find { |row| row.id == player.id }.ranking_points
      end

      def create_player(name, blocked: false)
        Player.create!(name: name, blocked: blocked)
      end

      def solve_game!(player:, points:, finished_at:)
        create_game!(player: player, status: "solved", points: points, finished_at: finished_at)
      end

      def surrender_game!(player:, points:, finished_at:)
        create_game!(player: player, status: "surrendered", points: points, finished_at: finished_at)
      end

      def create_game!(player:, status:, points:, finished_at:)
        cryptic = create_cryptic!(source_id: "pq-#{SecureRandom.hex(4)}")
        player.games.create!(cryptic: cryptic, status: status, points: points,
                             started_at: finished_at - 1.minute, finished_at: finished_at)
      end
  end
end
