class DailyGamesController < ApplicationController
  include RequirePlayer

  def create
    result = DailyGameStarter.call(player: current_player)

    unless result.success?
      return redirect_to root_path, alert: t("daily_games.create.errors.#{result.error}")
    end

    notice = t("games.create.resumed_notice") if result.resumed
    redirect_to game_path(result.game), notice: notice
  end
end
