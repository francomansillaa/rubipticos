module Admin
  class CrypticsController < BaseController
    include Paginatable

    def index
      @cryptics = paginate(Cryptic.ransack(params[:q]).result.order(:source_id))
      @stats = CrypticStatsQuery.call(cryptic_ids: @cryptics.map(&:id))
      @authors = Cryptic.authors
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
