module Admin
  module ListingHelper
    ACTIVE_FILTER_VALUES = { "active" => true, "inactive" => false }.freeze

    def filter_params
      query = params[:q]
      return {} unless query.is_a?(ActionController::Parameters)

      query.to_unsafe_h.select { |_name, value| value.is_a?(String) }
    end

    def filters_active?
      filter_params.any? { |_name, value| value.present? }
    end

    def active_options(scope)
      ACTIVE_FILTER_VALUES.map { |name, value| [ t("#{scope}.#{name}"), value ] }
    end

    def per_page_options
      Paginatable::PER_PAGE_VALUES.map { |value| [ value == Paginatable::UNLIMITED_PER_PAGE ? t("admin.shared.filters.all") : value, value ] }
    end

    def current_per_page
      Paginatable.normalize_per_page(params[:per_page])
    end

    def filter_select(name, options, label)
      label_tag("q_#{name}", label, class: "form-label") +
        select_tag("q[#{name}]", options_for_select(options, filter_params[name]), include_blank: t("admin.shared.filters.all"), class: "form-select form-select-sm", data: { action: "change->auto-submit#submit" })
    end

    def filter_text_field(name, label)
      label_tag("q_#{name}", label, class: "form-label") +
        text_field_tag("q[#{name}]", filter_params[name], class: "form-control form-control-sm", data: { action: "input->auto-submit#submit", auto_submit_target: "preserveFocus", auto_submit_delay_param: 300 })
    end
  end
end
