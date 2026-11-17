module Admin
  class ScoringsController < BaseController
    skip_before_action :require_admin!
    before_action -> { authorize_roles!(:admin, :score_editor) }

    def show
      load_records(ScoringUpdater.new)
    end

    def update
      updater = ScoringUpdater.new(scores_params, difficulties_params)

      if updater.save
        redirect_to admin_scoring_path, notice: t(".updated")
      else
        load_records(updater)
        flash.now[:alert] = t(".invalid")
        render :show, status: :unprocessable_entity
      end
    end

    private
      def load_records(updater)
        @cryptic_type_scores = updater.cryptic_type_scores
        @difficulty_settings = updater.difficulty_settings
      end

      def scores_params
        nested_params(:cryptic_type_scores, :points)
      end

      def difficulties_params
        nested_params(:difficulty_settings, :multiplier, :reference_seconds)
      end

      def nested_params(key, *attributes)
        collection = parameters!(params.fetch(key, {}))
        collection.keys.index_with { |id| parameters!(collection[id]).permit(*attributes) }
      end

      def parameters!(value)
        value.is_a?(ActionController::Parameters) ? value : raise(ActionController::BadRequest)
      end
  end
end
