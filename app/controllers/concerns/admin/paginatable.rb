module Admin
  module Paginatable
    extend ActiveSupport::Concern

    private
      def paginate(scope)
        pagination_params = params.permit(:page, :per_page)
        Pagination.new(total: scope.count, page: pagination_params[:page], per_page: pagination_params[:per_page])
      end
  end
end
