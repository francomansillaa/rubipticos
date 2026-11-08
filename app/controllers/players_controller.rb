class PlayersController < ApplicationController
  allow_unauthenticated_access
  before_action :redirect_identified_player, only: %i[ new create ]

  def new
    @player = Player.new
  end

  def create
    @player = Player.new(player_params)

    if @player.save
      cookies.signed.permanent[TOKEN_COOKIE_NAME] = { value: @player.token, httponly: true, same_site: :lax }
      redirect_to root_path
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def player_params
      params.require(:player).permit(:name)
    end

    def redirect_identified_player
      redirect_to root_path if current_player
    end
end
