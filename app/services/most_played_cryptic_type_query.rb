class MostPlayedCrypticTypeQuery < ApplicationQuery
  ALLOWED_DAYS = [ 7, 30, 90, 365 ].freeze
  ALL_TIME = "all"
  DEFAULT_DAYS = 30

  Row = Struct.new(:cryptic_type, :games_count, keyword_init: true)
  Result = Struct.new(:rows, :days, keyword_init: true)

  def initialize(days: DEFAULT_DAYS)
    @days = normalize(days)
  end

  def call
    Result.new(rows: rows, days: days)
  end

  private
    attr_reader :days

    def normalize(value)
      days = value.to_s
      return ALL_TIME if days == ALL_TIME
      return days.to_i if ALLOWED_DAYS.include?(days.to_i)

      DEFAULT_DAYS
    end

    def all_time?
      days == ALL_TIME
    end

    def rows
      execute(sql, *binds).map { |row| build_row(row) }
    end

    def binds
      all_time? ? [] : [ since_at ]
    end

    def build_row(row)
      Row.new(cryptic_type: row["cryptic_type"], games_count: row["games_count"])
    end

    def sql
      <<~SQL
        SELECT cryptics.cryptic_type AS cryptic_type,
               COUNT(*) AS games_count
        FROM games
        INNER JOIN cryptics ON cryptics.id = games.cryptic_id
        WHERE games.started_at IS NOT NULL
        #{since_filter_sql}
        GROUP BY cryptics.cryptic_type
        ORDER BY games_count DESC
      SQL
    end

    def since_filter_sql
      all_time? ? "" : "AND games.started_at >= ?"
    end

    def since_at
      Time.current - days.days
    end
end
