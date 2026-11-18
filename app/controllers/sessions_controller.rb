class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: t("sessions.create.rate_limited") }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      if user.active?
        start_new_session_for user
        redirect_to after_authentication_url_for(user)
      else
        redirect_to new_session_path, alert: t("sessions.create.inactive_account")
      end
    else
      redirect_to new_session_path, alert: t("sessions.create.invalid_credentials")
    end
  end

  def destroy
    terminate_session
    redirect_to new_session_path, status: :see_other
  end

  private
    def after_authentication_url_for(user)
      session.delete(:return_to_after_authenticating) || default_admin_path_for(user)
    end

    def default_admin_path_for(user)
      user.score_editor? ? admin_scoring_path : admin_root_path
    end
end
