require "test_helper"

class PaginationTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "defaults to the first page with 20 per page" do
    pagination = Pagination.new(total: 34, page: nil, per_page: nil)

    assert_equal 1, pagination.page
    assert_equal "20", pagination.per_page
  end

  test "accepts every valid per_page value" do
    %w[ 10 20 50 all ].each do |value|
      pagination = Pagination.new(total: 34, page: 1, per_page: value)

      assert_equal value, pagination.per_page
    end
  end

  test "falls back to 20 per page for invalid values" do
    [ nil, "7", [ "20" ], { a: "20" } ].each do |value|
      pagination = Pagination.new(total: 34, page: 1, per_page: value)

      assert_equal "20", pagination.per_page
    end
  end

  test "falls back to page 1 for invalid page values" do
    [ "abc", "0", "-1", nil, [ "1" ] ].each do |value|
      pagination = Pagination.new(total: 34, page: value, per_page: "10")

      assert_equal 1, pagination.page
    end
  end

  test "clamps a page beyond the total to the last page" do
    pagination = Pagination.new(total: 34, page: 999, per_page: "10")

    assert_equal 4, pagination.page
  end

  test "computes offset and limit" do
    pagination = Pagination.new(total: 34, page: 3, per_page: "10")

    assert_equal 20, pagination.offset
    assert_equal 10, pagination.limit
  end

  test "has no limit and forces page 1 with all" do
    pagination = Pagination.new(total: 34, page: 3, per_page: "all")

    assert_equal 1, pagination.page
    assert_equal 0, pagination.offset
    assert_nil pagination.limit
  end

  test "computes total_pages" do
    assert_equal 4, Pagination.new(total: 34, page: 1, per_page: "10").total_pages
    assert_equal 1, Pagination.new(total: 34, page: 1, per_page: "all").total_pages
  end

  test "computes first_item and last_item" do
    pagination = Pagination.new(total: 34, page: 2, per_page: "20")

    assert_equal 21, pagination.first_item
    assert_equal 34, pagination.last_item
  end

  test "paginated? is true only when there is more than one page" do
    assert Pagination.new(total: 34, page: 1, per_page: "20").paginated?
    assert_not Pagination.new(total: 10, page: 1, per_page: "20").paginated?
    assert_not Pagination.new(total: 34, page: 1, per_page: "all").paginated?
  end

  test "has no items when the total is zero" do
    pagination = Pagination.new(total: 0, page: 1, per_page: "20")

    assert_equal 0, pagination.first_item
    assert_equal 0, pagination.last_item
    assert_not pagination.paginated?
  end

  test "applies offset and limit to a scope" do
    12.times { |n| create_cryptic!(source_id: "pg-apply-#{n}") }
    pagination = Pagination.new(total: Cryptic.count, page: 1, per_page: "10")

    assert_equal 10, pagination.apply(Cryptic.order(:source_id)).to_a.size
  end

  test "applies offset and limit to an array" do
    items = (1..12).to_a

    assert_equal (1..10).to_a, Pagination.new(total: items.size, page: 1, per_page: "10").apply(items)
    assert_equal [ 11, 12 ], Pagination.new(total: items.size, page: 2, per_page: "10").apply(items)
    assert_equal items, Pagination.new(total: items.size, page: 1, per_page: "all").apply(items)
  end

  test "page_window shows every page when there are few pages" do
    assert_equal [ 1, 2, 3, 4 ], Pagination.new(total: 34, page: 1, per_page: "10").page_window
    assert_equal [ 1, 2, 3, 4 ], Pagination.new(total: 34, page: 4, per_page: "10").page_window
  end

  test "page_window shows a single page when there is only one" do
    assert_equal [ 1 ], Pagination.new(total: 0, page: 1, per_page: "10").page_window
    assert_equal [ 1 ], Pagination.new(total: 34, page: 1, per_page: "all").page_window
    assert_equal [ 1 ], Pagination.new(total: 10, page: 1, per_page: "10").page_window
  end

  test "page_window adds a gap between the window and the last page" do
    assert_equal [ 1, 2, 3, :gap, 20 ], Pagination.new(total: 200, page: 1, per_page: "10").page_window
    assert_equal [ 1, 2, 3, 4, 5, :gap, 20 ], Pagination.new(total: 200, page: 3, per_page: "10").page_window
  end

  test "page_window adds a gap on both sides when the current page is in the middle" do
    assert_equal [ 1, :gap, 8, 9, 10, 11, 12, :gap, 20 ], Pagination.new(total: 200, page: 10, per_page: "10").page_window
  end

  test "page_window merges the gap into a contiguous page when they are adjacent" do
    assert_equal [ 1, 2, 3, 4, 5, 6, 7, :gap, 20 ], Pagination.new(total: 200, page: 5, per_page: "10").page_window
    assert_equal [ 1, :gap, 14, 15, 16, 17, 18, 19, 20 ], Pagination.new(total: 200, page: 16, per_page: "10").page_window
  end

  test "page_window adds a gap near the last page" do
    assert_equal [ 1, :gap, 16, 17, 18, 19, 20 ], Pagination.new(total: 200, page: 18, per_page: "10").page_window
    assert_equal [ 1, :gap, 18, 19, 20 ], Pagination.new(total: 200, page: 20, per_page: "10").page_window
  end
end
