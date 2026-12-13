require "application_system_test_case"

module Admin
  class UsersTest < ApplicationSystemTestCase
    setup do
      @admin = User.create!(email_address: "admin_sys@example.com", password: "password123", role: :admin)
      @alpha = User.create!(email_address: "alpha_filter@example.com", password: "password123", role: :score_editor)
      @beta = User.create!(email_address: "beta_filter@example.com", password: "password123", role: :score_editor)
    end

    test "typing an email filters the table while keeping focus on the field" do
      sign_in_as_admin(@admin)

      visit admin_users_path

      field = find("#q_email_address_cont")
      "alpha_filter".each_char { |char| field.send_keys(char) }

      assert_text @alpha.email_address
      assert_no_text @beta.email_address
      assert_no_text @admin.email_address

      assert_equal "q_email_address_cont", evaluate_script("document.activeElement.id")
      assert_equal "alpha_filter", find("#q_email_address_cont").value
    end

    test "typing an email debounces the filter request" do
      sign_in_as_admin(@admin)

      visit admin_users_path

      request_count = 0
      subscriber = ActiveSupport::Notifications.subscribe("process_action.action_controller") do |_name, _start, _finish, _id, payload|
        if payload[:controller] == "Admin::UsersController" && payload[:action] == "index"
          request_count += 1
        end
      end

      field = find("#q_email_address_cont")
      field.send_keys("alpha_filter")

      assert_text @alpha.email_address
      assert_no_text @beta.email_address
      assert_no_text @admin.email_address

      assert_equal 1, request_count
      assert_equal "q_email_address_cont", evaluate_script("document.activeElement.id")
      assert_equal "alpha_filter", find("#q_email_address_cont").value
    ensure
      ActiveSupport::Notifications.unsubscribe(subscriber) if subscriber
    end
  end
end
