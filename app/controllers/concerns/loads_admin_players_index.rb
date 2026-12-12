module LoadsAdminPlayersIndex
  extend ActiveSupport::Concern

  include Admin::Filterable
  include Admin::Paginatable

  FILTERS = %i[ name status ].freeze

  private
    def load_players_index_data(blocked_name: BlockedName.new)
      @last_reset_at = Setting.leaderboard_reset_at
      @filters = filters_from(FILTERS)
      players = Admin::PlayersQuery.call(since_at: @last_reset_at, filters: @filters)
      @pagination = paginate(Player.filtered_by(@filters))
      @players = @pagination.apply(players)
      @blocked_names = BlockedName.order(:name)
      @blocked_name = blocked_name
    end
end
