require_relative "test_helper"

class WorkbenchTest < ActionDispatch::IntegrationTest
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
    chat, card = request_draft(simulate_failure: "1")
    follow_redirect!
    assert_select "textarea", text: /replacement invoice/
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

  test "the team lead can queue every confirmed reply after newer drafts exist" do
    replies = ["The first invoice is ready.", "The second invoice is ready."].map do |body|
      _chat, card = request_draft
      act(card, "confirm", { draft: body })
      assert_response :success
      body
    end
    request_draft
    switch("lead", "South")
    get "/"
    assert_select "p", text: /No confirmed replies/
    replies.each { |body| refute_includes response.body, body }
    switch("lead")
    get "/"
    replies.each { |body| assert_select "li", text: /#{body}/ }
    assert_select "button", text: "Queue reply locally", count: 2
    ReplyDraft.where(body: replies).last(2).each { |draft| post "/drafts/#{draft.id}/queue" }
    get "/"
    assert_select "button", text: "Queue reply locally", count: 0
    assert_select "li", text: /Queued in the local outbox/, count: 2
  end

  test "an invalid reply explains the field and keeps the form" do
    _chat, card = request_draft
    post "/rails_tool_views/surfaces/#{card.id}/actions", headers: { "Accept" => "text/vnd.turbo-stream.html" },
      params: { action_name: "confirm", arguments: { draft: "  " }, idempotency_key: SecureRandom.uuid, base_revision: 1 }
    assert_response :unprocessable_entity
    field = css_select("turbo-stream template textarea").sole
    assert_equal "true", field["aria-invalid"]
    assert_select "##{field["aria-describedby"]}", text: "Enter a reply before confirming."
    assert_nil card.reload.state["reviewed"]
  end

  test "a saved card with a changed contract reports it and keeps the page usable" do
    post "/playground", params: { renderer: "partial" }
    _chat, card = request_draft
    RailsToolViews::Surface.where(tenant_ref: card.tenant_ref).update_all(component_digest: "sha256:older-contract")
    get "/"
    assert_response :success
    assert_select "[data-error-code=INCOMPATIBLE_COMPONENT]", count: 2
    assert_select "input[value='Request a draft']"
  end

  test "only known roles and teams can be selected" do
    [%w[admin North], %w[lead West]].each do |persona, team|
      post "/identity", params: { persona: persona, team: team }
      assert_response :unprocessable_entity
    end
    switch("lead")
    post "/reviews"
    assert_response :forbidden
  end
end
