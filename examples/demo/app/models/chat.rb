class Chat < ApplicationRecord
  acts_as_chat
  has_one :reply_draft

  def scope
    RailsToolViews::Scope.new(actor: actor_ref, tenant: tenant_ref)
  end

  def context_ref
    "chat:#{id}"
  end

  def prepare_review
    self.protocol = :chat_completions
    with_tools(RailsToolViews::Adapters::RubyLLM::PresentUI.new(keys: [:reply_review], scope: scope, context: context_ref))
  end

  def self.for_surface!(context, surface)
    chat = find_by(id: context.to_s[/\Achat:([1-9]\d*)\z/, 1], actor_ref: surface.actor_ref, tenant_ref: surface.tenant_ref)
    return chat if chat && context == surface.context_ref

    raise RailsToolViews::Error.new("NOT_ALLOWED", status: 403)
  end
end
