require "test_helper"

module Admin
  class StatisticsControllerTest < ActionDispatch::IntegrationTest
    include CrypticBuilderTestHelper

    setup do
      @admin = users(:one)
      @score_editor = users(:two)
    end

    test "an unauthenticated visitor is redirected to the login page" do
      get admin_statistics_path

      assert_redirected_to new_session_path
    end

    test "an admin sees the statistics page" do
      sign_in_as(@admin)

      get admin_statistics_path

      assert_response :success
    end

    test "a score editor is redirected with the permission alert" do
      sign_in_as(@score_editor)

      get admin_statistics_path

      assert_redirected_to admin_scoring_path
      assert_equal I18n.t("admin.authorization.forbidden"), flash[:alert]
    end

    test "shows the page title and the three section headings translated" do
      sign_in_as(@admin)

      get admin_statistics_path

      assert_select "h1", text: I18n.t("admin.statistics.show.title")
      assert_select "h2", text: I18n.t("admin.statistics.show.most_played.title")
      assert_select "h2", text: I18n.t("admin.statistics.show.completion.title")
      assert_select "h2", text: I18n.t("admin.statistics.show.average_time.title")
    end

    test "falls back to the 30 days option when days is invalid" do
      sign_in_as(@admin)

      get admin_statistics_path(days: "abc")

      assert_response :success
      assert_select "a.active", text: I18n.t("admin.statistics.show.most_played.days_option", count: 30)
    end

    test "marks the 7 days option as active when requested" do
      sign_in_as(@admin)

      get admin_statistics_path(days: 7)

      assert_response :success
      assert_select "a.active", text: I18n.t("admin.statistics.show.most_played.days_option", count: 7)
    end

    test "falls back to the 30 days option when days is an array" do
      sign_in_as(@admin)

      get admin_statistics_path(days: [ "7" ])

      assert_response :success
      assert_select "a.active", text: I18n.t("admin.statistics.show.most_played.days_option", count: 30)
    end

    test "falls back to the 30 days option when days is a hash" do
      sign_in_as(@admin)

      get admin_statistics_path(days: { "a" => "7" })

      assert_response :success
      assert_select "a.active", text: I18n.t("admin.statistics.show.most_played.days_option", count: 30)
    end

    test "marks the all time option as active when requested" do
      sign_in_as(@admin)

      get admin_statistics_path(days: MostPlayedCrypticTypeQuery::ALL_TIME)

      assert_response :success
      assert_select "a.active", text: I18n.t("admin.statistics.show.most_played.all_option")
    end

    test "shows chart containers and the table values once there is data" do
      sign_in_as(@admin)
      player = create_player
      cryptic = create_cryptic!(source_id: "stats-ctrl-1", cryptic_type: "supresion")
      player.games.create!(cryptic: cryptic, status: "solved", started_at: 1.hour.ago, finished_at: Time.current)

      get admin_statistics_path

      assert_select "div[id^=?]", "chart-"
      assert_select "td", text: I18n.t("cryptics.types.supresion")
      assert_select "section:nth-of-type(1)" do
        assert_select "p", text: I18n.t("admin.statistics.show.empty"), count: 0
      end
    end

    test "renders the table that accompanies each chart with its headers and exact values" do
      sign_in_as(@admin)
      Game.delete_all
      player = create_player
      cryptic = create_cryptic!(source_id: "stats-ctrl-tables", cryptic_type: "supresion")
      finished_at = Time.current
      player.games.create!(cryptic: cryptic, status: "solved", started_at: finished_at - 90.seconds, finished_at: finished_at)

      get admin_statistics_path

      assert_select "section:nth-of-type(1) table" do
        assert_select "thead th", text: I18n.t("admin.statistics.show.most_played.columns.type")
        assert_select "thead th", text: I18n.t("admin.statistics.show.most_played.columns.games_count")
        assert_select "tbody tr", count: 1
        assert_select "tbody td", text: I18n.t("cryptics.types.supresion")
        assert_select "tbody td", text: "1"
      end

      assert_select "section:nth-of-type(2) table" do
        assert_select "thead th", text: I18n.t("admin.statistics.show.completion.columns.player")
        assert_select "thead th", text: I18n.t("admin.statistics.show.completion.columns.percentage")
        assert_select "tbody tr", count: 1
        assert_select "tbody td", text: player.name
        assert_select "tbody td",
                      text: I18n.t("admin.statistics.show.completion.value", percentage: 100, solved: 1, finished: 1)
      end

      assert_select "section:nth-of-type(3) table" do
        assert_select "thead th", text: I18n.t("admin.statistics.show.average_time.columns.type")
        assert_select "thead th", text: I18n.t("admin.statistics.show.average_time.columns.avg_seconds")
        assert_select "tbody tr", count: 1
        assert_select "tbody td", text: I18n.t("cryptics.types.supresion")
        assert_select "tbody td", text: "1:30"
      end
    end

    test "shows the empty state without any chart when there is no data" do
      sign_in_as(@admin)
      Game.delete_all

      get admin_statistics_path

      assert_response :success
      assert_select "div[id^=?]", "chart-", count: 0
      assert_select "p", text: I18n.t("admin.statistics.show.empty"), count: 3
    end

    private
      def create_player
        Player.create!(name: "Jugador #{SecureRandom.hex(4)}")
      end
  end
end
