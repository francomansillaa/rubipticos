class Games::StartsController < ApplicationController
  include RequirePlayer
  include OwnedGameLookup

  def create
    game = find_owned_game(params[:game_id])
    game.start!

    redirect_to game
  end
end
