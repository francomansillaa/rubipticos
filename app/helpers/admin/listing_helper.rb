module Admin
  module ListingHelper
    def filters_active?(filters)
      filters.values.any?(&:present?)
    end

    def per_page_options
      Pagination::PER_PAGE_VALUES.map { |value| [ value == "all" ? t("admin.shared.per_page.all") : value, value ] }
    end

    def listing_path(page:, per_page:, filters:)
      url_for(filters: filters, per_page: per_page, page: page)
    end
  end
end
