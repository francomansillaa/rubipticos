module LoadsAdminPlayersIndex
  extend ActiveSupport::Concern

  FILTERS = %i[ name status ].freeze

  private
    def load_players_index_data(blocked_name: BlockedName.new)
      @last_reset_at = Setting.leaderboard_reset_at
      @filters = player_filter_params
      scope = Admin::PlayersQuery.call(since_at: @last_reset_at, filters: @filters)
      pagination_params = params.permit(:page, :per_page)
      @pagination = Pagination.new(total: Player.filtered_by(@filters).count, page: pagination_params[:page], per_page: pagination_params[:per_page])
      @players = @pagination.apply(scope)
      @blocked_names = BlockedName.order(:name)
      @blocked_name = blocked_name
    end

    def player_filter_params
      return {} if params[:filters].blank?

      params.expect(filters: FILTERS).to_h.symbolize_keys
    end
end
