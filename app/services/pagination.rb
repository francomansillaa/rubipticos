class Pagination
  PER_PAGE_VALUES = %w[ 10 20 50 all ].freeze
  DEFAULT_PER_PAGE = "20"

  attr_reader :total, :page, :per_page

  def initialize(total:, page:, per_page:)
    @total = total.to_i
    @per_page = normalize_per_page(per_page)
    @page = normalize_page(page)
  end

  def total_pages
    return 1 if unlimited? || total.zero?

    (total.to_f / per_page.to_i).ceil
  end

  def offset
    unlimited? ? 0 : (page - 1) * per_page.to_i
  end

  def limit
    unlimited? ? nil : per_page.to_i
  end

  def first_item
    return 0 if total.zero?

    offset + 1
  end

  def last_item
    return 0 if total.zero?

    unlimited? ? total : [ offset + per_page.to_i, total ].min
  end

  def paginated?
    total_pages > 1
  end

  def apply(scope)
    scope.is_a?(Array) ? paginate_array(scope) : paginate_relation(scope)
  end

  WINDOW_RADIUS = 2

  def page_window
    visible = ([ 1, total_pages ] + (page - WINDOW_RADIUS..page + WINDOW_RADIUS).to_a)
      .select { |number| number.between?(1, total_pages) }
      .uniq
      .sort

    visible.each_with_object([]) do |number, items|
      previous = items.last
      if previous
        gap = number - previous
        items << previous + 1 if gap == 2
        items << :gap if gap > 2
      end
      items << number
    end
  end

  private
    def paginate_relation(relation)
      relation = relation.offset(offset)
      limit.nil? ? relation : relation.limit(limit)
    end

    def paginate_array(array)
      array = array.drop(offset)
      limit.nil? ? array : array.first(limit)
    end

    def unlimited?
      per_page == "all"
    end

    def normalize_per_page(value)
      candidate = value.to_s
      PER_PAGE_VALUES.include?(candidate) ? candidate : DEFAULT_PER_PAGE
    end

    def normalize_page(value)
      candidate = value.to_s.to_i
      return 1 if unlimited? || candidate < 1

      candidate.clamp(1, total_pages)
    end
end
