module Admin
  class PlayersController < BaseController
    before_action :set_player, only: %i[ hide unhide ]

    def index
      @last_reset_at = Setting.first&.leaderboard_reset_at
      @players = load_players(@last_reset_at)
      @blocked_names = BlockedName.order(:name)
      @blocked_name = BlockedName.new
    end

    def hide
      @player.update!(blocked: true)
      redirect_to admin_players_path, notice: t(".notice", name: @player.name)
    end

    def unhide
      @player.update!(blocked: false)
      redirect_to admin_players_path, notice: t(".notice", name: @player.name)
    end

    def reset_leaderboard
      setting = Setting.first_or_initialize(source_url: "")
      setting.update!(leaderboard_reset_at: Time.current)
      redirect_to admin_players_path, notice: t(".notice")
    end

    private
      def set_player
        @player = Player.find(params[:id])
      end

      def load_players(reset_at)
        since_at = reset_at || Time.zone.at(0)

        points_subquery = Game.where(status: "solved")
                              .where("finished_at >= ?", since_at)
                              .group(:player_id)
                              .select("player_id, SUM(points) AS total_points")

        Player.joins("LEFT JOIN (#{points_subquery.to_sql}) AS player_scores ON player_scores.player_id = players.id")
              .select("players.*, COALESCE(player_scores.total_points, 0) AS ranking_points")
              .order(Arel.sql("ranking_points DESC, players.name ASC"))
      end
  end
end
