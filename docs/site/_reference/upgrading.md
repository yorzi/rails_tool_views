---
layout: default
title: "Upgrading"
nav_order: 2
description: "Upgrade your existing RailsToolViews host and preserve its saved views."
---

# {{ page.title }}

{{ page.description }}
{: .fs-6 .fw-300 }

After reading this guide, you will know:

* Upgrade a 1.0 host and keep its saved data.
* Update RubyLLM before the 1.0.1 adapter loads.
* Update code that rescued raw registration or identifier exceptions.
* Configure every delivery worker with its adapter.
* Resolve uncertain deliveries and page through cleanup.
* Keep focus, styling and supported versions in view.

## Upgrade from 1.0 to 1.1

{% unless site.released %}
To test the candidate, point your host at the local checkout. Keep the published version in production.
{% endunless %}

```ruby
# Gemfile
{% unless site.released %}gem "rails_tool_views", path: "/path/to/rails_tool_views"{% else %}gem "rails_tool_views", "~> 1.1"{% endunless %}
```

```sh
bundle update rails_tool_views
bin/rails zeitwerk:check
```

Check an existing saved view and replay a prior action in a test database before rolling out the update. Use a maintained Rails 8.1 patch release for deployment.

Existing 1.0.2 hosts need no engine migration. If you have a one-argument RubyLLM chat resolver, you can keep it. Accept a second positional argument to check the referenced Surface against the chat owner. If your resolver already declares an optional second positional parameter for another purpose, make it a keyword: 1.1 passes the payload there. RubyLLM remains optional. The demo has its own SQLite database and uses RubyLLM’s generated models.

With RubyLLM 2.2, match a stored tool result to the SDK tool call’s ID. RubyLLM tracks the provider’s wire ID separately. Keep both when saving your own transcript, or use the SDK’s persisted chat models. The [1.1 guide]({% link _getting_started/whats-new-in-1-1.md %}) covers worker delivery settings.

A saved view now shows **Retry AI follow-up** only when the web process has an `agent_adapter`. Without one, the button always returned `AGENT_NOT_CONFIGURED`.

Existing Surfaces, action receipts, presentation correlations, component digests and delivery keys remain valid. The upgrade check saves data with every published release from 0.1.0 through 1.0.2 and replays it with {{ site.version }}.

Hosts on 0.3 or earlier first follow the [0.4 upgrade guide](https://github.com/yorzi/rails_tool_views/blob/v0.4.0/docs/site/_reference/upgrading.md). It covers draining old workers and delivering after commit.

## Update RubyLLM for 1.0.1

On RubyLLM 1.x the adapter loaded, but every `present_ui` call was refused: 1.x advertises the tool under a class-derived name and never passes the `ToolCall` to `execute`. From 1.0.1, `require "rails_tool_views/adapters/ruby_llm"` raises `Gem::LoadError` unless the bundle has RubyLLM {{ site.requirements.ruby_llm }}. Update both gems together:

```sh
bundle update ruby_llm rails_tool_views
```

Hosts that do not load the adapter, and hosts already on RubyLLM 2, need no change.

## Handle Stable Error Codes

A malformed registration used to raise `NoMethodError`, `KeyError` or `RegexpError`. It now raises `RailsToolViews::Error` during boot: `INVALID_SCHEMA` for an invalid `pattern`, `INVALID_ACTION` for an action definition that is not a Hash or lacks `schema:`, and `INVALID_COMPONENT` for a non-array `expose_to`. Correct registrations behave as before.

An identifier with invalid UTF-8 now raises its own code, such as `INVALID_SCOPE`, instead of `ArgumentError`. `Scope#actor` and `Scope#tenant` return UTF-8 Strings, so a binary-encoded identifier matches its stored row. Values stored in props and state are plain Strings in memory, as they already were after a reload. If your code rescued the old exception classes, rescue `RailsToolViews::Error` and check `code`.

## Configure Every Delivery Worker

`deliver` used to mark pending or failed work `skipped` when no adapter was passed or configured, which ended that follow-up for good. It now raises `AGENT_NOT_CONFIGURED` with HTTP 503 and changes nothing. Make sure every process that delivers loads the same adapter configuration as your web processes. If you relied on the old skip to drop follow-up, call `RailsToolViews.abandon` instead. Dispatch without a configured adapter still records `skipped`.

## Resolve Uncertain Deliveries

Views whose delivery became uncertain after a lease takeover, including rows the 0.3 migration marked conservatively, could never be closed or cleaned up. Check each one against your durable deduplication record, configure `reconciliation_policy`, then call `reconcile_delivery` as [Surface Lifecycle]({% link _advanced/lifecycle.md %}#reconcile-an-uncertain-delivery) shows. Until you do, they stay protected exactly as before.

## Page Through Cleanup

`purge_closed` accepts `after:` and its summary adds `next_after`. Code that compares the whole summary must accept the new key. Replace repeated full batches with the sweep loop in [Surface Lifecycle]({% link _advanced/lifecycle.md %}#sweep-every-batch), so protected views no longer stop newer views from being cleaned.

## Check the Browser

Focus now moves to a Surface's status only after a Turbo replacement. If a test expected focus on the status after a full page load, update it. If you override `app/views/layouts/rails_tool_views/application.html.erb`, keep `nonce: content_security_policy_nonce` on its stylesheet.

## Review the Contract

Read the [Public Contract]({% link _reference/public-contract.md %}) before relying on a name. The RubyLLM adapter is experimental and may change in a minor release. MySQL is outside the supported matrix; stay on a supported database or run your own migration and concurrency checks.
