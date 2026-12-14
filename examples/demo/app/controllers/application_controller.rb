class ApplicationController < ActionController::Base
  helper_method :demo_scope, :persona, :team, :worker_delivers?

  def demo_scope
    workspace = session[:workspace] ||= SecureRandom.uuid
    RailsToolViews::Scope.new(actor: persona, tenant: "#{workspace}:#{team}")
  end

  # True when this web process saves follow-ups for bin/demo-worker.
  def worker_delivers?
    RailsToolViews.configuration.agent_adapter.nil?
  end

  def persona
    session.fetch(:persona, "reviewer")
  end

  def team
    session.fetch(:team, "North")
  end
end
