---
layout: default
title: "Demo Workbench"
nav_order: 4
description: "Explore persistent components, host-owned workflows and a RubyLLM agent chat with offline fixtures."
---

# {{ page.title }}

{{ page.description }}
{: .fs-6 .fw-300 }

After reading this guide, you will know:

* Run and stop the local reference application.
* Deliver a follow-up from a separate worker process.
* Exercise successful actions, validation and role boundaries.
* Close a view and watch cleanup become eligible.
* Watch a RubyLLM chat present a view and continue from your choice.
* Inspect continuation failure without contacting a provider.

## Start the standalone demo

```sh
bin/demo
```

Open `http://127.0.0.1:3100`. Request an invoice reply, edit it, and confirm. The chat above the card adds your confirmation and the assistant's answer. Reload to see the same persisted turns. Switch to the lead in the same team to queue any confirmed reply in the local outbox. The component playground presents the same choice as a Partial and as a ViewComponent. Select **Fail the first follow-up** before asking for another draft to exercise retry. Each browser session owns its workspace.

The application in `examples/demo` has an independent Gemfile and SQLite database. It uses RubyLLM's generated chat and message models. A scripted transport supplies replies in process. The saved records under the chat show the card's revision, the follow-up status, the delivery attempts and the host receipt. Stop the server with Ctrl-C.

### Deliver from a worker

In production, a web process often has no model credentials and a worker continues the chat. Start the demo that way:

```sh
DEMO_DELIVERY=worker bin/demo
```

Request a draft and confirm it. The card reports a pending follow-up, because this web process has no adapter. In another terminal, run the worker:

```sh
bin/demo-worker
```

It delivers every pending follow-up once and exits. Choose **Refresh review** to see the completed follow-up and the assistant's answer. Run the worker again and it finds nothing to deliver.

To exercise recovery, select **Fail the first follow-up** before you request a draft. The first worker run fails, and the card offers no retry, because only a worker can deliver. Run `RETRY_FAILED=1 bin/demo-worker` to retry it.

The web settings are in `examples/demo/config/initializers/rails_tool_views.rb` and the scan is in `examples/demo/app/services/follow_up_worker.rb`. Read [Agent Continuation]({% link _advanced/continuation.md %}#deliver-from-a-separate-worker) to run the same scan from your own jobs.

## Start the workbench

From the repository root, run:

```sh
bin/demo-workbench
```

The first run installs the demo bundle from `gemfiles/adapter.gemfile`, which adds RubyLLM to the core dependencies. Open `http://127.0.0.1:3100`. The server binds to loopback. Use `Ctrl-C` to stop it when finished. The default local SQLite database preserves completed work across restarts. If the port is occupied, run `PORT=3197 bin/demo-workbench` and open `http://127.0.0.1:3197`.

The application uses deterministic fixtures. It does not send customer messages or call an AI provider. Synthetic identity switching is a testing aid, not production authentication.

## Present a component

In **Component playground**, choose **Present ChoiceCard**, select an option, and save it. Refresh to verify that the view retains the selection. **Refresh action log** reloads committed selections; the log is a page-load snapshot, not a live event feed.

**Present in chat** uses the same trusted component with a deterministic host callback. **Render ViewComponent** exercises the optional renderer. **Show empty state** checks a component without options. Each presentation adds a saved view to the current browser session's workspace.

## Close and clean up a view

Choose **Close view** under a saved view. It becomes read-only, and its saved actions can no longer change. **Preview cleanup** reports it as protected, because the demo keeps a closed view's data for one minute. After a minute, preview again and the view is eligible. **Clean eligible views** removes its props, state and action receipts. The view's identity and the business action log remain. Read [Surface Lifecycle]({% link _advanced/lifecycle.md %}) for the deadlines and policies a real host sets.

## Talk to an agent

Open **Agent chat** and ask for help, for example "Help me choose the next step". The model calls the `present_ui` tool, and the transcript shows the trusted ChoiceCard it presented. Choose a workflow and save. Your choice returns to the same chat as a new user turn, and the model answers below it. Reload the page: the transcript, the saved selection and the reply remain.

The chat is a real `RubyLLM::Chat`. RubyLLM renders the OpenAI Chat Completions request, parses the tool call, passes the `ToolCall` to `PresentUI` and runs the follow-up through `Continuation`. Only the network is replaced: an offline transport answers in the provider's format, so no API key is needed. Read [RubyLLM Integration]({% link _advanced/ruby-llm.md %}) for the same wiring in your host.

To try a live OpenAI model with your own key, set `OPENAI_API_KEY` in your shell, then start the demo with `RAILS_TOOL_VIEWS_DEMO_LLM=openai bin/demo-workbench`. `RAILS_TOOL_VIEWS_DEMO_MODEL` chooses the model. The project does not test live mode, and each message and each follow-up is a paid request.

## Validate a customer

Open **Customer intake** as a lead. Enter an invalid email and submit. The form retains your values and shows field feedback. Correct the email and create the customer. Refresh to inspect the saved result. Use **Start another customer draft** for a fresh form; completed records remain intact.

## Review a support reply

Open **Support workspace**, search for a ticket, and select it from the tenant inbox. View the authorized account and assign a team member as a lead. Request a reply draft, edit its text, then approve it. As a lead, select the confirmation checkbox and queue the reviewed reply locally.

The final state represents a local outbox record, not external delivery. Switching identities opens the support workspace. An agent cannot assign tickets or confirm the queue. Switching tenants changes the visible records; permission checks also run when a saved action is submitted.

## Review and export content

Open **Content review**. Save a human edit, supply feedback and request regeneration. Inspect **Recent version history** to see the separate host versions. As a lead, accept the current version and prepare its text export. The download contains the accepted version.

Acceptance locks that draft. **Start a new result draft** creates separate work without overwriting the accepted content.

## Exercise failure and retry

Stop the normal server, then run:

```sh
TOOLVIEWS_DEMO_AGENT_FAILURE=1 bin/demo-workbench
```

Request a reply draft or regeneration. The action remains saved while follow-up fails. Stop the server, restart with `bin/demo-workbench`, reload and choose **Retry AI follow-up**. This verifies the local callback path, not a live provider.

For the underlying contract, read [Continuation]({% link _advanced/continuation.md %}).
