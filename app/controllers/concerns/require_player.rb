module RequirePlayer
  extend ActiveSupport::Concern

  included do
    allow_unauthenticated_access
    before_action :require_player
  end
end
