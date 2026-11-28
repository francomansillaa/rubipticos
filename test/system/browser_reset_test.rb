require "application_system_test_case"

class BrowserResetTest < ApplicationSystemTestCase
  test "resetting the session clears cookies, local storage and session storage" do
    visit new_session_path

    execute_script("localStorage.setItem('reset_probe', 'local')")
    execute_script("sessionStorage.setItem('reset_probe', 'session')")
    execute_script("document.cookie = 'reset_probe=cookie; path=/'")

    assert_equal "local", evaluate_script("localStorage.getItem('reset_probe')")
    assert_equal "session", evaluate_script("sessionStorage.getItem('reset_probe')")
    assert_includes evaluate_script("document.cookie"), "reset_probe"

    Capybara.reset_sessions!

    visit new_session_path

    assert_equal 0, evaluate_script("localStorage.length")
    assert_equal 0, evaluate_script("sessionStorage.length")
    assert_empty evaluate_script("document.cookie")
  end
end
