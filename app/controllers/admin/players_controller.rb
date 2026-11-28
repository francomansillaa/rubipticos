module Admin
  class PlayersController < BaseController
    include LoadsAdminPlayersIndex

    before_action :set_player, only: %i[ hide unhide ]

    def index
      load_players_index_data
    end

    def hide
      @player.update!(blocked: true)
      redirect_back_or_to admin_players_path, notice: t(".notice", name: @player.name)
    end

    def unhide
      if @player.name_blocked?
        redirect_back_or_to admin_players_path, alert: t(".name_blocked", name: @player.name)
      else
        @player.update!(blocked: false)
        redirect_back_or_to admin_players_path, notice: t(".notice", name: @player.name)
      end
    end

    def reset_leaderboard
      Setting.reset_leaderboard!
      redirect_to admin_players_path, notice: t(".notice")
    end

    private
      def set_player
        @player = Player.find(params[:id])
      end
  end
end
