module Admin
  class PlayersQuery < ApplicationQuery
    def initialize(since_at: Setting.leaderboard_reset_at)
      @since_at = since_at || Time.zone.at(0)
    end

    def call
      points_subquery = Game.solved
                            .where("finished_at >= ?", @since_at)
                            .group(:player_id)
                            .select("player_id, SUM(points) AS total_points")

      Player.joins("LEFT JOIN (#{points_subquery.to_sql}) AS player_scores ON player_scores.player_id = players.id")
            .select("players.*, COALESCE(player_scores.total_points, 0) AS ranking_points")
            .order(Arel.sql("ranking_points DESC, players.name ASC"))
    end
  end
end
