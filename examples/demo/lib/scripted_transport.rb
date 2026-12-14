# A deterministic OpenAI Chat Completions endpoint for the local review workflow.
class ScriptedTransport < Faraday::Adapter
  def call(env)
    super
    request = JSON.parse(env.body)
    last = request.fetch("messages").last
    message = if last.fetch("role") == "tool"
      { role: "assistant", content: "Edit the reply and confirm it in the review card." }
    elsif last.fetch("content").to_s.include?("agent_interaction")
      { role: "assistant", content: "Review saved. A team lead can now queue the reply." }
    else
      tool = request.fetch("tools").sole.fetch("function")
      arguments = { component: "reply_review", props: { draft: "We received your request for a replacement invoice." } }
      { role: "assistant", content: nil, tool_calls: [{ id: "review_#{SecureRandom.hex(8)}", type: "function",
        function: { name: tool.fetch("name"), arguments: JSON.generate(arguments) } }] }
    end
    response = { id: "offline-review", object: "chat.completion", model: request.fetch("model"), created: 0,
      choices: [{ index: 0, message: message, finish_reason: message[:tool_calls] ? "tool_calls" : "stop" }],
      usage: { prompt_tokens: 0, completion_tokens: 0, total_tokens: 0 } }
    save_response(env, 200, JSON.generate(response), { "content-type" => "application/json" })
    @app.call(env)
  end
end
