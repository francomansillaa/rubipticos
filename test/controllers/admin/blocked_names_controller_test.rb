require "test_helper"

module Admin
  class BlockedNamesControllerTest < ActionDispatch::IntegrationTest
    setup do
      @admin = User.create!(email_address: "admin_bn_be5@example.com", password: "password123", role: :admin)
      @editor = User.create!(email_address: "editor_bn_be5@example.com", password: "password123", role: :score_editor)
      @player = players(:bruno)
    end

    test "unauthenticated visitor is redirected to login" do
      post admin_blocked_names_path, params: { blocked_name: { name: "Ofensivo" } }
      assert_redirected_to new_session_path

      blocked = BlockedName.create!(name: "Ofensivo")
      delete admin_blocked_name_path(blocked)
      assert_redirected_to new_session_path
    end

    test "score_editor cannot manage blocked names" do
      sign_in_as(@editor)

      assert_no_difference "BlockedName.count" do
        post admin_blocked_names_path, params: { blocked_name: { name: "Ofensivo" } }
      end
      assert_redirected_to admin_scoring_path

      blocked = BlockedName.create!(name: "Ofensivo")
      assert_no_difference "BlockedName.count" do
        delete admin_blocked_name_path(blocked)
      end
      assert_redirected_to admin_scoring_path
    end

    test "admin can block a name and hide matching players" do
      sign_in_as(@admin)

      assert_difference "BlockedName.count", 1 do
        post admin_blocked_names_path, params: { blocked_name: { name: @player.name } }
      end

      assert_redirected_to admin_players_path
      assert_equal I18n.t("admin.blocked_names.create.notice", name: @player.name), flash[:notice]
      assert @player.reload.blocked?
      assert BlockedName.taken?(@player.name)
    end

    test "admin gets an alert when blocking an already blocked name" do
      existing = BlockedName.create!(name: @player.name)
      sign_in_as(@admin)

      assert_no_difference "BlockedName.count" do
        post admin_blocked_names_path, params: { blocked_name: { name: @player.name.downcase } }
      end

      assert_redirected_to admin_players_path
      assert_equal I18n.t("admin.blocked_names.create.already_blocked", name: existing.name), flash[:alert]
      assert @player.reload.blocked?
    end

    test "admin gets unprocessable entity when blocking a blank name and preserves player points and order" do
      games(:ana_facil).update!(points: 100, finished_at: Time.current)
      games(:bruno_medio).update!(points: 450, finished_at: Time.current)
      sign_in_as(@admin)

      assert_no_difference "BlockedName.count" do
        post admin_blocked_names_path, params: { blocked_name: { name: "   " } }
      end

      assert_response :unprocessable_entity
      assert_includes response.body, "450"
      assert_includes response.body, "100"
      assert_operator response.body.index(players(:bruno).name), :<, response.body.index(players(:ana).name)
    end

    test "responds with bad request when params are malformed" do
      sign_in_as(@admin)

      post admin_blocked_names_path, params: { blocked_name: [ "x" ] }
      assert_response :bad_request
    end

    test "admin can unblock a name" do
      blocked = BlockedName.create!(name: "Insulto")
      sign_in_as(@admin)

      assert_difference "BlockedName.count", -1 do
        delete admin_blocked_name_path(blocked)
      end

      assert_redirected_to admin_players_path
      assert_not BlockedName.taken?("Insulto")
    end

    test "blocking a name keeps the current filters and per_page and falls back to the players list" do
      sign_in_as(@admin)
      referer = admin_players_path(filters: { status: "visible" }, per_page: "10")

      post admin_blocked_names_path, params: { blocked_name: { name: @player.name } }, headers: { "HTTP_REFERER" => referer }
      assert_redirected_to referer

      post admin_blocked_names_path, params: { blocked_name: { name: players(:ana).name } }
      assert_redirected_to admin_players_path
    end

    test "unblocking a name keeps the current filters and per_page and falls back to the players list" do
      sign_in_as(@admin)
      referer = admin_players_path(filters: { status: "blocked" }, per_page: "10")

      delete admin_blocked_name_path(blocked_names(:offensive_one)), headers: { "HTTP_REFERER" => referer }
      assert_redirected_to referer

      delete admin_blocked_name_path(blocked_names(:offensive_two))
      assert_redirected_to admin_players_path
    end

    private
      def sign_in_as(user)
        post session_path, params: { email_address: user.email_address, password: "password123" }
        assert_redirected_to(user.score_editor? ? admin_scoring_path : admin_root_path)
      end
  end
end
