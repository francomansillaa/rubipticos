module Admin
  class UsersController < BaseController
    USER_ATTRIBUTES = %i[ email_address password password_confirmation role ].freeze
    FILTERS = %i[ role active email ].freeze

    before_action :set_user, only: %i[ edit update deactivate activate ]

    def index
      @filters = filter_params
      scope = User.filtered_by(@filters).order(:email_address)
      pagination_params = params.permit(:page, :per_page)
      @pagination = Pagination.new(total: scope.count, page: pagination_params[:page], per_page: pagination_params[:per_page])
      @users = @pagination.apply(scope)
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
      def filter_params
        return {} if params[:filters].blank?

        params.expect(filters: FILTERS).to_h.symbolize_keys
      end

      def set_user
        @user = User.find(params[:id])
      end

      def create_user_params
        params.expect(user: USER_ATTRIBUTES)
      end

      def update_user_params
        permitted = params.expect(user: USER_ATTRIBUTES)
        if permitted[:password].blank? && permitted[:password_confirmation].blank?
          permitted.except(:password, :password_confirmation)
        else
          permitted
        end
      end
  end
end
