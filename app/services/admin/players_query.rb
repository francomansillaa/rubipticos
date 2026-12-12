module Admin
  class PlayersQuery < ApplicationQuery
    def initialize(since_at: Setting.leaderboard_reset_at, filters: nil)
      @since_at = since_at || Time.zone.at(0)
      @filters = filters
    end

    def call
      players = Player.filtered_by(@filters).to_a
      assign_listing_attributes(players)

      players.sort_by { |player| [ -player.ranking_points, player.name ] }
    end

    private
      def assign_listing_attributes(players)
        points = points_by_player
        blocked_name_keys = BlockedName.pluck(:name_key).to_set

        players.each do |player|
          player.ranking_points = points[player.id].to_i
          player.name_blocked = blocked_name_keys.include?(player.name_key)
        end
      end

      def points_by_player
        Game.solved.where(finished_at: @since_at..).group(:player_id).sum(:points)
      end
  end
end
