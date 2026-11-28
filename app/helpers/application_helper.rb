module ApplicationHelper
  def public_navigation_links
    [
      [ t("navigation.play"), root_path ],
      [ t("navigation.streak"), streak_path ],
      [ t("navigation.leaderboard"), leaderboards_path ]
    ]
  end

  def format_duration(total_seconds)
    hours, remainder = total_seconds.divmod(3600)
    minutes, seconds = remainder.divmod(60)

    return format("%d:%02d:%02d", hours, minutes, seconds) if hours.positive?

    format("%d:%02d", minutes, seconds)
  end

  def flash_class(level)
    case level.to_sym
    when :notice then "alert-success"
    when :alert  then "alert-danger"
    else "alert-info"
    end
  end
end
