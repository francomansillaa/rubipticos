module ApplicationHelper
  def format_duration(total_seconds)
    hours, remainder = total_seconds.divmod(3600)
    minutes, seconds = remainder.divmod(60)

    return format("%d:%02d:%02d", hours, minutes, seconds) if hours.positive?

    format("%d:%02d", minutes, seconds)
  end
end
