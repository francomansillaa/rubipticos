require "test_helper"

module Admin
  class ListingHelperTest < ActionView::TestCase
    test "filter_params ignores a q param that is not a hash of strings" do
      params[:q] = "x"
      assert_empty filter_params

      params[:q] = { role_eq: [ "admin" ] }
      assert_empty filter_params

      params[:q] = { role_eq: "admin" }
      assert_equal({ "role_eq" => "admin" }, filter_params)
    end

    test "filters_active? is false when there is no q param or every value is blank" do
      assert_not filters_active?

      params[:q] = { role_eq: nil, email_address_cont: "" }

      assert_not filters_active?
    end

    test "filters_active? is true when any value is present" do
      params[:q] = { role_eq: "admin", email_address_cont: "" }

      assert filters_active?
    end

    test "active_options maps the labels of a scope to the ransack booleans" do
      assert_equal(
        [ [ I18n.t("admin.users.index.statuses.active"), true ], [ I18n.t("admin.users.index.statuses.inactive"), false ] ],
        active_options("admin.users.index.statuses")
      )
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
      html = filter_select(:difficulty_eq, [ [ "Fácil", "facil" ] ], "Dificultad")

      assert_includes html, '<label class="form-label" for="q_difficulty_eq">Dificultad</label>'
      assert_includes html, '<select name="q[difficulty_eq]" id="q_difficulty_eq" class="form-select form-select-sm" data-action="change-&gt;auto-submit#submit">'
    end

    test "filter_select uses the shared label for the blank option" do
      html = filter_select(:difficulty_eq, [ [ "Fácil", "facil" ] ], "Dificultad")

      assert_includes html, "<option value=\"\">#{I18n.t('admin.shared.filters.all')}</option>"
    end

    test "filter_select marks the option selected by the q param" do
      params[:q] = { difficulty_eq: "facil" }

      html = filter_select(:difficulty_eq, [ [ "Fácil", "facil" ] ], "Dificultad")

      assert_includes html, '<option selected="selected" value="facil">Fácil</option>'
    end

    test "filter_select marks the boolean option selected by the q param" do
      params[:q] = { active_eq: "false" }

      html = filter_select(:active_eq, active_options("admin.users.index.statuses"), "Estado")

      assert_includes html, '<option selected="selected" value="false">'
    end

    test "filter_text_field renders a label pointing at the generated input id" do
      html = filter_text_field(:name_matching, "Nombre")

      assert_includes html, '<label class="form-label" for="q_name_matching">Nombre</label>'
      assert_includes html, '<input type="text" name="q[name_matching]" id="q_name_matching" class="form-control form-control-sm" data-action="input-&gt;auto-submit#submit" data-auto-submit-target="preserveFocus" data-auto-submit-delay-param="300" />'
    end

    test "filter_text_field keeps the value of the q param" do
      params[:q] = { name_matching: "ana" }

      html = filter_text_field(:name_matching, "Nombre")

      assert_includes html, 'value="ana"'
    end
  end
end
