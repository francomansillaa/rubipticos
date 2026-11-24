module Admin
  module PlayersHelper
    STATUS_BADGE_CLASSES = {
      "blocked" => "bg-danger",
      "hidden" => "bg-secondary",
      "visible" => "bg-success"
    }.freeze

    def player_status_options
      Player::STATUSES.map { |value| [ t("admin.players.index.filters.statuses.#{value}"), value ] }
    end

    def player_status_badge(player)
      status = player.status

      content_tag(:span, t("admin.players.index.statuses.#{status}"), class: "badge #{STATUS_BADGE_CLASSES.fetch(status)}")
    end
  end
end
