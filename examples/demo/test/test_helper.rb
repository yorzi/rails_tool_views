ENV["RAILS_ENV"] = "test"
require_relative "../config/environment"
require "rails/test_help"

class ActiveSupport::TestCase
  # Delivery runs after commit and refuses a surrounding transaction.
  self.use_transactional_tests = false
end

class ActionDispatch::IntegrationTest
  def switch(persona, team = "North")
    post "/identity", params: { persona: persona, team: team }
    assert_response :redirect
  end

  # Requests a draft and returns its chat and review card.
  def request_draft(**params)
    post "/reviews", params: params
    assert_response :redirect
    chat = Chat.where(tenant_ref: "#{session[:workspace]}:#{session.fetch(:team, "North")}").last
    [chat, chat.surfaces.sole]
  end

  def act(card, action, args, key: SecureRandom.uuid, revision: 1)
    post "/rails_tool_views/surfaces/#{card.id}/actions", as: :json,
      params: { action_name: action, arguments: args, idempotency_key: key,
                base_revision: revision, source_component: card.component_key }
  end
end
