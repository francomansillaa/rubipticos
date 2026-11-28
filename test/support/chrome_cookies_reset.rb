require "capybara/selenium/driver"

module ChromeCookiesReset
  private
    def execute_cdp(cmd, params = {})
      if cmd == "Storage.clearDataForOrigin"
        super("Network.clearBrowserCookies")
      else
        super
      end
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeCookiesReset)
