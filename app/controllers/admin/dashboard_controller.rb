module Admin
  class DashboardController < BaseController
    def show
      @setting = Setting.current
    end
  end
end
