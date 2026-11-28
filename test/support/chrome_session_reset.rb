require "capybara/selenium/driver"

module ChromeSessionReset
  private
    def execute_cdp(cmd, params = {})
      if cmd == "Storage.clearDataForOrigin"
        super("Network.clearBrowserCookies")
      else
        super
      end
    end

    def uniform_storage_clear?
      false
    end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeSessionReset)
