module PlayerIdentification
  extend ActiveSupport::Concern

  TOKEN_COOKIE_NAME = :player_token

  included do
    helper_method :current_player
  end

  private
    def current_player
      Current.player ||= find_player_by_token
    end

    def find_player_by_token
      token = cookies.signed[TOKEN_COOKIE_NAME]
      Player.find_by(token: token) if token.present?
    end

    def require_player
      redirect_to new_player_path unless current_player
    end
end
