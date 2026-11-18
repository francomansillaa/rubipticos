class AverageSolveTimeByCrypticTypeQuery < ApplicationQuery
  Row = Struct.new(:cryptic_type, :avg_seconds, keyword_init: true)

  def call
    execute(sql, "solved").map { |row| build_row(row) }
  end

  private
    def build_row(row)
      Row.new(cryptic_type: row["cryptic_type"], avg_seconds: row["avg_seconds"]&.round)
    end

    def sql
      <<~SQL
        SELECT cryptics.cryptic_type AS cryptic_type,
               AVG(strftime('%s', games.finished_at) - strftime('%s', games.started_at)) AS avg_seconds
        FROM games
        INNER JOIN cryptics ON cryptics.id = games.cryptic_id
        WHERE games.status = ?
        GROUP BY cryptics.cryptic_type
        ORDER BY avg_seconds ASC
      SQL
    end
end
