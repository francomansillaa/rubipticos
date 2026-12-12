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
      counts.sort_by { |cryptic_type, games_count| [ -games_count, cryptic_type ] }
            .map { |cryptic_type, games_count| Row.new(cryptic_type: cryptic_type, games_count: games_count) }
    end

    def counts
      started_games.joins(:cryptic).group(cryptics: :cryptic_type).count
    end

    def started_games
      games = Game.where.not(started_at: nil)
      return games if all_time?

      games.where(started_at: since_at..)
    end

    def since_at
      Time.current - days.days
    end
end
