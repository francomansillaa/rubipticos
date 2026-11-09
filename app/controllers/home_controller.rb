class HomeController < ApplicationController
  allow_unauthenticated_access
  before_action :require_player
end
