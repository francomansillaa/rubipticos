require "test_helper"

class StreaksControllerTest < ActionDispatch::IntegrationTest
  test "redirects to player registration when no player is identified" do
    get streak_url
    assert_redirected_to new_player_url
  end

  test "renders empty streak message when player has no streak" do
    post player_path, params: { player: { name: "JugadorNuevo" } }

    get streak_url
    assert_response :success
    assert_select "p", text: I18n.t("streaks.show.days", count: 0)
    assert_select "h2", text: I18n.t("streaks.show.empty.heading")
  end

  test "renders active streak and best streak for player" do
    post player_path, params: { player: { name: "JugadorRacha" } }
    player = Player.find_by!(name: "JugadorRacha")
    player.update!(current_streak: 4, best_streak: 7, last_played_on: Date.current)

    get streak_url
    assert_response :success
    assert_select "p", text: I18n.t("streaks.show.days", count: 4)
    assert_select "p", text: I18n.t("streaks.show.days", count: 7)
  end

  test "renders broken streak message when streak expired" do
    post player_path, params: { player: { name: "JugadorInactivo" } }
    player = Player.find_by!(name: "JugadorInactivo")
    player.update!(current_streak: 3, best_streak: 5, last_played_on: Date.current - 3.days)

    get streak_url
    assert_response :success
    assert_select "p", text: I18n.t("streaks.show.days", count: 0)
    assert_select "h2", text: I18n.t("streaks.show.broken_with_record.heading")
  end
end
