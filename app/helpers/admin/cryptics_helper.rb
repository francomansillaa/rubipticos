module Admin
  module CrypticsHelper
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
  end
end
