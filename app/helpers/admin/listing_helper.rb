module Admin
  module ListingHelper
    def filters_active?(filters)
      filters.values.any?(&:present?)
    end

    def per_page_options
      Paginatable::PER_PAGE_VALUES.map { |value| [ value == Paginatable::UNLIMITED_PER_PAGE ? t("admin.shared.filters.all") : value, value ] }
    end

    def current_per_page
      Paginatable.normalize_per_page(params[:per_page])
    end

    def filter_select(name, options, selected, label)
      label_tag("filters_#{name}", label, class: "form-label") +
        select_tag(:"filters[#{name}]", options_for_select(options, selected), include_blank: t("admin.shared.filters.all"), class: "form-select form-select-sm", data: { action: "change->auto-submit#submit" })
    end

    def filter_text_field(name, value, label)
      label_tag("filters_#{name}", label, class: "form-label") +
        text_field_tag(:"filters[#{name}]", value, class: "form-control form-control-sm", data: { action: "input->auto-submit#submit", auto_submit_target: "preserveFocus", auto_submit_delay_param: 300 })
    end
  end
end
