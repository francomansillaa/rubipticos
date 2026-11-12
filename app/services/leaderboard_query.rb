class LeaderboardQuery
  TABS = %w[weekly all_time best_streaks].freeze
  POINTS_TABS = %w[weekly all_time].freeze
  TOP_LIMIT = 20

  Row = Struct.new(:position, :player_id, :name, :points, :solved_count, :avg_seconds,
                    :no_hint_percentage, :current_streak, :best_streak, keyword_init: true)
  Result = Struct.new(:rows, :current_player_row, keyword_init: true)

  def self.call(tab:, difficulty: nil, current_player: nil)
    new(tab: tab, difficulty: difficulty, current_player: current_player).call
  end

  def initialize(tab:, difficulty: nil, current_player: nil)
    @tab = TABS.include?(tab) ? tab : "weekly"
    @difficulty = difficulty if POINTS_TABS.include?(@tab) && Cryptic::DIFFICULTIES.include?(difficulty)
    @current_player = current_player
  end

  def call
    Result.new(rows: top_rows, current_player_row: current_player_row)
  end

  private
    attr_reader :tab, :difficulty, :current_player

    def top_rows
      sql = "SELECT * FROM (#{ranked_sql}) ORDER BY position LIMIT ?"
      execute(sql, *ranked_binds, TOP_LIMIT).map { |row| build_row(row) }
    end

    def current_player_row
      return nil unless current_player

      sql = "SELECT * FROM (#{ranked_sql}) WHERE player_id = ?"
      row = execute(sql, *ranked_binds, current_player.id).first
      row && build_row(row)
    end

    def execute(sql, *binds)
      ApplicationRecord.connection.select_all(ApplicationRecord.sanitize_sql_array([ sql, *binds ])).to_a
    end

    def build_row(row)
      Row.new(
        position: row["position"],
        player_id: row["player_id"],
        name: row["name"],
        points: row["points"],
        solved_count: row["solved_count"],
        avg_seconds: row["avg_seconds"]&.round,
        no_hint_percentage: row["no_hint_percentage"]&.round,
        current_streak: row["current_streak"],
        best_streak: row["best_streak"]
      )
    end

    def ranked_sql
      <<~SQL
        SELECT players.id AS player_id,
               players.name AS name,
               COALESCE(stats.points_total, 0) AS points,
               COALESCE(stats.solved_count, 0) AS solved_count,
               stats.avg_seconds AS avg_seconds,
               stats.no_hint_percentage AS no_hint_percentage,
               #{active_streak_sql} AS current_streak,
               players.best_streak AS best_streak,
               RANK() OVER (ORDER BY #{order_clause}) AS position
        FROM players
        LEFT JOIN (#{stats_sql}) AS stats ON stats.player_id = players.id
        WHERE players.blocked = ?
      SQL
    end

    def ranked_binds
      binds = active_streak_binds
      binds += active_streak_binds if tab == "best_streaks"
      binds + stats_binds + [ false ]
    end

    def active_streak_sql
      "CASE WHEN players.last_played_on IN (?, ?) THEN players.current_streak ELSE 0 END"
    end

    def active_streak_binds
      [ Date.current, Date.current - 1.day ]
    end

    def stats_sql
      <<~SQL
        SELECT games.player_id AS player_id,
               SUM(games.points) AS points_total,
               COUNT(*) AS solved_count,
               AVG(strftime('%s', games.finished_at) - strftime('%s', games.started_at)) AS avg_seconds,
               AVG(CASE WHEN games.hints_used = 0 THEN 1.0 ELSE 0.0 END) * 100 AS no_hint_percentage
        FROM games
        INNER JOIN cryptics ON cryptics.id = games.cryptic_id
        WHERE games.status = ?
          AND games.finished_at >= ?
          #{difficulty_filter_sql}
        GROUP BY games.player_id
      SQL
    end

    def stats_binds
      binds = [ "solved", since_at ]
      binds << difficulty if difficulty
      binds
    end

    def difficulty_filter_sql
      difficulty ? "AND cryptics.difficulty = ?" : ""
    end

    def since_at
      reset_at = Setting.first&.leaderboard_reset_at
      return reset_at || Time.at(0) unless tab == "weekly"

      [ reset_at, Time.current.beginning_of_week ].compact.max
    end

    def order_clause
      return "#{active_streak_sql} DESC, players.best_streak DESC, players.id ASC" if tab == "best_streaks"

      "COALESCE(stats.points_total, 0) DESC, (stats.avg_seconds IS NULL) ASC, stats.avg_seconds ASC, players.id ASC"
    end
end
