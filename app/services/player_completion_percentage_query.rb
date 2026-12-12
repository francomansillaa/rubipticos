class PlayerCompletionPercentageQuery < ApplicationQuery
  FINISHED_STATUSES = %w[solved surrendered].freeze
  TOP_LIMIT = 50

  Row = Struct.new(:player_id, :name, :finished_count, :solved_count, :percentage, keyword_init: true)

  def call
    counts = top_counts
    names = names_for(counts.map(&:first))

    counts.map { |player_id, finished_count, solved_count| build_row(player_id, names[player_id], finished_count, solved_count) }
  end

  private
    def top_counts
      counts.sort_by { |player_id, finished_count, solved_count| [ -solved_count.fdiv(finished_count), -finished_count, player_id ] }.first(TOP_LIMIT)
    end

    def counts
      solved_counts = Game.where(status: "solved").group(:player_id).count

      Game.where(status: FINISHED_STATUSES).group(:player_id).count.map do |player_id, finished_count|
        [ player_id, finished_count, solved_counts.fetch(player_id, 0) ]
      end
    end

    def names_for(player_ids)
      Player.where(id: player_ids).pluck(:id, :name).to_h
    end

    def build_row(player_id, name, finished_count, solved_count)
      Row.new(
        player_id: player_id,
        name: name,
        finished_count: finished_count,
        solved_count: solved_count,
        percentage: (solved_count.fdiv(finished_count) * 100).round
      )
    end
end
