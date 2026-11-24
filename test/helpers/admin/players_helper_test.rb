require "test_helper"

module Admin
  class PlayersHelperTest < ActionView::TestCase
    test "player_status_options lists the statuses with their i18n labels" do
      assert_equal(
        Player::STATUSES.map { |value| [ I18n.t("admin.players.index.filters.statuses.#{value}"), value ] },
        player_status_options
      )
    end

    test "player_status_badge shows visible in green for a player that is not blocked" do
      player = players(:ana)

      html = player_status_badge(player)

      assert_includes html, '<span class="badge bg-success">Visible</span>'
    end

    test "player_status_badge shows hidden in gray for a blocked player whose name is not blocked" do
      player = players(:ana)
      player.update!(blocked: true)

      html = player_status_badge(player)

      assert_includes html, '<span class="badge bg-secondary">Oculto</span>'
    end

    test "player_status_badge shows blocked in red for a player whose name is blocked" do
      player = players(:ana)
      BlockedName.block!(player.name)

      html = player_status_badge(player.reload)

      assert_includes html, '<span class="badge bg-danger">Bloqueado</span>'
    end
  end
end
