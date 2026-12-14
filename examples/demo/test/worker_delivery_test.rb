require_relative "test_helper"

# The web process has no adapter; FollowUpWorker is the delivering side.
class WorkerDeliveryTest < ActionDispatch::IntegrationTest
  setup do
    # A scan reads every workspace, so start without follow-ups from other tests.
    RailsToolViews::AgentInteraction.delete_all
    @config = RailsToolViews.configuration
    @adapter = @config.agent_adapter
    @config.agent_adapter = nil
    @config.record_pending_without_adapter = true
    @config.auto_deliver = false
  end

  teardown do
    @config.agent_adapter = @adapter
    @config.record_pending_without_adapter = false
    @config.auto_deliver = true
  end

  def confirm(card)
    act(card, "confirm", { draft: "The replacement invoice is ready." })
    assert_response :accepted
    assert_equal "pending", response.parsed_body["agent_status"]
    RailsToolViews::AgentInteraction.find(response.parsed_body.fetch("interaction_id"))
  end

  def scan(**options)
    outcomes = []
    FollowUpWorker.run(**options) { |interaction, outcome| outcomes << [interaction.id, outcome] }
    outcomes
  end

  test "a confirmed reply waits for the worker and is delivered once" do
    chat, card = request_draft
    interaction = confirm(card)
    get "/"
    assert_select "p", text: "AI follow-up pending."
    assert_select "dd", text: "pending"
    assert_equal 4, chat.messages.count

    assert_equal [[interaction.id, "completed"]], scan
    assert_equal [], scan(retry_failed: true)
    assert_equal %w[user assistant tool assistant user assistant], chat.messages.order(:id).pluck(:role)
    assert_equal 1, DeliveryReceipt.where(delivery_key: interaction.delivery_key).count
    get "/"
    assert_select "p", text: "AI follow-up completed."
    assert_select "li", text: /Review saved/, count: 1
  end

  test "a failed attempt waits for an explicit worker retry" do
    chat, card = request_draft(simulate_failure: "1")
    interaction = confirm(card)
    assert_equal [[interaction.id, "failed"]], scan
    assert_equal [], scan
    get "/"
    assert_select "button", text: "Retry AI follow-up", count: 0
    assert_equal 4, chat.messages.count
    assert_equal [[interaction.id, "completed"]], scan(retry_failed: true)
    assert_equal 6, chat.messages.count
  end

  test "one rejected follow-up does not stop the scan" do
    _chat, changed = request_draft
    blocked = confirm(changed)
    changed.reload.update_columns(component_digest: "sha256:older-contract")
    _chat, card = request_draft
    ready = confirm(card)
    assert_equal [[blocked.id, "INCOMPATIBLE_COMPONENT"], [ready.id, "completed"]], scan
    assert_equal "pending", blocked.reload.status
  end
end
