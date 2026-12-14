# frozen_string_literal: true
require_relative "test_helper"
require "open3"

# The 1.1 topology: the web tier mounts the engine without an adapter and a
# separate process delivers. Requests go through the mounted controller.
class SplitDeliveryTest < ActionDispatch::IntegrationTest
  setup do
    RailsToolViews.reset!
    DemoV1::Seeds.call
    DemoV1::Registration.call
    @staff = DemoStaff.find_by!(code: "north-lead")
    @scope = DemoV1::Access.scope_for(@staff)
    RailsToolViews.configure do |config|
      config.scope_resolver = ->(_controller) { @scope }
      config.record_pending_without_adapter = true
      config.auto_deliver = false
    end
    @ticket = DemoTicket.find_by!(code: "north-ticket")
    @surface = RailsToolViews.present(:ticket_card, props: { ticket_id: @ticket.id.to_s }, scope: @scope)
    @form = { action_name: "draft_reply", arguments: { reply_version: "0" }, base_revision: 1, idempotency_key: "split-draft" }
  end

  def submit(**options)
    post "/rails_tool_views/surfaces/#{@surface.id}/actions", params: @form, **options
  end

  def page
    get "/rails_tool_views/surfaces/#{@surface.id}"
    assert_response :success
    response.body
  end

  test "the web tier saves a pending follow-up that another process completes once" do
    submit(headers: { "Accept" => "text/vnd.turbo-stream.html" })
    assert_response :accepted
    assert_select "turbo-stream[action=replace][target='#{@surface.dom_id}']"
    assert_includes response.body, "AI follow-up pending."
    interaction = RailsToolViews::AgentInteraction.sole
    assert_equal ["pending", 0], [interaction.status, DemoReply.count]

    submit(as: :json)
    assert_response :accepted
    assert_equal ["pending", interaction.id], response.parsed_body.values_at("status", "interaction_id")
    assert_equal 1, RailsToolViews::AgentInteraction.count

    2.times do
      output, error, status = Open3.capture3(RbConfig.ruby, "test/fixtures/v1_worker.rb", "deliver", interaction.id.to_s)
      assert status.success?, error
      assert_equal({ "status" => "completed", "attempts" => 1, "delivery_key" => interaction.delivery_key }, JSON.parse(output))
    end
    assert_equal 1, DemoReply.uncached { DemoReply.count }
    assert_includes page, "AI follow-up completed."
  end

  test "the web tier offers retry only when it can deliver" do
    submit(as: :json)
    interaction = RailsToolViews::AgentInteraction.sole
    assert_equal "failed", RailsToolViews.deliver(interaction.id, scope: @scope, adapter: ->(*) { raise "worker failure" }).status

    assert_includes page, "the AI follow-up could not complete."
    assert_select "form[action$='/continuations/#{interaction.id}']", count: 0

    RailsToolViews.configuration.agent_adapter = DemoV1::Agent.new
    page
    assert_select "form[action$='/continuations/#{interaction.id}'] button", text: "Retry AI follow-up"
    RailsToolViews.configuration.agent_adapter = nil

    assert_equal "completed", RailsToolViews.deliver(interaction.id, scope: @scope, adapter: DemoV1::Agent.new, retry_failed: true).status
    assert_equal 1, DemoReply.count
    assert_includes page, "AI follow-up completed."
  end
end
