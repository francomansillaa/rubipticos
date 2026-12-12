class AverageSolveTimeByCrypticTypeQuery < ApplicationQuery
  Row = Struct.new(:cryptic_type, :avg_seconds, keyword_init: true)

  def call
    averages.sort_by { |cryptic_type, avg_seconds| [ avg_seconds, cryptic_type ] }
            .map { |cryptic_type, avg_seconds| Row.new(cryptic_type: cryptic_type, avg_seconds: avg_seconds) }
  end

  private
    def averages
      elapsed_seconds_by_type.transform_values { |seconds| seconds.sum.fdiv(seconds.size).round }
    end

    def elapsed_seconds_by_type
      solved_games.group_by(&:first).transform_values do |games|
        games.map { |_cryptic_type, started_at, finished_at| finished_at.to_i - started_at.to_i }
      end
    end

    def solved_games
      Game.solved.joins(:cryptic).pluck(cryptics: :cryptic_type, games: [ :started_at, :finished_at ])
    end
end
