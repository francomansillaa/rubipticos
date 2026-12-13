module Admin
  module Paginatable
    extend ActiveSupport::Concern

    PER_PAGE_VALUES = %w[ 10 20 50 all ].freeze
    DEFAULT_PER_PAGE = "20"
    UNLIMITED_PER_PAGE = "all"

    included do
      helper_method :current_per_page
    end

    def self.normalize_per_page(value)
      candidate = value.to_s
      PER_PAGE_VALUES.include?(candidate) ? candidate : DEFAULT_PER_PAGE
    end

    private
      def paginate(collection)
        paginated = paginatable(collection).page(params.permit(:page)[:page])
        per_page = per_page_limit(paginated)
        paginated = paginated.per(per_page)

        paginated.out_of_range? ? paginated.page(paginated.total_pages).per(per_page) : paginated
      end

      def paginatable(collection)
        collection.is_a?(Array) ? Kaminari.paginate_array(collection) : collection
      end

      def current_per_page
        Paginatable.normalize_per_page(params.permit(:per_page)[:per_page])
      end

      def per_page_limit(paginated)
        per_page = current_per_page

        per_page == UNLIMITED_PER_PAGE ? [ paginated.total_count, 1 ].max : per_page.to_i
      end
  end
end
