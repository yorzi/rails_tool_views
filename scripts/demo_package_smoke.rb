# Run from examples/demo under its bundle. Reuse installed host dependencies,
# replace only the path gem, and prove the host loads the built artifact.
require "bundler"
require "fileutils"
require "rubygems/package"
require "tmpdir"

root = File.expand_path("..", __dir__)
demo = File.join(root, "examples/demo")
dependency_paths = Gem.path
spec = Dir.chdir(root) { Gem::Specification.load("rails_tool_views.gemspec") }
Dir.mktmpdir("installed-review-demo") do |dir|
  host = File.join(dir, "host")
  gems = File.join(dir, "gems")
  FileUtils.mkdir_p(host)
  %w[app bin config db test config.ru Gemfile Gemfile.lock Rakefile].each do |entry|
    FileUtils.cp_r(File.join(demo, entry), host)
  end
  archive = File.join(dir, spec.file_name)
  Dir.chdir(root) do
    Gem::Package.build(spec, false, false, archive)
  end
  gemfile = File.join(host, "Gemfile")
  File.write(gemfile, File.read(gemfile).sub('path: "../.."', spec.version.to_s.inspect))
  env = { "GEM_HOME" => gems, "GEM_PATH" => ([gems] + dependency_paths).join(File::PATH_SEPARATOR),
    "BUNDLE_IGNORE_CONFIG" => "1", "BUNDLE_FROZEN" => "false", "BUNDLE_GEMFILE" => gemfile,
    "RAILS_ENV" => "test", "DATABASE_URL" => "sqlite3:#{dir}/test.sqlite3", "DEMO_GEMS" => gems }
  Bundler.with_unbundled_env do
    Dir.chdir(host) do
      run = ->(*args) { system(env, RbConfig.ruby, *args, exception: true) }
      run.call("-S", "gem", "install", archive, "--local", "--no-document", "--ignore-dependencies")
      run.call("-S", "bundle", "lock", "--local")
      run.call("-S", "bundle", "exec", "bin/rails", "db:prepare")
      run.call("-S", "bundle", "exec", "bin/rails", "test", "test/workbench_test.rb")
      run.call("-S", "bundle", "exec", "bin/rails", "runner", <<~'RUBY')
        expected = File.join(ENV.fetch("DEMO_GEMS"), "gems", "rails_tool_views-#{RailsToolViews::VERSION}")
        abort "Loaded a different gem" unless File.realpath(Gem.loaded_specs.fetch("rails_tool_views").full_gem_path) == File.realpath(expected)
        chat = ReplyDraft.last.chat
        abort "Transcript was not restored" unless chat.messages.order(:id).last.content.include?("Review saved")
        abort "Missing confirmed reply" unless OutboxEntry.exists?(reply_draft_id: chat.reply_draft.id)
        puts "INSTALLED_DEMO_RESTART_PASS"
      RUBY
    end
  end
end
