module ReviewCatalog
  TEXT = { type: "string", minLength: 1, maxLength: 1000 }.freeze
  EMPTY = { type: "object", additionalProperties: false, properties: {} }.freeze

  def self.register
    reviewer = ->(access) { access.actor == "reviewer" && access.tenant.present? }
    draft_schema = { type: "object", additionalProperties: false, required: ["draft"], properties: { draft: TEXT } }
    RailsToolViews.register(:reply_review, description: "Review the invoice reply", schema: draft_schema,
      partial: "workbench/review", policy: reviewer, expose_to: [:agent],
      actions: { confirm: { schema: draft_schema, policy: reviewer, handler: method(:confirm) } })

    { choice_card: { partial: "workbench/choice" }, component_card: { component: ChoiceComponent } }.each do |key, renderer|
      RailsToolViews.register(key, description: "Choose a review priority", schema: EMPTY, **renderer, policy: reviewer,
        actions: { select: { schema: { type: "object", additionalProperties: false, required: ["priority"],
          properties: { priority: { type: "string", enum: %w[normal urgent] } } }, policy: reviewer,
          handler: ->(access) { RailsToolViews::Transition.new(state: { priority: access.arguments.fetch("priority") }) } } })
    end
  end

  def self.confirm(access)
    chat = Chat.for_surface!(access.context_ref, access.surface)
    raise RailsToolViews::Error.new("ALREADY_REVIEWED", status: 409) if chat.reply_draft
    body = access.arguments.fetch("draft").strip
    if body.empty?
      raise RailsToolViews::ValidationError.new(fields: { draft: "Enter a reply before confirming." }, values: { draft: "" })
    end
    chat.create_reply_draft!(body: body)
    RailsToolViews::Transition.new(state: { reviewed: true, body: body }, agent: true)
  end
end
