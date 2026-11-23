module Admin
  module Filterable
    extend ActiveSupport::Concern

    private
      def filters_from(permitted)
        return {} if params[:filters].blank?

        params.expect(filters: permitted).to_h.symbolize_keys
      end
  end
end
