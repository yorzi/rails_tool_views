# frozen_string_literal: true

ENV["RAILS_ENV"] = "test"
ENV.delete("DATABASE_URL")
require "bundler/setup"
require "tmpdir"
require "fileutils"
require "rails"
require "active_record/railtie"
require "action_controller/railtie"
require "rails_tool_views"

class ParentControllerHost < Rails::Application
end

eager_load, host_controller, parent = ARGV

Dir.mktmpdir("rails-tool-views-host") do |root|
  FileUtils.mkdir_p(File.join(root, "config"))
  File.write(File.join(root, "config/database.yml"), <<~YAML)
    test:
      adapter: sqlite3
      database: ":memory:"
  YAML

  if parent
    initializers = File.join(root, "config/initializers")
    FileUtils.mkdir_p(initializers)
    File.write(File.join(initializers, "rails_tool_views.rb"), <<~RUBY)
      RailsToolViews.configure { |config| config.parent_controller = #{parent.inspect} }
    RUBY
  end

  if host_controller == "api"
    controllers = File.join(root, "app/controllers")
    FileUtils.mkdir_p(controllers)
    File.write(File.join(controllers, "application_controller.rb"), <<~RUBY)
      class ApplicationController < ActionController::API
      end
    RUBY
  end

  app = ParentControllerHost.instance
  app.config.root = root
  app.config.load_defaults 7.2
  app.config.api_only = host_controller == "api"
  app.config.eager_load = eager_load == "eager"
  app.config.secret_key_base = "test-parent-controller-host"
  app.config.logger = ActiveSupport::Logger.new(File::NULL)
  app.initialize!
  puts "Host booted"
  puts RailsToolViews::SurfacesController.superclass.name
end
