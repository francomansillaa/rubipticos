class StreaksController < ApplicationController
  include RequirePlayer

  def show
    @current_streak = current_player.active_streak
    @best_streak = current_player.best_streak
    @last_played_on = current_player.last_played_on
  end
end
