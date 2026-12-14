RailsToolViews.configure do |config|
  config.scope_resolver = ->(controller) { controller.demo_scope }
  config.agent_adapter = ->(payload, delivery_key:) { ReviewDelivery.call(payload, delivery_key: delivery_key) }
end

Rails.application.config.to_prepare do
  RailsToolViews.reset_registry!
  ReviewCatalog.register
end
