class Games::HintsController < ApplicationController
  include RequirePlayer
  include OwnedGameLookup

  def create
    game = find_owned_game(params[:game_id])
    game.request_hint!

    redirect_to game
  end
end
