# frozen_string_literal: true
require_relative "../test_helper"
require "rails_tool_views/adapters/ruby_llm"

# Exercise the SDK's Anthropic Messages encoder/decoder with an in-process HTTP
# transport. Provider schema acceptance and billing require a separate live run.
class AnthropicContractTest < ActiveSupport::TestCase
  class MessagesTransport < Faraday::Adapter
    def call(env)
      super
      request = JSON.parse(env.body)
      blocks = request.fetch("messages").last.fetch("content")
      tool_result = Array.wrap(blocks).find { |block| block.is_a?(Hash) && block["type"] == "tool_result" }
      content = if tool_result
        [{ type: "text", text: "The review card is ready." }]
      elsif request.fetch("messages").length > 1
        [{ type: "text", text: "Selection received." }]
      else
        tool = request.fetch("tools").sole
        schema = tool.fetch("input_schema").fetch("properties")
        raise "Unexpected component" unless schema.fetch("component").fetch("enum") == ["choice_card"]
        raise "Unexpected props" unless schema.fetch("props").fetch("properties").key?("options")
        [{ type: "tool_use", id: "toolu_fixture", name: tool.fetch("name"), input: { component: "choice_card",
          props: { title: "Review", options: [{ key: "compare", label: "Compare" }] } } }]
      end
      response = { id: "msg_fixture", type: "message", role: "assistant", model: request["model"], content: content,
        stop_reason: content.first[:type] == "tool_use" ? "tool_use" : "end_turn", usage: { input_tokens: 0, output_tokens: 0 } }
      save_response(env, 200, JSON.generate(response), { "content-type" => "application/json" })
      @app.call(env)
    end
  end
  Faraday::Adapter.register_middleware(review_messages_test: MessagesTransport)

  test "Anthropic Messages presents a scoped card and continues the same chat offline" do
    RailsToolViews.reset!
    register_card(agent: true)
    chat = RubyLLM.context do |config|
      config.anthropic_api_key = "offline-fixture"
      config.faraday_adapter = :review_messages_test
    end.chat(model: "claude-sonnet-4-5", provider: :anthropic, assume_model_exists: true)
    tool = RailsToolViews::Adapters::RubyLLM::PresentUI.new(keys: [:choice_card], scope: scope, context: "chat-1")
    chat.with_tools(tool)
    assert_equal "The review card is ready.", chat.ask("Present a choice").content
    card = RailsToolViews.restore(tool.references.sole.fetch(:surface_id), scope: scope)
    resolver = ->(context, payload = nil) do
      assert_equal card.context_ref, context
      assert_equal card.id, payload.fetch("surface_id")
      chat
    end
    RailsToolViews.configuration.agent_adapter = RailsToolViews::Adapters::RubyLLM::Continuation.new(
      chat_resolver: resolver, delivery: ->(_key, &turn) { turn.call })
    id = act(card).fetch(:interaction_id)
    RailsToolViews.deliver(id, scope: scope)
    assert_equal "completed", RailsToolViews::AgentInteraction.find(id).status
    assert_equal "Selection received.", chat.messages.last.content
    assert_equal "compare", JSON.parse(chat.messages[-2].content).dig("values", "key")
  end
end

require_relative "../../examples/provider_smoke"

class ProviderSmokeTest < ActiveSupport::TestCase
  test "the release trial exercises both provider protocols offline" do
    DemoSetup.call
    { openai: ["gpt-4.1-mini", :rails_tool_views_demo], anthropic: ["claude-sonnet-4-5", :review_messages_test] }.each do |provider, (model, transport)|
      client = RubyLLM.context do |config|
        config.public_send("#{provider}_api_key=", "offline-fixture")
        config.faraday_adapter = transport
      end
      options = provider == :openai ? { protocol: :chat_completions } : {}
      chat = client.chat(model: model, provider: provider, assume_model_exists: true, **options)
      report = {}
      ProviderSmoke.run(chat, report)
      assert_equal :completed, report[:stage]
      assert_equal 3, report[:requests]
      assert_equal "compare", JSON.parse(chat.messages[-2].content).dig("values", "key")
      assert_raises(RuntimeError) { chat.ask("Do not send a fourth request") }
    end
  end
end
