# frozen_string_literal: true

# Package checks after building. --candidate permits unreleased docs locally;
# release CI omits it and must refuse an unreleased configuration.
require "rubygems/package"
require "date"
require "pathname"
require "tmpdir"
require "yaml"
require_relative "../lib/rails_tool_views/version"

version = RailsToolViews::VERSION
tag = ENV.fetch("GITHUB_REF_NAME", "v#{version}")
abort "Tag #{tag} does not match v#{version}" unless tag == "v#{version}"
config = YAML.load_file("docs/site/_config.yml")
abort "Docs version differs" unless config.fetch("version") == version
supported = File.read("SECURITY.md", encoding: "UTF-8").scan(/\b(\d+)(?:\.\d+)*\.x\b/).flatten
major = version.split(".").first
abort "SECURITY.md must name only the #{major}.x release line, found #{supported}" unless supported.any? && supported.all?(major)
candidate = ARGV.include?("--candidate")
abort "Docs are not marked released" unless candidate || config.fetch("released") == true
heading = File.foreach("CHANGELOG.md", chomp: true).find { |line| line.start_with?("## [") }
prefix = "## [#{version}] - "
abort "Latest changelog section must be #{version}" unless heading&.start_with?(prefix)
date = heading.delete_prefix(prefix)
unless candidate && date == "Unreleased" && !config.fetch("released")
  abort "Expected an ISO release date in CHANGELOG.md" unless /\A\d{4}-\d{2}-\d{2}\z/.match?(date) && Date.iso8601(date).to_s == date
  history = File.read("docs/site/_reference/release-history.md")
  row = "| [#{version}](https://github.com/#{config.fetch("repository")}/releases/tag/v#{version}) | #{date} |"
  abort "Release history must match the tag and changelog date" unless history.lines.any? { |line| line.start_with?(row) }
end

package = Gem::Package.new("pkg/rails_tool_views-#{version}.gem")
package.verify
spec = package.spec
abort "Wrong package identity" unless spec.name == "rails_tool_views" && spec.version.to_s == version
abort "Missing license" unless spec.licenses == ["MIT"]
abort "Wrong push host" unless spec.metadata["allowed_push_host"] == "https://rubygems.org"
abort "MFA metadata required" unless spec.metadata["rubygems_mfa_required"] == "true"
abort "Missing documentation URL" unless spec.metadata.fetch("documentation_uri").start_with?("https://")
files = package.contents
required = %w[LICENSE.txt README.md CHANGELOG.md SECURITY.md lib/rails_tool_views.rb lib/rails_tool_views/version.rb]
abort "Missing package files: #{required - files}" unless (required - files).empty?
unexpected = files.reject { |path| path.match?(%r{\A(?:app|config|db|lib)/}) || required.include?(path) }
abort "Unexpected package files: #{unexpected}" unless unexpected.empty?
forbidden = files.select do |path|
  path.match?(%r{(?:\A|/)(?:\.env[^/]*|credentials[^/]*|master\.key|[^/]*\.(?:pem|key|sqlite3?|db|gem))\z}i) ||
    path.match?(%r{(?:\A|/)(?:storage|log|tmp|vendor|node_modules|\.git)(?:/|\z)})
end
abort "Forbidden package files: #{forbidden}" unless forbidden.empty?
Dir.mktmpdir("rails_tool_views-docs-") do |directory|
  package.extract_files(directory, "*.md")
  broken = Dir.glob("**/*.md", base: directory).flat_map do |document|
    File.read(File.join(directory, document), encoding: "UTF-8").scan(/\]\(([^)\s#]+)/).flatten.filter_map do |target|
      next if target.match?(/\A[a-z][a-z0-9+.-]*:/i)
      "#{document} -> #{target}" unless files.include?(Pathname(File.dirname(document)).join(target).cleanpath.to_s)
    end
  end
  abort "Packaged Markdown links to files the gem does not ship: #{broken}" unless broken.empty?
end
abort "Core must not depend on RubyLLM" if spec.runtime_dependencies.any? { |dependency| dependency.name == "ruby_llm" }
puts "#{candidate ? "CANDIDATE_PACKAGE_PASS" : "RELEASE_PACKAGE_PASS"}: #{spec.full_name}, #{files.length} reviewed files, tag/docs/changelog/license/MFA metadata aligned"
