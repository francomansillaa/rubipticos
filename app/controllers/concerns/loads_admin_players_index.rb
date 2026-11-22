module LoadsAdminPlayersIndex
  extend ActiveSupport::Concern

  private
    def load_players_index_data(blocked_name: BlockedName.new)
      @last_reset_at = Setting.leaderboard_reset_at
      @players = Admin::PlayersQuery.call(since_at: @last_reset_at)
      @blocked_names = BlockedName.order(:name)
      @blocked_name = blocked_name
    end
end
