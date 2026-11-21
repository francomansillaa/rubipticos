require "test_helper"

module Admin
  class ListingHelperTest < ActionView::TestCase
    test "filters_active? is false when every value is blank" do
      assert_not filters_active?({})
      assert_not filters_active?(role: nil, email: "")
    end

    test "filters_active? is true when any value is present" do
      assert filters_active?(role: "admin", email: "")
    end

    test "per_page_options lists the known values with the shared label for all" do
      assert_equal(
        Pagination::PER_PAGE_VALUES.map { |value| [ value == "all" ? I18n.t("admin.shared.per_page.all") : value, value ] },
        per_page_options
      )
    end

    test "listing_path builds the current page url keeping the filters" do
      @request.path_parameters = { controller: "admin/users", action: "index" }

      path = listing_path(filters: { role: "admin", email: "" }, per_page: "10", page: 2)

      assert_equal "/admin/users?filters%5Bemail%5D=&filters%5Brole%5D=admin&page=2&per_page=10", path
    end
  end
end
