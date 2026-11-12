class PlayersController < ApplicationController
  include HandlesPlayerNameForm

  allow_unauthenticated_access
  before_action :redirect_identified_player, only: %i[ new create ]
  before_action :require_player, only: %i[ edit update ]

  def new
    @player = Player.new
  end

  def create
    @player = Player.new(player_params)

    persist_player_name(@player) do |player|
      cookies.signed.permanent[TOKEN_COOKIE_NAME] = { value: player.token, httponly: true, same_site: :lax }
      redirect_to root_path
    end
  end

  def edit
    @player = current_player
  end

  def update
    @player = current_player
    @player.assign_attributes(player_params)

    persist_player_name(@player) do
      redirect_to root_path, notice: t("players.edit.notice")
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
