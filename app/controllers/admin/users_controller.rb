module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[ edit update deactivate activate ]

    def index
      @users = User.order(:email_address)
    end

    def new
      @user = User.new(role: :score_editor)
    end

    def create
      @user = User.new(create_user_params)

      if @user.save
        redirect_to admin_users_path, notice: t(".notice")
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @user.update(update_user_params)
        redirect_to admin_users_path, notice: t(".notice")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def deactivate
      if @user.deactivate
        redirect_to admin_users_path, notice: t(".notice")
      else
        redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence
      end
    end

    def activate
      if @user.activate
        redirect_to admin_users_path, notice: t(".notice")
      else
        redirect_to admin_users_path, alert: @user.errors.full_messages.to_sentence
      end
    end

    private
      def set_user
        @user = User.find(params[:id])
      end

      def create_user_params
        params.require(:user).permit(:email_address, :password, :password_confirmation, :role)
      end

      def update_user_params
        permitted = params.require(:user).permit(:email_address, :password, :password_confirmation, :role, :active)
        if permitted[:password].blank? && permitted[:password_confirmation].blank?
          permitted.except(:password, :password_confirmation)
        else
          permitted
        end
      end
  end
end
