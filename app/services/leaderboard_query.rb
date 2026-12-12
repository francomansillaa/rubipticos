class LeaderboardQuery
  TABS = %w[weekly all_time best_streaks].freeze
  DEFAULT_TAB = "weekly"
  POINTS_TABS = %w[weekly all_time].freeze
  TOP_LIMIT = 20

  Row = Struct.new(:position, :player_id, :name, :points, :solved_count, :avg_seconds,
                    :no_hint_percentage, :current_streak, :best_streak, keyword_init: true)
  Result = Struct.new(:rows, :current_player_row, :tab, :difficulty, keyword_init: true)

  SolvedGame = Struct.new(:player_id, :points, :started_at, :finished_at, :hints_used)
  Stats = Struct.new(:points, :solved_count, :avg_seconds, :no_hint_percentage, keyword_init: true)
  EMPTY_STATS = Stats.new(points: 0, solved_count: 0, avg_seconds: nil, no_hint_percentage: nil)

  def self.call(tab:, difficulty: nil, current_player: nil)
    new(tab: tab, difficulty: difficulty, current_player: current_player).call
  end

  def initialize(tab:, difficulty: nil, current_player: nil)
    @tab = TABS.include?(tab) ? tab : DEFAULT_TAB
    @difficulty = difficulty if POINTS_TABS.include?(@tab) && Cryptic::DIFFICULTIES.include?(difficulty)
    @current_player = current_player
  end

  def call
    ranked_rows = all_rows
    rows = ranked_rows.first(TOP_LIMIT)

    Result.new(rows: rows, current_player_row: current_player_row(ranked_rows, rows), tab: tab, difficulty: difficulty)
  end

  private
    attr_reader :tab, :difficulty, :current_player

    def all_rows
      ranked_entries.each_with_index.map { |(player, stats), index| build_row(player, stats, index + 1) }
    end

    def ranked_entries
      eligible_entries.sort_by { |player, stats| sort_key(player, stats) }
    end

    def eligible_entries
      return entries.select { |player, _stats| player.active_streak.positive? } if best_streaks?

      entries.select { |_player, stats| stats.solved_count.positive? }
    end

    def entries
      stats = stats_by_player

      Player.where(blocked: false).map { |player| [ player, stats.fetch(player.id, EMPTY_STATS) ] }
    end

    def sort_key(player, stats)
      return [ -player.active_streak, -player.best_streak, player.id ] if best_streaks?

      [ -stats.points, stats.avg_seconds ? 0 : 1, stats.avg_seconds, player.id ]
    end

    def build_row(player, stats, position)
      Row.new(
        position: position,
        player_id: player.id,
        name: player.name,
        points: stats.points,
        solved_count: stats.solved_count,
        avg_seconds: stats.avg_seconds&.round,
        no_hint_percentage: stats.no_hint_percentage,
        current_streak: player.active_streak,
        best_streak: player.best_streak
      )
    end

    def current_player_row(ranked_rows, rows)
      return nil unless current_player
      return nil if rows.any? { |row| row.player_id == current_player.id }

      ranked_rows.find { |row| row.player_id == current_player.id }
    end

    def stats_by_player
      solved_games.group_by(&:player_id).transform_values { |games| build_stats(games) }
    end

    def build_stats(games)
      Stats.new(
        points: games.sum { |game| game.points.to_i },
        solved_count: games.size,
        avg_seconds: average(games.map { |game| game.finished_at.to_i - game.started_at.to_i }),
        no_hint_percentage: percentage(games.count { |game| game.hints_used.zero? }, games.size)
      )
    end

    def solved_games
      scope = Game.solved.where(finished_at: since_at..).joins(:cryptic)
      scope = scope.where(cryptics: { difficulty: difficulty }) if difficulty

      scope.pluck(:player_id, :points, :started_at, :finished_at, :hints_used)
           .map { |attributes| SolvedGame.new(*attributes) }
    end

    def average(values)
      values.sum.fdiv(values.size)
    end

    def percentage(count, total)
      (count.fdiv(total) * 100).round
    end

    def best_streaks?
      !POINTS_TABS.include?(tab)
    end

    def since_at
      @since_at ||= begin
        reset_at = Setting.leaderboard_reset_at

        if tab == "weekly"
          [ reset_at, Time.current.beginning_of_week ].compact.max
        else
          reset_at || Time.zone.at(0)
        end
      end
    end
end
