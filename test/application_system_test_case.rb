require "test_helper"
require_relative "support/chrome_session_reset"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  TURBO_VISIT_FLAG = "data-turbo-visit-complete"

  def awaiting_turbo_visit
    execute_script(<<~JS)
      document.documentElement.removeAttribute("#{TURBO_VISIT_FLAG}")
      document.addEventListener("turbo:load", () => {
        document.documentElement.setAttribute("#{TURBO_VISIT_FLAG}", "")
      }, { once: true })
    JS

    yield

    assert_selector "html[#{TURBO_VISIT_FLAG}]", visible: :all
  end

  def sign_in_as_player(name)
    visit new_player_path
    fill_in Player.human_attribute_name(:name), with: name
    click_on I18n.t("players.new.submit")
    assert_no_current_path new_player_path
  end

  def sign_in_as_admin(user, password: "password123")
    visit new_session_path
    fill_in I18n.t("sessions.new.email_label"), with: user.email_address
    fill_in I18n.t("sessions.new.password_label"), with: password
    click_on I18n.t("sessions.new.submit")
    assert_no_current_path new_session_path
  end
end
