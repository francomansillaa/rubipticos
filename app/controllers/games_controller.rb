class GamesController < ApplicationController
  include RequirePlayer
  include OwnedGameLookup

  before_action :set_game, only: :show

  def create
    result = GameStarter.call(player: current_player, difficulty: game_params[:difficulty])

    unless result.success?
      return redirect_to root_path, alert: t("games.create.errors.#{result.error}")
    end

    notice = t("games.create.resumed_notice") if result.resumed
    redirect_to game_path(result.game), notice: notice
  end

  def show
  end

  private
    def set_game
      @game = find_owned_game(params[:id])
    end

    def game_params
      params.permit(:difficulty)
    end
end
