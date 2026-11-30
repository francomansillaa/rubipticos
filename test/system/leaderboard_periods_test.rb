require "application_system_test_case"

class LeaderboardPeriodsTest < ApplicationSystemTestCase
  setup do
    sign_in_as_player("Jugadora Períodos")
  end

  test "choosing a period advances the url and going back restores the previous one" do
    visit leaderboards_path

    assert_active_period "weekly"

    awaiting_turbo_visit { click_on I18n.t("leaderboards.index.tabs.all_time") }

    assert_current_path leaderboards_path(tab: "all_time")
    assert_active_period "all_time"

    page.go_back

    assert_current_path leaderboards_path
    assert_active_period "weekly"
  end

  private
    def assert_active_period(period)
      assert_selector "nav.leaderboard-segment a.leaderboard-segment-option.active[aria-current='page']",
                      text: I18n.t("leaderboards.index.tabs.#{period}")
    end
end
