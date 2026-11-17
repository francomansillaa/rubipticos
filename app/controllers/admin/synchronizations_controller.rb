module Admin
  class SynchronizationsController < BaseController
    HISTORY_LIMIT = 20

    def index
      @synchronizations = Synchronization.includes(:user).latest_first.limit(HISTORY_LIMIT)
    end

    def create
      result = CrypticSynchronizer.call(user: Current.user)

      case result.status
      when :synchronized
        redirect_to admin_synchronization_path(result.synchronization), notice: t(".synchronized")
      when :unchanged
        redirect_to admin_synchronizations_path, notice: t(".unchanged")
      else
        redirect_to admin_synchronizations_path, alert: t(".failed.#{result.error}")
      end
    end

    def show
      @synchronization = Synchronization.find(params[:id])
    end
  end
end
