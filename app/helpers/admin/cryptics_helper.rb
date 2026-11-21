module Admin
  module CrypticsHelper
    COLUMNS = %i[ source_id statement type difficulty origin status daily played solved average_time actions ].freeze
    LOCKED_COLUMNS = %i[ source_id actions ].freeze
    TOGGLEABLE_COLUMNS = (COLUMNS - LOCKED_COLUMNS).freeze
    DEFAULT_HIDDEN_COLUMNS = %i[ origin daily average_time ].freeze

    def difficulty_options
      Cryptic::DIFFICULTIES.map { |value| [ t("cryptics.difficulties.#{value}"), value ] }
    end

    def type_options
      Cryptic::CRYPTIC_TYPES.map { |value| [ t("cryptics.types.#{value}"), value ] }
    end

    def status_options
      CrypticsQuery::STATUSES.keys.map { |value| [ t("admin.cryptics.index.status.#{value}"), value ] }
    end

    def solved_percentage_label(stats)
      return t("admin.cryptics.no_data") unless stats&.solved_percentage

      "#{stats.solved_percentage}%"
    end

    def average_time_label(stats)
      return t("admin.cryptics.no_data") unless stats&.average_seconds

      format_duration(stats.average_seconds)
    end

    def per_page_options
      Pagination::PER_PAGE_VALUES.map { |value| [ value == "all" ? t("admin.cryptics.index.filters.all") : value, value ] }
    end

    def toggleable_columns
      TOGGLEABLE_COLUMNS
    end

    def column_hidden_by_default?(column)
      DEFAULT_HIDDEN_COLUMNS.include?(column)
    end

    def column_classes(column, *extra)
      class_names(*extra, "d-none" => column_hidden_by_default?(column))
    end

    def filters_active?(filters)
      filters.any? { |_name, value| value.present? }
    end

    def pagination_path(filters, per_page, page)
      admin_cryptics_path(**filters, per_page: per_page, page: page)
    end
  end
end
