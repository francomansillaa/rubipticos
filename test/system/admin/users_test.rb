require "application_system_test_case"

module Admin
  class UsersTest < ApplicationSystemTestCase
    setup do
      @admin = User.create!(email_address: "admin_sys@example.com", password: "password123", role: :admin)
      @alpha = User.create!(email_address: "alpha_filter@example.com", password: "password123", role: :score_editor)
      @beta = User.create!(email_address: "beta_filter@example.com", password: "password123", role: :score_editor)
    end

    test "typing an email filters the table while keeping focus on the field" do
      visit new_session_path
      fill_in I18n.t("sessions.new.email_label"), with: @admin.email_address
      fill_in I18n.t("sessions.new.password_label"), with: "password123"
      click_on I18n.t("sessions.new.submit")
      assert_no_current_path new_session_path

      visit admin_users_path

      field = find("#filters_email")
      "alpha_filter".each_char { |char| field.send_keys(char) }

      assert_text @alpha.email_address
      assert_no_text @beta.email_address
      assert_no_text @admin.email_address

      assert_equal "filters_email", evaluate_script("document.activeElement.id")
      assert_equal "alpha_filter", find("#filters_email").value
    end

    test "typing an email debounces the filter request" do
      visit new_session_path
      fill_in I18n.t("sessions.new.email_label"), with: @admin.email_address
      fill_in I18n.t("sessions.new.password_label"), with: "password123"
      click_on I18n.t("sessions.new.submit")
      assert_no_current_path new_session_path

      visit admin_users_path

      request_count = 0
      subscriber = ActiveSupport::Notifications.subscribe("process_action.action_controller") do |_name, _start, _finish, _id, payload|
        if payload[:controller] == "Admin::UsersController" && payload[:action] == "index"
          request_count += 1
        end
      end

      field = find("#filters_email")
      field.send_keys("alpha_filter")

      assert_text @alpha.email_address
      assert_no_text @beta.email_address
      assert_no_text @admin.email_address

      assert_equal 1, request_count
      assert_equal "filters_email", evaluate_script("document.activeElement.id")
      assert_equal "alpha_filter", find("#filters_email").value
    ensure
      ActiveSupport::Notifications.unsubscribe(subscriber) if subscriber
    end
  end
end
