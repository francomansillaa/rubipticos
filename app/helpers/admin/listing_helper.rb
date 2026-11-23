module Admin
  module ListingHelper
    def filters_active?(filters)
      filters.values.any?(&:present?)
    end

    def per_page_options
      Pagination::PER_PAGE_VALUES.map { |value| [ value == "all" ? t("admin.shared.filters.all") : value, value ] }
    end

    def listing_path(page:, per_page:, filters:)
      url_for(filters: filters, per_page: per_page, page: page)
    end

    def filter_select(name, options, selected, label)
      label_tag("filters_#{name}", label, class: "form-label") +
        select_tag(:"filters[#{name}]", options_for_select(options, selected), include_blank: t("admin.shared.filters.all"), class: "form-select form-select-sm", data: { action: "change->auto-submit#submit" })
    end
  end
end
