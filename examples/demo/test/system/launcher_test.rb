require_relative "../application_system_test_case"
require "net/http"
require "open3"

# Runs bin/demo and bin/demo-worker as a developer does: separate processes in
# the development environment that share only a disposable database.
class LauncherTest < ApplicationSystemTestCase
  BIN = Rails.root.join("../../bin").expand_path

  setup do
    @dir = Dir.mktmpdir("demo-launcher")
    @port = TCPServer.open("127.0.0.1", 0) { |server| server.addr[1] }
    @env = { "RAILS_ENV" => "development", "DATABASE_URL" => "sqlite3:#{@dir}/demo.sqlite3",
      "PIDFILE" => "#{@dir}/server.pid", "PORT" => @port.to_s, "DEMO_DELIVERY" => nil, "RETRY_FAILED" => nil }
  end

  teardown do
    stop_demo
    FileUtils.remove_entry(@dir)
  end

  def start_demo(**env)
    log = "#{@dir}/server.log"
    @server = Bundler.with_unbundled_env { spawn(@env.merge(env.transform_keys(&:to_s)), BIN.join("demo").to_s, out: log, err: [:child, :out]) }
    Timeout.timeout(60) do
      until (Net::HTTP.get_response("127.0.0.1", "/", @port).is_a?(Net::HTTPOK) rescue false)
        flunk "bin/demo stopped:\n#{File.read(log)}" if Process.wait(@server, Process::WNOHANG)
        sleep 0.2
      end
    end
  end

  def stop_demo
    return unless @server
    Process.kill("TERM", @server)
    Process.wait(@server)
  rescue Errno::ESRCH, Errno::ECHILD
    nil
  ensure
    @server = nil
  end

  def run_worker(**env)
    output, status = Bundler.with_unbundled_env { Open3.capture2e(@env.merge(env.transform_keys(&:to_s)), BIN.join("demo-worker").to_s) }
    assert status.success?, output
    output
  end

  def confirm_draft(body)
    click_button "Request a draft"
    fill_in "Reply to the customer", with: body
    click_button "Confirm review"
    assert_selector "h3", text: "Confirmed reply"
  end

  test "a worker process delivers and retries, and the chat survives a restart" do
    start_demo(DEMO_DELIVERY: "worker")
    visit "http://127.0.0.1:#{@port}/"
    assert_text "This web process has no agent adapter."
    confirm_draft "Delivered by the worker."
    assert_text "AI follow-up pending."
    assert_no_text "Review saved."
    assert_match(/: completed$/, run_worker)
    assert_includes run_worker, "No follow-ups to deliver."
    click_link "Refresh review"
    assert_text "AI follow-up completed."
    assert_text "Review saved.", count: 1

    check "Fail the first follow-up"
    confirm_draft "Retried by the worker."
    assert_match(/: failed$/, run_worker)
    click_link "Refresh review"
    assert_text "the AI follow-up could not complete."
    assert_no_button "Retry AI follow-up"
    assert_match(/: completed$/, run_worker(RETRY_FAILED: "1"))

    stop_demo
    start_demo
    visit "http://127.0.0.1:#{@port}/"
    assert_text "Retried by the worker."
    assert_text "Review saved.", count: 1
    assert_no_text "This web process has no agent adapter."
    confirm_draft "Delivered in the request."
    assert_text "AI follow-up completed."
  end
end
