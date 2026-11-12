class LeaderboardsController < ApplicationController
  allow_unauthenticated_access

  def index
    @leaderboard = LeaderboardQuery.call(tab: params[:tab], difficulty: params[:difficulty], current_player: current_player)
    @tab = @leaderboard.tab
    @difficulty = @leaderboard.difficulty
  end
end
