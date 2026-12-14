ENV["RAILS_ENV"] = "test"
require_relative "../config/environment"
require "rails/test_help"

class WorkbenchTest < ActionDispatch::IntegrationTest
  # Delivery runs after commit and refuses a surrounding transaction.
  self.use_transactional_tests = false

  def switch(persona, team = "North")
    post "/identity", params: { persona: persona, team: team }
    assert_response :redirect
  end

  def act(card, action, args, key: SecureRandom.uuid, revision: 1)
    post "/rails_tool_views/surfaces/#{card.id}/actions", as: :json,
      params: { action_name: action, arguments: args, idempotency_key: key,
                base_revision: revision, source_component: card.component_key }
  end

  test "both Rails renderers save a choice and replay the same receipt" do
    %w[partial component].each do |renderer|
      post "/playground", params: { renderer: renderer }
      follow_redirect!
      assert_select "button", text: "Choose urgent"
      card = RailsToolViews::Surface.find(css_select("[data-controller~='rails-tool-views']").first["id"].delete_prefix("rails_tool_views_surface_"))
      key = SecureRandom.uuid
      2.times do
        act(card, "select", { priority: "urgent" }, key: key)
        assert_response :success
      end
      act(card, "select", { priority: "normal" })
      assert_response :conflict
      get "/"
      assert_includes response.body, "Current priority: urgent"
    end
  end

  test "review persists through failed delivery and retry and only the owning team lead queues it" do
    post "/reviews", params: { simulate_failure: "1" }
    follow_redirect!
    assert_select "textarea", text: /replacement invoice/
    chat = Chat.find_by!(actor_ref: "reviewer", tenant_ref: "#{session[:workspace]}:North")
    card = RailsToolViews::Surface.find(JSON.parse(chat.messages.find_by!(role: "tool").content).fetch("surface_id"))
    arguments = { draft: "The replacement invoice is available." }
    act(card, "confirm", { draft: " " })
    assert_response :unprocessable_entity
    assert_equal "Enter a reply before confirming.", response.parsed_body.dig("fields", "draft")
    switch("reviewer", "South")
    get "/", params: { chat_id: chat.id }
    assert_response :not_found
    act(card, "confirm", arguments)
    assert_includes [403, 404], response.status
    switch("reviewer")
    act(card, "confirm", arguments)
    assert_response :success
    draft = chat.reload.reply_draft
    assert_equal arguments[:draft], draft.body
    interaction = card.agent_interactions.sole
    assert_equal "failed", interaction.status
    # A redelivery can arrive concurrently on two host connections.
    before = chat.messages.count
    workers = 2.times.map do
      Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          ReviewDelivery.call(interaction.payload, delivery_key: interaction.delivery_key)
        end
      end
    end
    workers.each(&:value)
    assert_equal before + 2, chat.reload.messages.count
    assert_equal 1, DeliveryReceipt.where(delivery_key: interaction.delivery_key).count
    post "/rails_tool_views/surfaces/#{card.id}/continuations/#{interaction.id}", as: :json
    assert_response :success
    assert_equal "completed", interaction.reload.status
    assert_no_difference -> { chat.messages.count } do
      ReviewDelivery.call(interaction.payload, delivery_key: interaction.delivery_key)
    end
    assert_equal %w[user assistant tool assistant user assistant], chat.messages.order(:id).pluck(:role)
    assert_equal card.id, JSON.parse(chat.messages.order(:id)[-2].content).fetch("surface_id")
    get "/"
    assert_includes response.body, "Review saved."
    post "/drafts/#{draft.id}/queue"
    assert_response :forbidden
    switch("lead", "South")
    post "/drafts/#{draft.id}/queue"
    assert_response :not_found
    switch("lead")
    2.times do
      post "/drafts/#{draft.id}/queue"
      assert_response :redirect
    end
    assert_equal arguments[:draft], OutboxEntry.where(reply_draft_id: draft.id).sole.body
  end
end
