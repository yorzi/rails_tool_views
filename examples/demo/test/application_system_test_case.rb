require_relative "test_helper"
require "capybara/rails"
require "selenium-webdriver"

# Since Chrome 153, chromedriver reports an element that a page load replaced as
# an unknown inspector error. Report the stale reference it is, so Capybara finds
# the element again instead of failing.
module StaleNodeError
  def error
    failure = super
    return failure unless failure.is_a?(Selenium::WebDriver::Error::UnknownError) &&
      failure.message.include?("Node with given id does not belong to the document")
    Selenium::WebDriver::Error::StaleElementReferenceError.new(failure.message)
  end
end
Selenium::WebDriver::Remote::Response.prepend(StaleNodeError)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1100, 800]
  Capybara.server_host = "127.0.0.1"
  Capybara.default_max_wait_time = 5

  # Exercise real form tokens, as a browser meets them outside tests.
  setup { ActionController::Base.allow_forgery_protection = true }
  teardown { ActionController::Base.allow_forgery_protection = false }

  # End the disposable Chrome session before Rails asks Capybara to reset it.
  def after_teardown
    page.driver.quit
    super
  end

  def phone_viewport
    page.driver.browser.manage.window.resize_to(360, 800)
  end

  def assert_no_horizontal_overflow
    assert page.evaluate_script("document.documentElement.scrollWidth <= innerWidth"), "The page overflows horizontally"
  end

  def assert_focused(target)
    assert_selector "[data-rails-tool-views-target=#{target}]:focus"
  end
end
