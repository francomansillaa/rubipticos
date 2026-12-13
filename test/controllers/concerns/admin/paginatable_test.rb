require "test_helper"

module Admin
  class PaginatableTest < ActiveSupport::TestCase
    class PaginatableTestController < ActionController::Base
      include Admin::Paginatable

      attr_accessor :params

      def initialize(params = {})
        super()
        @params = ActionController::Parameters.new(params)
      end
    end

    ITEMS = (1..34).to_a

    test "defaults to the first page with 20 per page" do
      paginated = paginate(ITEMS)

      assert_equal 1, paginated.current_page
      assert_equal 20, paginated.limit_value
      assert_equal (1..20).to_a, paginated.to_a
    end

    test "accepts every valid per_page value" do
      assert_equal 10, paginate(ITEMS, per_page: "10").limit_value
      assert_equal 20, paginate(ITEMS, per_page: "20").limit_value
      assert_equal 50, paginate(ITEMS, per_page: "50").limit_value
    end

    test "all shows everything in a single page" do
      paginated = paginate(ITEMS, per_page: "all")

      assert_equal ITEMS.size, paginated.limit_value
      assert_equal 1, paginated.total_pages
      assert_equal ITEMS, paginated.to_a
    end

    test "all keeps a page size of at least one when there is nothing to show" do
      paginated = paginate([], per_page: "all")

      assert_equal 1, paginated.limit_value
      assert_empty paginated
    end

    test "falls back to 20 per page for invalid values" do
      [ nil, "7", "0", [ "20" ], { a: "20" } ].each do |value|
        assert_equal 20, paginate(ITEMS, per_page: value).limit_value
      end
    end

    test "falls back to the first page for invalid page values" do
      [ nil, "0", "-1", "abc", [ "1" ] ].each do |value|
        assert_equal 1, paginate(ITEMS, page: value, per_page: "10").current_page
      end
    end

    test "falls back to the last page when the page is beyond the total" do
      paginated = paginate(ITEMS, page: "999", per_page: "10")

      assert_equal 4, paginated.current_page
      assert_equal [ 31, 32, 33, 34 ], paginated.to_a
      assert_not paginated.out_of_range?
    end

    test "current_per_page defaults to 20" do
      assert_equal "20", current_per_page
    end

    test "current_per_page keeps a valid param" do
      assert_equal "all", current_per_page(per_page: "all")
    end

    test "current_per_page falls back to 20 for an invalid param" do
      assert_equal "20", current_per_page(per_page: "7")
    end

    test "current_per_page is exposed to the views" do
      assert_includes PaginatableTestController._helper_methods, :current_per_page
    end

    test "paginates an array keeping its order" do
      assert_equal (11..20).to_a, paginate(ITEMS, page: "2", per_page: "10").to_a
    end

    test "paginates a relation" do
      create_users(15)

      paginated = paginate(User.order(:email_address), page: "2", per_page: "10")

      assert_equal 2, paginated.current_page
      assert_equal User.order(:email_address).offset(10).limit(10).to_a, paginated.to_a
    end

    test "falls back to the last page of a relation when the page is beyond the total" do
      create_users(15)

      paginated = paginate(User.order(:email_address), page: "999", per_page: "10")

      assert_equal paginated.total_pages, paginated.current_page
      assert_not paginated.out_of_range?
    end

    private
      def paginate(collection, **params)
        PaginatableTestController.new(params).send(:paginate, collection)
      end

      def current_per_page(**params)
        PaginatableTestController.new(params).send(:current_per_page)
      end

      def create_users(count)
        count.times { |n| User.create!(email_address: "paginatable-#{n}@example.com", password: "password123", role: :admin) }
      end
  end
end
