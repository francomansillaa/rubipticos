module AdminAuthorization
  extend ActiveSupport::Concern

  private
    def require_admin!
      authorize_roles!(:admin)
    end

    def authorize_roles!(*allowed_roles)
      return if Current.user && allowed_roles.map(&:to_s).include?(Current.user.role)

      redirect_to fallback_admin_path, alert: t("admin.authorization.forbidden")
    end

    def fallback_admin_path
      Current.user&.score_editor? ? admin_scoring_path : admin_root_path
    end
end
