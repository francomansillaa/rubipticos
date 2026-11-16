module Admin
  class ScoringsController < BaseController
    skip_before_action :require_admin!
    before_action -> { authorize_roles!(:admin, :score_editor) }

    def show
    end
  end
end
