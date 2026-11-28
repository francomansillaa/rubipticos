module HomeHelper
  def difficulty_scoring_summary(difficulty_setting)
    t("home.index.play_options.free.scoring",
      multiplier: number_with_precision(difficulty_setting.multiplier, precision: 2, strip_insignificant_zeros: true),
      reference: format_duration(difficulty_setting.reference_seconds))
  end
end
