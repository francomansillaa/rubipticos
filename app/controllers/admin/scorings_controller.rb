module Admin
  class ScoringsController < BaseController
    skip_before_action :require_admin!
    before_action -> { authorize_roles!(:admin, :score_editor) }

    def show
      load_scoring_records
    end

    def update
      @setting = Setting.current

      if @setting.update(setting_params)
        redirect_to admin_root_path, notice: t(".updated")
      else
        flash.now[:alert] = t(".invalid")
        render "admin/dashboard/show", status: :unprocessable_entity
      end
    end
    private
      def load_scoring_records
        @cryptic_type_scores = CrypticTypeScore.order(:id)
        @difficulty_settings = DifficultySetting.order(:id)
      end

      def update_cryptic_type_scores!
        scores_params.each do |id, attributes|
          record = CrypticTypeScore.find(id)
          record.update!(attributes.permit(:points))
        end
      end

      def update_difficulty_settings!
        difficulties_params.each do |id, attributes|
          record = DifficultySetting.find(id)
          record.update!(attributes.permit(:multiplier, :reference_seconds))
        end
      end

      def scores_params
        params.fetch(:cryptic_type_scores, {})
      end

      def difficulties_params
        params.fetch(:difficulty_settings, {})
      end
  end
end
