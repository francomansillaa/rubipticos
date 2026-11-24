module Admin
  class PlayersQuery < ApplicationQuery
    def initialize(since_at: Setting.leaderboard_reset_at, filters: nil)
      @since_at = since_at || Time.zone.at(0)
      @filters = filters
    end

    def call
      points_subquery = Game.solved
                            .where("finished_at >= ?", @since_at)
                            .group(:player_id)
                            .select("player_id, SUM(points) AS total_points")

      Player.filtered_by(@filters)
            .joins("LEFT JOIN (#{points_subquery.to_sql}) AS player_scores ON player_scores.player_id = players.id")
            .joins("LEFT JOIN blocked_names ON blocked_names.name_key = players.name_key")
            .select("players.*, COALESCE(player_scores.total_points, 0) AS ranking_points, blocked_names.name_key IS NOT NULL AS name_blocked")
            .order(Arel.sql("ranking_points DESC, players.name ASC"))
    end
  end
end
