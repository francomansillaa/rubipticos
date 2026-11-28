require "test_helper"

class PublicLayoutTest < ActionDispatch::IntegrationTest
  NAVIGATION_LABELS = [ "Jugar", "Mi racha", "Tabla de posiciones", "Cómo se juega" ].freeze

  setup do
    post player_path, params: { player: { name: "Jugadora Layout" } }
  end

  test "the navigation bar shows the four public items in order" do
    get root_url

    assert_response :success
    labels = css_select("#navbarNav .navbar-nav .nav-item").map { |item| item.text.strip }
    assert_equal NAVIGATION_LABELS, labels
  end

  test "the navigation bar marks the current page" do
    get leaderboards_url

    assert_response :success
    assert_select ".navbar-nav .nav-link.active[aria-current='page']", text: "Tabla de posiciones", count: 1
  end

  test "the how to play item opens the assistant panel instead of navigating" do
    get root_url

    assert_response :success
    assert_select ".navbar-nav button[data-action='chatbot#toggle'][aria-controls='chatbot-panel']", text: "Cómo se juega"
    assert_select ".navbar-nav a[href=?]", how_to_play_path, count: 0
  end

  test "the public pages have no link to the admin panel" do
    [ root_url, streak_url, leaderboards_url, how_to_play_url ].each do |url|
      get url

      assert_response :success
      assert_select "a[href^='/admin']", count: 0
    end
  end

  test "the assistant button is shown on every public page" do
    [ root_url, streak_url, leaderboards_url, how_to_play_url ].each do |url|
      get url

      assert_response :success
      assert_select "#chatbot-widget button.chatbot-toggle[aria-label=?]", "Abrir el asistente de reglas"
      assert_select "#chatbot-widget button.chatbot-toggle", text: /Asistente/
      assert_select "[data-controller='chatbot'] #chatbot-panel"
    end
  end

  test "the assistant button is not shown in the admin panel" do
    sign_in_as(users(:one))

    get admin_root_url

    assert_response :success
    assert_select "#chatbot-widget", count: 0
  end

  test "the admin footer does not link to the how to play page" do
    sign_in_as(users(:one))

    get admin_root_url

    assert_response :success
    assert_select "footer a[href=?]", how_to_play_path, count: 0
    assert_select "footer .layout-container", count: 0
  end

  test "the footer links to the how to play page" do
    get root_url

    assert_response :success
    assert_select ".layout-footer a[href=?]", how_to_play_path
  end
end
