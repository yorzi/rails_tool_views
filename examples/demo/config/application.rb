require_relative "boot"
require "rails/all"
Bundler.require(*Rails.groups)
require "rails_tool_views/adapters/ruby_llm"

module RailsToolViewsDemo
  class Application < Rails::Application
    config.load_defaults 8.1
    config.eager_load = false
    config.log_level = :info
    config.active_storage.service = :local
    config.active_record.dump_schema_after_migration = false
    config.action_controller.perform_caching = false
  end
end
