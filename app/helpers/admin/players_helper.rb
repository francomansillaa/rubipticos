module Admin
  module PlayersHelper
    def player_status_options
      Player::STATUSES.map { |value| [ t("admin.players.index.filters.statuses.#{value}"), value ] }
    end

    def player_per_page_options
      Pagination::PER_PAGE_VALUES.map { |value| [ value == "all" ? t("admin.players.index.filters.all") : value, value ] }
    end

    def player_filters_active?(filters)
      filters.values.any?(&:present?)
    end

    def player_pagination_path(filters, per_page, page)
      admin_players_path(filters: filters, per_page: per_page, page: page)
    end
  end
end
