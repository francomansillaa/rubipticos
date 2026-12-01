class HomeController < ApplicationController
  include RequirePlayer

  before_action :redirect_to_open_game

  def index
    @welcome_text = Setting.current.welcome_text
    @daily_cryptic = DailyCrypticPicker.call
    @daily_already_played = @daily_cryptic.present? && current_player.played?(@daily_cryptic)
    @difficulty_settings = DifficultySetting.indexed_by_difficulty
  end

  private
    def redirect_to_open_game
      open_game = current_player.open_game
      redirect_to game_path(open_game), notice: t("games.create.resumed_notice") if open_game
    end
end
