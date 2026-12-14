---
layout: default
title: "What Is New in 1.1"
nav_order: 5
description: "Run a persisted RubyLLM chat in a Rails host and keep requested follow-ups for a separate worker."
---

# {{ page.title }}

{{ page.description }}

After reading this guide, you will know:

* Run the standalone invoice review demo.
* Choose how a web process records follow-ups.
* Use the interaction payload when resolving a chat.

## Try the standalone host

```sh
bin/demo
```

Open the review page, request a draft, edit it, and confirm. The saved chat adds your confirmation and the assistant's answer. Switch to the team lead to queue the confirmed reply. The [demo guide]({% link _getting_started/demo.md %}) also shows how to run the original workbench.

## Deliver from a worker

Set `record_pending_without_adapter = true` if only the worker loads your adapter. Set `auto_deliver = false` if the host schedules delivery. [Deliver from a Separate Worker]({% link _advanced/continuation.md %}#deliver-from-a-separate-worker) shows both settings, and the [host job example]({% link _advanced/continuation.md %}#run-a-host-job-after-commit) resolves current authority and finds pending work. Run `DEMO_DELIVERY=worker bin/demo` and `bin/demo-worker` to see the two processes in the [demo]({% link _getting_started/demo.md %}#deliver-from-a-worker). Existing configurations keep their delivery behavior.

## Resolve the owner from the interaction

Your RubyLLM chat resolver can declare a second positional parameter for the interaction payload. Use its Surface ID with the context reference to look up the owner. See [RubyLLM Integration]({% link _advanced/ruby-llm.md %}#continue-the-chat) for a complete example. The adapter is still experimental. It is tested with scripted OpenAI and Anthropic transports, not with live providers, so check it against your own model before you rely on it.
