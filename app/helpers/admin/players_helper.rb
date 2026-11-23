module Admin
  module PlayersHelper
    def player_status_options
      Player::STATUSES.map { |value| [ t("admin.players.index.filters.statuses.#{value}"), value ] }
    end
  end
end
