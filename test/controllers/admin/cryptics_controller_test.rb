require "test_helper"

module Admin
  class CrypticsControllerTest < ActionDispatch::IntegrationTest
    include CrypticBuilderTestHelper

    setup do
      @admin = users(:one)
      @score_editor = users(:two)
    end

    test "an unauthenticated visitor is redirected to the login page" do
      get admin_cryptics_path

      assert_redirected_to new_session_path
    end

    test "a score editor cannot list the cryptics" do
      sign_in_as(@score_editor)

      get admin_cryptics_path

      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]
    end

    test "a score editor cannot update a cryptic" do
      cryptic = create_cryptic!(source_id: "ac-editor")
      sign_in_as(@score_editor)

      patch admin_cryptic_path(cryptic), params: { cryptic: { active: false } }

      assert_redirected_to admin_scoring_path
      assert cryptic.reload.active?
    end

    test "an admin sees every cryptic" do
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_response :success
      assert_select "tbody tr", count: Cryptic.count
    end

    test "filters by difficulty" do
      create_cryptic!(source_id: "ac-filter", difficulty: "avanzado")
      sign_in_as(@admin)

      get admin_cryptics_path(q: { difficulty_eq: "avanzado" })

      assert_select "tbody tr", count: Cryptic.where(difficulty: "avanzado").count
      assert_select "td", text: "ac-filter"
    end

    test "filters by cryptic type" do
      create_cryptic!(source_id: "ac-type", cryptic_type: "homofono")
      sign_in_as(@admin)

      get admin_cryptics_path(q: { cryptic_type_eq: "homofono" })

      assert_select "tbody tr", count: Cryptic.where(cryptic_type: "homofono").count
      assert_select "td", text: "ac-type"
    end

    test "filters by status" do
      inactive = create_cryptic!(source_id: "ac-inactive")
      inactive.update!(active: false)
      sign_in_as(@admin)

      get admin_cryptics_path(q: { active_eq: "false" })

      assert_select "tbody tr", count: Cryptic.where(active: false).count
      assert_select "td", text: "ac-inactive"

      get admin_cryptics_path(q: { active_eq: "true" })

      assert_select "tbody tr", count: Cryptic.where(active: true).count
      assert_select "td", text: "ac-inactive", count: 0
    end

    test "filters by author" do
      create_cryptic!(source_id: "ac-author").update!(author: "Autora Listado")
      sign_in_as(@admin)

      get admin_cryptics_path(q: { author_eq: "Autora Listado" })

      assert_select "tbody tr", count: 1
      assert_select "td", text: "ac-author"
    end

    test "combines several filters" do
      create_cryptic!(source_id: "ac-combo", difficulty: "avanzado", cryptic_type: "homofono")
      create_cryptic!(source_id: "ac-combo-other", difficulty: "facil", cryptic_type: "homofono")
      sign_in_as(@admin)

      get admin_cryptics_path(q: { difficulty_eq: "avanzado", cryptic_type_eq: "homofono" })

      assert_select "td", text: "ac-combo"
      assert_select "td", text: "ac-combo-other", count: 0
    end

    test "an unknown filter value does not break the listing" do
      sign_in_as(@admin)

      get admin_cryptics_path(q: { difficulty_eq: "zzz", cryptic_type_eq: "zzz", active_eq: "zzz" })

      assert_response :success
      assert_select "tbody tr", count: Cryptic.where(difficulty: "zzz").count
    end

    test "an attribute outside the allowlist is ignored" do
      sign_in_as(@admin)

      get admin_cryptics_path(q: { answer_cont: "zzz", source_id_eq: "zzz" })

      assert_response :success
      assert_select "tbody tr", count: Cryptic.count
    end

    test "malformed filter params do not break the listing" do
      sign_in_as(@admin)

      get admin_cryptics_path(q: [ "x" ])
      assert_response :success
      assert_select "tbody tr", count: Cryptic.count

      get admin_cryptics_path(q: "x")
      assert_response :success
      assert_select "tbody tr", count: Cryptic.count

      get admin_cryptics_path(q: { difficulty_eq: [ "facil" ] })
      assert_response :success
    end

    test "shows the stats of a played cryptic" do
      cryptic = create_cryptic!(source_id: "ac-stats")
      player = Player.create!(name: "Estadistica Uno")
      finished_at = Time.current
      player.games.create!(cryptic: cryptic, status: "solved", started_at: finished_at - 90.seconds, finished_at: finished_at)
      sign_in_as(@admin)

      get admin_cryptics_path

      row = css_select("tbody tr").find { |element| element.text.include?("ac-stats") }
      assert_includes row.text, "100%"
      assert_includes row.text, "1:30"
    end

    test "an admin deactivates a cryptic" do
      cryptic = create_cryptic!(source_id: "ac-deactivate")
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { active: false } }

      assert_redirected_to admin_cryptics_path
      assert_not cryptic.reload.active?
      assert_equal I18n.t("admin.cryptics.update.updated", source_id: "ac-deactivate"), flash[:notice]
    end

    test "an admin activates a cryptic" do
      cryptic = create_cryptic!(source_id: "ac-activate")
      cryptic.update!(active: false)
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { active: true } }

      assert cryptic.reload.active?
    end

    test "an admin marks and unmarks a cryptic as eligible for the daily cryptic" do
      cryptic = create_cryptic!(source_id: "ac-daily")
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { daily_eligible: true } }
      assert cryptic.reload.daily_eligible?

      patch admin_cryptic_path(cryptic), params: { cryptic: { daily_eligible: false } }
      assert_not cryptic.reload.daily_eligible?
    end

    test "only the toggles can be changed" do
      cryptic = create_cryptic!(source_id: "ac-permit")
      original_answer = cryptic.answer
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic), params: { cryptic: { answer: "OTRA", active: false } }

      assert_equal original_answer, cryptic.reload.answer
      assert_not cryptic.active?
    end

    test "an update without the cryptic params is a bad request" do
      cryptic = create_cryptic!(source_id: "ac-missing")
      sign_in_as(@admin)

      patch admin_cryptic_path(cryptic)

      assert_response :bad_request
    end

    test "action buttons leave the turbo frame so the whole page reloads" do
      create_cryptic!(source_id: "ac-top-frame")
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_select "turbo-frame#cryptics form[data-turbo-frame='_top']", minimum: 1
    end

    test "shows 20 rows by default with the showing text" do
      25.times { |n| create_cryptic!(source_id: "ac-page-#{n}") }
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_select "tbody tr", count: 20
      assert_includes response.body, I18n.t("helpers.page_entries_info.more_pages.display_entries", first: 1, last: 20, total: Cryptic.count)
    end

    test "per_page shows the requested amount of rows" do
      25.times { |n| create_cryptic!(source_id: "ac-perpage-#{n}") }
      sign_in_as(@admin)

      get admin_cryptics_path(per_page: "10")
      assert_select "tbody tr", count: 10

      get admin_cryptics_path(per_page: "50")
      assert_select "tbody tr", count: Cryptic.count

      get admin_cryptics_path(per_page: "all")
      assert_select "tbody tr", count: Cryptic.count
    end

    test "an invalid per_page falls back to 20 without error" do
      25.times { |n| create_cryptic!(source_id: "ac-invalid-perpage-#{n}") }
      sign_in_as(@admin)

      get admin_cryptics_path(per_page: "7")

      assert_response :success
      assert_select "tbody tr", count: 20
    end

    test "invalid or malformed page and per_page params do not raise" do
      sign_in_as(@admin)

      get admin_cryptics_path(page: "abc")
      assert_response :success

      get admin_cryptics_path(page: "999")
      assert_response :success

      get admin_cryptics_path(page: [ "1" ])
      assert_response :success

      get admin_cryptics_path(per_page: { a: "10" })
      assert_response :success
    end

    test "pagination links keep the current filters and per_page" do
      25.times { |n| create_cryptic!(source_id: "ac-links-#{n}", difficulty: "avanzado") }
      sign_in_as(@admin)

      get admin_cryptics_path(q: { difficulty_eq: "avanzado" }, per_page: "10")

      assert_select "a.page-link[href*='q%5Bdifficulty_eq%5D=avanzado'][href*='per_page=10']", minimum: 1
    end

    test "renders numbered page links with the current page marked" do
      25.times { |n| create_cryptic!(source_id: "ac-numbered-#{n}") }
      sign_in_as(@admin)

      get admin_cryptics_path(per_page: "10", page: "2")

      assert_select "li.page-item.active[aria-current=page]", text: "2"
      [ 1, 3, 4 ].each do |page|
        assert_select "a.page-link", text: page.to_s
      end
      assert_select "a.page-link", text: "5", count: 0
    end

    test "per_page lives outside the filters form but submits it through the form attribute" do
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_select "form#cryptics_filters select[name=per_page]", false
      assert_select "select[name='per_page'][form='cryptics_filters']"
    end

    test "per_page is shown above the table, next to the filters" do
      sign_in_as(@admin)

      get admin_cryptics_path

      per_page_position = response.body.index("name=\"per_page\"")
      table_position = response.body.index("<table")

      assert per_page_position
      assert table_position
      assert per_page_position < table_position
    end

    test "with all there is no pagination" do
      25.times { |n| create_cryptic!(source_id: "ac-all-#{n}") }
      sign_in_as(@admin)

      get admin_cryptics_path(per_page: "all")

      assert_select "nav[aria-label]", false
    end

    test "the filters form has no submit button and lives inside the cryptics frame" do
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_select "turbo-frame#cryptics form[data-controller='auto-submit']" do
        assert_select "input[type=submit]", false
      end
    end

    test "changing a filter does not carry the current page" do
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_select "form[data-controller='auto-submit'] input[name=page]", false
    end

    test "without filters the clear link is not shown" do
      sign_in_as(@admin)

      get admin_cryptics_path

      assert_select "a.btn", text: I18n.t("admin.shared.filters.clear"), count: 0
    end

    test "with an active filter the clear link is shown" do
      sign_in_as(@admin)

      get admin_cryptics_path(q: { difficulty_eq: "avanzado" })

      assert_select "a.btn", text: I18n.t("admin.shared.filters.clear"), count: 1
    end

    test "a blank filter does not show the clear link" do
      sign_in_as(@admin)

      get admin_cryptics_path(q: { difficulty_eq: "" })

      assert_select "a.btn", text: I18n.t("admin.shared.filters.clear"), count: 0
    end

    test "the column switches are not submitted with the filters form" do
      sign_in_as(users(:one))

      get admin_cryptics_path

      assert_response :success
      assert_select "[data-columns-target='checkbox']", minimum: 1
      assert_select "[data-columns-target='checkbox'][name]", count: 0
    end
  end
end
