module Admin
  module UsersHelper
    def role_options
      User.roles.keys.map { |value| [ t("users.roles.#{value}"), value ] }
    end

    def user_status_options
      User::STATUSES.keys.map { |value| [ t("admin.users.index.statuses.#{value}"), value ] }
    end

    def user_per_page_options
      Pagination::PER_PAGE_VALUES.map { |value| [ value == "all" ? t("admin.users.index.filters.all") : value, value ] }
    end

    def filters_active?(filters)
      filters.values.any?(&:present?)
    end

    def user_pagination_path(filters, per_page, page)
      admin_users_path(filters: filters, per_page: per_page, page: page)
    end
  end
end
