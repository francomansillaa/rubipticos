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
        [ [ "10", "10" ], [ "20", "20" ], [ "50", "50" ], [ I18n.t("admin.shared.filters.all"), "all" ] ],
        per_page_options
      )
    end

    test "current_per_page defaults to 20" do
      assert_equal "20", current_per_page
    end

    test "current_per_page keeps a valid param" do
      params[:per_page] = "all"

      assert_equal "all", current_per_page
    end

    test "current_per_page falls back to 20 for an invalid param" do
      params[:per_page] = "7"

      assert_equal "20", current_per_page
    end

    test "filter_select renders a label pointing at the generated select id" do
      html = filter_select(:difficulty, [ [ "Fácil", "facil" ] ], nil, "Dificultad")

      assert_includes html, '<label class="form-label" for="filters_difficulty">Dificultad</label>'
      assert_includes html, '<select name="filters[difficulty]" id="filters_difficulty" class="form-select form-select-sm" data-action="change-&gt;auto-submit#submit">'
    end

    test "filter_select uses the shared label for the blank option" do
      html = filter_select(:difficulty, [ [ "Fácil", "facil" ] ], nil, "Dificultad")

      assert_includes html, "<option value=\"\">#{I18n.t('admin.shared.filters.all')}</option>"
    end

    test "filter_select marks the selected option" do
      html = filter_select(:difficulty, [ [ "Fácil", "facil" ] ], "facil", "Dificultad")

      assert_includes html, '<option selected="selected" value="facil">Fácil</option>'
    end

    test "filter_text_field renders a label pointing at the generated input id" do
      html = filter_text_field(:name, nil, "Nombre")

      assert_includes html, '<label class="form-label" for="filters_name">Nombre</label>'
      assert_includes html, '<input type="text" name="filters[name]" id="filters_name" class="form-control form-control-sm" data-action="input-&gt;auto-submit#submit" data-auto-submit-target="preserveFocus" data-auto-submit-delay-param="300" />'
    end

    test "filter_text_field keeps the current value" do
      html = filter_text_field(:name, "ana", "Nombre")

      assert_includes html, 'value="ana"'
    end
  end
end
