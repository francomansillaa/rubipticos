class HomeController < ApplicationController
  include RequirePlayer

  before_action :redirect_to_open_game

  private
    def redirect_to_open_game
      open_game = current_player.games.open.first
      redirect_to game_path(open_game), notice: t("games.create.resumed_notice") if open_game
    end
end
