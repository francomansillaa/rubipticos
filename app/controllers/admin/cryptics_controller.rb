module Admin
  class CrypticsController < BaseController
    include Filterable

    FILTERS = %i[ difficulty cryptic_type status author ].freeze

    def index
      @filters = filters_from(FILTERS)
      scope = CrypticsQuery.call(**@filters)
      pagination_params = params.permit(:page, :per_page)
      @pagination = Pagination.new(total: scope.count, page: pagination_params[:page], per_page: pagination_params[:per_page])
      @cryptics = @pagination.apply(scope)
      @stats = CrypticStatsQuery.call(cryptic_ids: @cryptics.map(&:id))
      @authors = CrypticsQuery.authors
    end

    def update
      cryptic = Cryptic.find(params[:id])

      if cryptic.update(cryptic_params)
        redirect_back_or_to admin_cryptics_path, notice: t(".updated", source_id: cryptic.source_id)
      else
        redirect_back_or_to admin_cryptics_path, alert: t(".failure", source_id: cryptic.source_id)
      end
    end

    private
      def cryptic_params
        params.expect(cryptic: [ :active, :daily_eligible ])
      end
  end
end
