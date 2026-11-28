module Admin
  class BlockedNamesController < BaseController
    include LoadsAdminPlayersIndex

    def create
      result = BlockedName.block!(blocked_name_params[:name])

      if result.already_blocked?
        redirect_back_or_to admin_players_path, alert: t(".already_blocked", name: result.record.name)
      elsif result.blocked?
        redirect_back_or_to admin_players_path, notice: t(".notice", name: result.record.name)
      else
        load_players_index_data(blocked_name: result.record)
        render "admin/players/index", status: :unprocessable_entity
      end
    end

    def destroy
      blocked_name = BlockedName.find(params[:id])
      blocked_name.destroy!
      redirect_back_or_to admin_players_path, notice: t(".notice", name: blocked_name.name)
    end

    private
      def blocked_name_params
        params.expect(blocked_name: [ :name ])
      end
  end
end
