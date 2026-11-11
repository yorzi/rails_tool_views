# frozen_string_literal: true

require "minitest/autorun"
require "open3"

class ParentControllerHostTest < Minitest::Test
  def test_missing_application_controller_names_the_required_configuration
    assert_invalid_parent("missing", 'could not resolve "::ApplicationController"')
  end

  def test_api_application_controller_names_the_required_configuration
    assert_invalid_parent("api", '"::ApplicationController" must inherit from ActionController::Base')
  end

  def test_eager_loading_with_an_explicit_html_parent
    %w[missing api].each do |host_controller|
      output, errors, status = run_host("eager", host_controller, "ActionController::Base")

      assert status.success?, errors
      assert_equal ["Host booted", "ActionController::Base"], output.lines(chomp: true)
    end
  end

  private

  def assert_invalid_parent(host_controller, reason)
    %w[eager lazy].each do |mode|
      output, errors, status = run_host(mode, host_controller)

      refute status.success?
      assert_equal(mode == "lazy" ? ["Host booted"] : [], output.lines(chomp: true))
      assert_includes errors, "(ArgumentError)"
      assert_includes errors, reason
      assert_includes errors, "Set config.parent_controller"
    end
  end

  def run_host(*arguments)
    fixture = File.expand_path("fixtures/parent_controller_host.rb", __dir__)
    Open3.capture3(RbConfig.ruby, fixture, *arguments)
  end
end
