class LeaderboardsController < ApplicationController
  allow_unauthenticated_access

  def index
    @tab = LeaderboardQuery::TABS.include?(params[:tab]) ? params[:tab] : "weekly"
    @difficulty = params[:difficulty]
    @leaderboard = LeaderboardQuery.call(tab: @tab, difficulty: @difficulty, current_player: current_player)
  end
end
