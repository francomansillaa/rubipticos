module LeaderboardsHelper
  def leaderboard_subtitle
    t("leaderboards.index.subtitle", limit: LeaderboardQuery::TOP_LIMIT)
  end

  def leaderboard_period_options(tab)
    LeaderboardQuery::TABS.map do |period|
      [ t("leaderboards.index.tabs.#{period}"), leaderboards_path(tab: period), period == tab ]
    end
  end

  def leaderboard_difficulty_options(tab, difficulty)
    all_option = [ t("leaderboards.index.difficulty_filter.all"), leaderboards_path(tab: tab), difficulty.blank? ]

    difficulty_options = Cryptic::DIFFICULTIES.map do |value|
      [ t("cryptics.difficulties.#{value}"), leaderboards_path(tab: tab, difficulty: value), value == difficulty ]
    end

    [ all_option, *difficulty_options ]
  end
end
