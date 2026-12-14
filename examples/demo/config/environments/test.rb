Rails.application.configure do
  config.action_controller.allow_forgery_protection = false
  config.action_dispatch.show_exceptions = :rescuable
  config.hosts.clear
  config.secret_key_base = "test-only-" * 12
end
