module Admin
  class BaseController < ApplicationController
    include AdminAuthorization

    layout "admin"

    before_action :require_admin!
  end
end
