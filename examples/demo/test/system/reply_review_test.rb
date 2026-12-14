require_relative "../application_system_test_case"

class ReplyReviewTest < ApplicationSystemTestCase
  test "both renderers save a choice with the keyboard and keep it after a reload" do
    visit "/"
    { "Present partial" => "normal", "Present ViewComponent" => "urgent" }.each do |presentation, priority|
      click_button presentation
      assert_text "Current priority: unselected"
      find_button("Choose #{priority}").send_keys(:enter)
      assert_text "Current priority: #{priority}"
      assert_focused :status
      page.refresh
      assert_text "Current priority: #{priority}"
    end
  end

  test "a failed follow-up is retried on a phone and the chat updates in place" do
    phone_viewport
    visit "/"
    check "Fail the first follow-up"
    click_button "Request a draft"
    fill_in "Reply to the customer", with: "Your replacement invoice is ready."
    find_button("Confirm review").send_keys(:enter)
    assert_text "Your changes were saved, but the AI follow-up could not complete."
    assert_no_text "Review saved."
    click_button "Retry AI follow-up"
    assert_text "AI follow-up completed"
    within("turbo-frame#transcript") do
      assert_text "I confirmed the reply in the review card."
      assert_text "Review saved.", count: 1
    end
    assert_focused :status
    assert_no_horizontal_overflow
    page.refresh
    assert_text "Review saved.", count: 1
    assert_text "Your replacement invoice is ready."
  end

  test "an empty reply keeps the form, names the field and can be corrected" do
    visit "/"
    click_button "Request a draft"
    fill_in "Reply to the customer", with: "   "
    click_button "Confirm review"
    assert_text "Enter a reply before confirming."
    assert_selector "textarea[aria-invalid=true][aria-describedby]"
    assert_focused :error
    fill_in "Reply to the customer", with: "A corrected reply."
    click_button "Confirm review"
    assert_selector "h3", text: "Confirmed reply"
    assert_text "A corrected reply."
    assert_text "Review saved."
  end

  test "the lead queues an earlier reply after the reviewer starts another" do
    visit "/"
    click_button "Request a draft"
    fill_in "Reply to the customer", with: "The earlier reply."
    click_button "Confirm review"
    assert_text "AI follow-up completed"
    click_button "Request a draft"
    assert_button "Confirm review"
    select "lead", from: "Demo role"
    click_button "Switch identity"
    assert_text "The earlier reply."
    click_button "Queue reply locally"
    assert_text "Queued in the local outbox."
    assert_no_button "Queue reply locally"
    select "South", from: "Team"
    click_button "Switch identity"
    assert_text "No confirmed replies in the South team yet."
    assert_no_text "The earlier reply."
  end
end
