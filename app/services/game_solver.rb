class GameSolver
  DAILY_POINTS_MULTIPLIER = 2

  def self.call(game:)
    new(game: game).call
  end

  def initialize(game:)
    @game = game
  end

  def call
    game.with_lock do
      return false unless game.in_progress?

      finished_at = Time.current
      elapsed_seconds = (finished_at - game.started_at).round
      streak_days = StreakUpdater.call(player: game.player, on: Date.current)

      points = ScoreCalculator.call(
        base_points: base_points,
        reference_seconds: difficulty_setting.reference_seconds,
        elapsed_seconds: elapsed_seconds,
        hints_used: game.hints_used,
        streak_days: streak_days,
        multiplier: points_multiplier
      )

      game.update!(status: :solved, finished_at: finished_at, points: points, streak_days: streak_days)
    end
  end

  private
    attr_reader :game

    def base_points
      cryptic_type_score.points * difficulty_setting.multiplier.to_r
    end

    def points_multiplier
      game.daily? ? DAILY_POINTS_MULTIPLIER : 1
    end

    def cryptic_type_score
      @cryptic_type_score ||= CrypticTypeScore.find_by!(cryptic_type: game.cryptic.cryptic_type)
    end

    def difficulty_setting
      @difficulty_setting ||= DifficultySetting.find_by!(difficulty: game.cryptic.difficulty)
    end
end
