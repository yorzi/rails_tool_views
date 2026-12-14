class ApplicationController < ActionController::Base
  helper_method :demo_scope, :persona, :team

  def demo_scope
    workspace = session[:workspace] ||= SecureRandom.uuid
    RailsToolViews::Scope.new(actor: persona, tenant: "#{workspace}:#{team}")
  end

  def persona
    session.fetch(:persona, "reviewer")
  end

  def team
    session.fetch(:team, "North")
  end
end
