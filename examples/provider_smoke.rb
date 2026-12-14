# frozen_string_literal: true

# One synthetic presentation, one Rails action and one continuation.
# Tests inject in-process transports. Only direct execution can opt in to billing.
module ProviderSmoke
  module_function

  # Run in a disposable demo host. Return aggregate diagnostics without message content.
  def run(chat, report)
    scope = RailsToolViews::Scope.new(actor: "demo:provider-smoke", tenant: "local-demo")
    context = "agent:#{SecureRandom.uuid}"
    tool = RailsToolViews::Adapters::RubyLLM::PresentUI.new(keys: [:choice_card], scope: scope, context: context)
    report.merge!(stage: :present, requests: 0)
    chat.with_tools(tool).with_max_output_tokens(512).before_request do
      raise "Unexpected extra request" if report[:requests] >= 3
      report[:requests] += 1
    end
    chat.ask('Call present_ui once with component choice_card, title "Choose a workflow" and options [{"key":"compare","label":"Compare options"}] inside props. After the tool result, wait for the user. When you receive an agent_interaction, acknowledge the selection in text only.')
    card = RailsToolViews.restore(tool.references.sole.fetch(:surface_id), scope: scope)
    report[:stage] = :act
    receipt = RailsToolViews.dispatch(card.id, scope: scope, action: "select_option", arguments: { key: "compare" },
      base_revision: card.revision, idempotency_key: SecureRandom.uuid)
    report[:stage] = :continue
    resolver = lambda do |ref, payload|
      raise "Unexpected interaction" unless ref == context && payload.fetch("surface_id") == card.id
      chat
    end
    adapter = RailsToolViews::Adapters::RubyLLM::Continuation.new(chat_resolver: resolver, delivery: ->(_key, &turn) { turn.call })
    id = receipt.fetch(:interaction_id)
    RailsToolViews.deliver(id, scope: scope, adapter: adapter)
    reply = chat.messages.last
    raise "No continuation" unless RailsToolViews::AgentInteraction.find(id).status == "completed" &&
      reply.role.to_s == "assistant" && reply.content.present? && tool.references.one? && report[:requests] == 3
    report[:stage] = :completed
  ensure
    report.merge!(input_tokens: chat.tokens.input, output_tokens: chat.tokens.output, estimated_usd: chat.cost.total)
  end
end

if $PROGRAM_NAME == __FILE__
  abort "Billable trial requires TOOLVIEWS_LIVE_SMOKE=1" unless ENV["TOOLVIEWS_LIVE_SMOKE"] == "1"
  provider = ENV["TOOLVIEWS_PROVIDER"]
  abort "Choose openai or anthropic" unless %w[openai anthropic].include?(provider)
  model = ENV["TOOLVIEWS_MODEL"].to_s.strip
  abort "Specify an approved TOOLVIEWS_MODEL" if model.empty?
  key = ENV["#{provider.upcase}_API_KEY"]
  abort "Load the provider credential from a protected environment" if key.to_s.strip.empty?

  require "bundler/setup"
  require "tmpdir"
  Dir.mktmpdir("tool-views-trial") do |dir|
    ENV["RAILS_ENV"] = "development"
    ENV["DATABASE_URL"] = "sqlite3:#{dir}/trial.sqlite3"
    require_relative "../test/dummy/config/environment"
    ActiveRecord::Migration.verbose = false
    ActiveRecord::MigrationContext.new(Rails.application.paths["db/migrate"].to_a).migrate
    report = { provider: provider, model: model, stage: :setup }
    begin
      client = RubyLLM.context do |config|
        config.public_send("#{provider}_api_key=", key)
        config.max_retries = 0
      end
      options = provider == "openai" ? { protocol: :chat_completions } : {}
      chat = client.chat(model: model, provider: provider.to_sym, **options)
      ProviderSmoke.run(chat, report)
    rescue StandardError => error
      report[:error] = error.class.name
    end
    puts JSON.generate(report)
    exit 1 unless report[:stage] == :completed && !report[:error]
  end
end
