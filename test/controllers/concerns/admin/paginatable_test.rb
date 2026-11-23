require "test_helper"

module Admin
  class PaginatableTest < ActiveSupport::TestCase
    class PaginatableTestController
      include Admin::Paginatable

      attr_accessor :params

      def initialize(params = {})
        @params = ActionController::Parameters.new(params)
      end
    end

    test "defaults to page 1 and 20 per page" do
      pagination = PaginatableTestController.new.send(:paginate, User.all)

      assert_equal 1, pagination.page
      assert_equal "20", pagination.per_page
    end

    test "uses the page and per_page given in params" do
      15.times { |n| User.create!(email_address: "paginatable-#{n}@example.com", password: "password123", role: :admin) }

      pagination = PaginatableTestController.new(page: "2", per_page: "10").send(:paginate, User.all)

      assert_equal 2, pagination.page
      assert_equal "10", pagination.per_page
    end

    test "takes the total from the scope" do
      pagination = PaginatableTestController.new.send(:paginate, User.all)

      assert_equal User.count, pagination.total
    end

    test "does not raise when page or per_page arrive malformed" do
      assert_nothing_raised do
        PaginatableTestController.new(page: [ "1" ]).send(:paginate, User.all)
        PaginatableTestController.new(per_page: { a: "10" }).send(:paginate, User.all)
      end
    end
  end
end
