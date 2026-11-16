class CrypticStatsQuery
  FINISHED_STATUSES = %w[solved surrendered].freeze

  Stats = Struct.new(:played_count, :finished_count, :solved_count, :solved_percentage, :average_seconds, keyword_init: true)

  def self.call(...)
    new(...).call
  end

  def initialize(cryptic_ids:)
    @cryptic_ids = cryptic_ids
  end

  def call
    rows_by_cryptic.transform_values { |rows| build_stats(rows) }
  end

  private
    attr_reader :cryptic_ids

    def rows_by_cryptic
      Game.where(cryptic_id: cryptic_ids)
          .where.not(started_at: nil)
          .pluck(:cryptic_id, :status, :started_at, :finished_at)
          .group_by(&:first)
    end

    def build_stats(rows)
      finished = rows.select { |_, status, _, _| FINISHED_STATUSES.include?(status) }
      solved = finished.select { |_, status, _, _| status == "solved" }

      Stats.new(
        played_count: rows.size,
        finished_count: finished.size,
        solved_count: solved.size,
        solved_percentage: percentage(solved.size, finished.size),
        average_seconds: average_seconds(solved)
      )
    end

    def percentage(part, total)
      return if total.zero?

      (part * 100.0 / total).round
    end

    def average_seconds(solved)
      return if solved.empty?

      (solved.sum { |_, _, started_at, finished_at| finished_at - started_at } / solved.size).round
    end
end
