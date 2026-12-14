class WorkbenchController < ApplicationController
  before_action :require_reviewer, only: [:create, :playground]

  def show
    @recent_chats = chats.order(id: :desc).limit(10)
    @chat = params[:chat_id].present? ? chats.find(params[:chat_id]) : @recent_chats.first
    @cards = []
    if persona == "reviewer"
      if @chat
        @chat.messages.where(role: "tool").order(:id).each do |message|
          result = JSON.parse(message.content)
          @cards << RailsToolViews.restore(result.fetch("surface_id"), scope: demo_scope) if result["status"] == "presented"
        end
      end
      @playground = RailsToolViews::Surface.where(actor_ref: demo_scope.actor, tenant_ref: demo_scope.tenant, context_ref: "playground").order(:created_at, :id).last
    end
  end

  def switch
    return head :unprocessable_entity unless %w[reviewer lead].include?(params[:persona]) && %w[North South].include?(params[:team])
    session[:persona], session[:team] = params.values_at(:persona, :team)
    redirect_to root_path, status: :see_other
  end

  def create
    Chat.transaction do
      chat = chats.create!(actor_ref: demo_scope.actor, model: "gpt-4.1-mini", provider: "openai",
        fail_next_delivery: params[:simulate_failure] == "1")
      chat.prepare_review.ask("Draft a reply to the replacement invoice request.")
    end
    redirect_to root_path, status: :see_other
  end

  def playground
    key = { "partial" => :choice_card, "component" => :component_card }.fetch(params[:renderer])
    RailsToolViews.present(key, props: {}, scope: demo_scope, context: "playground")
    redirect_to root_path, status: :see_other
  rescue KeyError
    head :unprocessable_entity
  end

  def enqueue
    return head :forbidden unless persona == "lead"
    draft = ReplyDraft.joins(:chat).where(chats: { tenant_ref: demo_scope.tenant }).find(params[:id])
    OutboxEntry.create_or_find_by!(reply_draft_id: draft.id) { |entry| entry.body = draft.body }
    redirect_to root_path, status: :see_other
  end

  private

  def chats
    Chat.where(tenant_ref: demo_scope.tenant)
  end

  def require_reviewer
    head :forbidden unless persona == "reviewer"
  end
end
