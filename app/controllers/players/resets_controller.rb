class Players::ResetsController < ApplicationController
  include RequirePlayer

  def new
  end

  def create
    cookies.delete(PlayerIdentification::TOKEN_COOKIE_NAME)
    redirect_to new_player_path
  end
end
