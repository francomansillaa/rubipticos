module Admin
  class BlockedNamesController < BaseController
    def create
      name = blocked_name_params[:name].to_s.strip
      existing = name.present? ? BlockedName.find_by(name_key: BlockedName.name_key_for(name)) : nil

      if existing
        hide_matching_players(existing.name_key)
        redirect_to admin_players_path, notice: t(".notice", name: existing.name)
        return
      end

      @blocked_name = BlockedName.new(name: name)

      if @blocked_name.save
        hide_matching_players(@blocked_name.name_key)
        redirect_to admin_players_path, notice: t(".notice", name: @blocked_name.name)
      else
        @last_reset_at = Setting.first&.leaderboard_reset_at
        @players = Player.order(:name)
        @blocked_names = BlockedName.order(:name)
        render "admin/players/index", status: :unprocessable_entity
      end
    end

    def destroy
      blocked_name = BlockedName.find(params[:id])
      blocked_name.destroy!
      redirect_to admin_players_path, notice: t(".notice", name: blocked_name.name)
    end

    private
      def blocked_name_params
        params.expect(blocked_name: [ :name ])
      end

      def hide_matching_players(name_key)
        Player.where(name_key: name_key).update_all(blocked: true)
      end
  end
end
