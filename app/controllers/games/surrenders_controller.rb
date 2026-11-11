class Games::SurrendersController < ApplicationController
  include RequirePlayer
  include OwnedGameLookup

  def create
    game = find_owned_game(params[:game_id])
    notice = t("games.surrenders.create.notice") if game.surrender!

    redirect_to game, notice: notice
  end
end
