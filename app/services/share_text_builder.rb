class ShareTextBuilder
  def self.call(game:, url: nil)
    new(game: game, url: url).call
  end

  def initialize(game:, url: nil)
    @game = game
    @url = url
  end

  def call
    lines = [
      header_line,
      outcome_line,
      stats_line
    ]
    lines << I18n.t("games.share.cta", url: @url) if @url.present?
    lines.join("\n")
  end

  private
    def header_line
      I18n.t(
        "games.share.header",
        app_name: I18n.t("app.name"),
        source_id: @game.cryptic.source_id,
        difficulty: difficulty_label
      )
    end

    def difficulty_label
      I18n.t(
        "cryptics.difficulties.#{@game.cryptic.difficulty}",
        default: @game.cryptic.difficulty.to_s.humanize
      )
    end

    def outcome_line
      if @game.solved?
        I18n.t("games.share.solved", points: @game.points.to_i)
      else
        I18n.t("games.share.surrendered")
      end
    end

    def stats_line
      parts = [
        I18n.t("games.share.attempts", count: @game.attempts.count),
        I18n.t("games.share.hints", count: @game.hints_used.to_i)
      ]
      duration = formatted_duration
      parts << I18n.t("games.share.duration", time: duration) if duration
      parts.join(" · ")
    end

    def formatted_duration
      seconds = @game.elapsed_seconds
      return unless seconds

      total_seconds = [ seconds, 0 ].max
      format("%<minutes>02d:%<seconds>02d", minutes: total_seconds / 60, seconds: total_seconds % 60)
    end
end
