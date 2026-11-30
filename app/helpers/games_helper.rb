module GamesHelper
  def scoring_note
    t("games.show.scoring_note",
      hint_penalty: number_with_precision(ScoreCalculator::HINT_PENALTY_PER_HINT, precision: 2))
  end

  def time_factor_note
    t("games.show.stats.time_factor_note", time_factor: ScoreCalculator::MAXIMUM_TIME_FACTOR)
  end
end
