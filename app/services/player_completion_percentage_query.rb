class PlayerCompletionPercentageQuery < ApplicationQuery
  FINISHED_STATUSES = %w[solved surrendered].freeze
  TOP_LIMIT = 50

  Row = Struct.new(:player_id, :name, :finished_count, :solved_count, :percentage, keyword_init: true)

  def call
    execute(sql, "solved", *FINISHED_STATUSES, TOP_LIMIT).map { |row| build_row(row) }
  end

  private
    def build_row(row)
      Row.new(
        player_id: row["player_id"],
        name: row["name"],
        finished_count: row["finished_count"],
        solved_count: row["solved_count"],
        percentage: percentage_for(row)
      )
    end

    def percentage_for(row)
      (row["solved_count"].to_f / row["finished_count"] * 100).round
    end

    def sql
      <<~SQL
        SELECT players.id AS player_id,
               players.name AS name,
               COUNT(*) AS finished_count,
               SUM(CASE WHEN games.status = ? THEN 1 ELSE 0 END) AS solved_count
        FROM games
        INNER JOIN players ON players.id = games.player_id
        WHERE games.status IN (?, ?)
        GROUP BY players.id, players.name
        ORDER BY (solved_count * 1.0 / finished_count) DESC, finished_count DESC
        LIMIT ?
      SQL
    end
end
