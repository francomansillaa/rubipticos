module Admin
  class StatisticsController < BaseController
    def show
      @most_played = MostPlayedCrypticTypeQuery.call(days: params[:days])
      @completion_percentages = PlayerCompletionPercentageQuery.call
      @average_solve_times = AverageSolveTimeByCrypticTypeQuery.call
    end
  end
end
