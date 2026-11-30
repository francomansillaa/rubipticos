require "application_system_test_case"

class AssistantPanelTest < ApplicationSystemTestCase
  NAVBAR_TOGGLE = ".navbar-nav button[data-chatbot-target='button']"
  FLOATING_TOGGLE = "#chatbot-widget button.chatbot-toggle"

  setup do
    sign_in_as_player("Jugadora Panel")
  end

  test "the how to play item opens the assistant panel and closes it on a second click" do
    assert_assistant_panel expanded: false

    toggle_assistant_from_navbar
    assert_assistant_panel expanded: true

    toggle_assistant_from_navbar
    assert_assistant_panel expanded: false
  end

  test "both assistant buttons share the expanded state" do
    find(FLOATING_TOGGLE).click
    assert_assistant_panel expanded: true

    toggle_assistant_from_navbar
    assert_assistant_panel expanded: false
  end

  test "navigating to another public page keeps the assistant panel open" do
    toggle_assistant_from_navbar
    assert_assistant_panel expanded: true

    visit_from_navbar I18n.t("navigation.leaderboard")
    assert_current_path leaderboards_path
    assert_assistant_panel expanded: true

    visit_from_navbar I18n.t("navigation.streak")
    assert_current_path streak_path
    assert_assistant_panel expanded: true
  end

  test "the escape key closes the assistant panel" do
    toggle_assistant_from_navbar
    assert_assistant_panel expanded: true

    send_keys :escape

    assert_assistant_panel expanded: false
  end

  private
    def toggle_assistant_from_navbar
      visit_from_navbar I18n.t("navigation.how_to_play")
    end

    def visit_from_navbar(label)
      within(".navbar-nav") { click_on label }
    end

    def assert_assistant_panel(expanded:)
      assert_selector "#chatbot-panel", visible: expanded ? :visible : :hidden
      assert_selector "#{NAVBAR_TOGGLE}[aria-expanded='#{expanded}']"
      assert_selector "#{FLOATING_TOGGLE}[aria-expanded='#{expanded}']"
    end
end
