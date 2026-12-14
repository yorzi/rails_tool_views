require Rails.root.join("app/services/scripted_transport")
Faraday::Adapter.register_middleware(review_fixture: ScriptedTransport)
RubyLLM.configure do |config|
  config.default_model = "gpt-4.1-mini"
  config.openai_api_key = "offline-fixture"
  config.faraday_adapter = :review_fixture
end
