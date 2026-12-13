require "application_system_test_case"

module Admin
  class PlayersTest < ApplicationSystemTestCase
    setup do
      @admin = User.create!(email_address: "admin_sys@example.com", password: "password123", role: :admin)
      @alpha = Player.create!(name: "Alpha Filter")
      @beta = Player.create!(name: "Beta Filter")
    end

    test "typing a name filters the table while keeping focus on the field" do
      sign_in_as_admin(@admin)

      visit admin_players_path

      field = find("#q_name_matching")
      "Alpha Filter".each_char { |char| field.send_keys(char) }

      assert_text @alpha.name
      assert_no_text @beta.name

      assert_equal "q_name_matching", evaluate_script("document.activeElement.id")
      assert_equal "Alpha Filter", find("#q_name_matching").value
    end

    test "typing a name debounces the filter request" do
      sign_in_as_admin(@admin)

      visit admin_players_path

      request_count = 0
      subscriber = ActiveSupport::Notifications.subscribe("process_action.action_controller") do |_name, _start, _finish, _id, payload|
        if payload[:controller] == "Admin::PlayersController" && payload[:action] == "index"
          request_count += 1
        end
      end

      field = find("#q_name_matching")
      field.send_keys("Alpha Filter")

      assert_text @alpha.name
      assert_no_text @beta.name

      assert_equal 1, request_count
      assert_equal "q_name_matching", evaluate_script("document.activeElement.id")
      assert_equal "Alpha Filter", find("#q_name_matching").value
    ensure
      ActiveSupport::Notifications.unsubscribe(subscriber) if subscriber
    end
  end
end
