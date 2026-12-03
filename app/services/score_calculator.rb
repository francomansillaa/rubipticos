class ScoreCalculator
  MINIMUM_POINTS = 10
  MINIMUM_TIME_FACTOR = Rational(1, 4)
  MAXIMUM_TIME_FACTOR = 1
  HINT_PENALTY_PER_HINT = Rational(1, 5)
  STREAK_BONUS_PER_DAY = Rational(1, 20)
  MAXIMUM_STREAK_FACTOR = Rational(3, 2)

  def self.call(base_points:, reference_seconds:, elapsed_seconds:, hints_used:, streak_days:, multiplier: 1)
    new(
      base_points: base_points,
      reference_seconds: reference_seconds,
      elapsed_seconds: elapsed_seconds,
      hints_used: hints_used,
      streak_days: streak_days,
      multiplier: multiplier
    ).call
  end

  def initialize(base_points:, reference_seconds:, elapsed_seconds:, hints_used:, streak_days:, multiplier: 1)
    @base_points = base_points
    @reference_seconds = reference_seconds
    @elapsed_seconds = elapsed_seconds
    @hints_used = hints_used
    @streak_days = streak_days
    @multiplier = multiplier
  end

  def call
    points = base_points * time_factor * hints_factor * streak_factor
    [ points.round, MINIMUM_POINTS ].max * multiplier
  end

  private
    attr_reader :base_points, :reference_seconds, :elapsed_seconds, :hints_used, :streak_days, :multiplier

    def time_factor
      return MAXIMUM_TIME_FACTOR if elapsed_seconds <= reference_seconds

      [ Rational(reference_seconds, elapsed_seconds), MINIMUM_TIME_FACTOR ].max
    end

    def hints_factor
      1 - HINT_PENALTY_PER_HINT * hints_used
    end

    def streak_factor
      [ 1 + STREAK_BONUS_PER_DAY * streak_days, MAXIMUM_STREAK_FACTOR ].min
    end
end
