RailsToolViews.configure do |config|
  config.scope_resolver = ->(controller) { controller.demo_scope }

  if ENV["DEMO_DELIVERY"] == "worker"
    # This web process has no adapter. It saves requested follow-ups as pending,
    # and bin/demo-worker delivers them from a second process.
    config.record_pending_without_adapter = true
    config.auto_deliver = false
  else
    # The scripted model answers at once, so the action request can deliver.
    config.agent_adapter = ->(payload, delivery_key:) { ReviewDelivery.call(payload, delivery_key: delivery_key) }
  end
end

Rails.application.config.to_prepare do
  RailsToolViews.reset_registry!
  ReviewCatalog.register
end
