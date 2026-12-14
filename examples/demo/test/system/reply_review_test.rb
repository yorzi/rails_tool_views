ENV["RAILS_ENV"] = "test"
require_relative "../../config/environment"
require "rails/test_help"
require "capybara/rails"
require "selenium-webdriver"

class ReplyReviewTest < ActionDispatch::SystemTestCase
  self.use_transactional_tests = false
  driven_by :selenium, using: :headless_chrome, screen_size: [1100, 800]
  Capybara.server_host = "127.0.0.1"

  setup { ActionController::Base.allow_forgery_protection = true }

  # End the disposable Chrome session before Rails asks Capybara to reset it.
  def after_teardown
    page.driver.quit
    super
  end

  test "save through Turbo, retry on mobile, and queue the reviewed reply" do
    visit "/"
    click_button "Present ViewComponent"
    find_button("Choose urgent").send_keys(:enter)
    assert_text "Current priority: urgent"
    assert_selector "[data-rails-tool-views-target=status]:focus"

    page.driver.browser.manage.window.resize_to(360, 800)
    check "Fail the first follow-up"
    click_button "Request a draft"
    fill_in "Reply to the customer", with: "Your replacement invoice is ready."
    find_button("Confirm review").send_keys(:enter)
    click_button "Retry AI follow-up"
    assert_text "AI follow-up completed"
    page.refresh
    assert_text "Review saved."
    assert_text "Your replacement invoice is ready."
    assert page.evaluate_script("document.documentElement.scrollWidth <= innerWidth")
    select "lead", from: "Demo role"
    click_button "Switch identity"
    click_button "Queue reply locally"
    assert_text "Queued in the local outbox."
  end
end
