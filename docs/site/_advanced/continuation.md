---
layout: default
title: "Agent Continuation"
nav_order: 2
description: "Continue an agent after a committed action and retry failures explicitly."
---

# {{ page.title }}

{{ page.description }}
{: .fs-6 .fw-300 }

After reading this guide, you will know:

* Request continuation after an action commits.
* Deduplicate delivery and retry failed attempts.
* Deliver from a worker when the web process has no adapter.

## Request a Follow-Up

Return a `Transition` with `agent: true` from the action handler. This persists an `AgentInteraction` along with the action receipt. A configured adapter runs after commit. By default, if no adapter is configured when the action commits, the action still succeeds and the interaction is recorded as `skipped`. Direct Ruby dispatch callers invoke delivery explicitly, while the mounted controller can deliver automatically.

The adapter receives a structured payload and `delivery_key:`. Authorize the referenced conversation in the host and deduplicate that delivery key durably. Never infer an assistant or tool transcript message from UI text.

## Deliver Explicitly

Call `RailsToolViews.deliver(interaction_id, scope: scope)` for the saved interaction. To retry a failed delivery, pass `retry_failed: true`. A failure preserves the committed Surface and stores `AGENT_UNAVAILABLE`. A completed or skipped interaction is not delivered again.

If delivery would start but no adapter is passed or configured, `deliver` raises `AGENT_NOT_CONFIGURED` with HTTP 503 and leaves the interaction unchanged. A worker that booted without its adapter configuration therefore fails loudly, and a configured worker can deliver the same work later with the same delivery key. To stop follow-up on purpose, use `RailsToolViews.abandon`.

For slow work, set `auto_deliver = false` and have the host enqueue delivery. The gem does not provide a job queue or poll a provider. Re-resolve authorized scope in the job; do not serialize a browser-supplied identity as authority.

## Deliver from a Separate Worker

Your web process may not load the adapter, for example when only the worker has provider credentials. By default that web process records the follow-up as `skipped`, and no worker can pick it up later. Keep it pending instead:

```ruby
# Web process
RailsToolViews.configure do |config|
  config.record_pending_without_adapter = true
  config.auto_deliver = false
end
```

The view shows that its follow-up is pending, and the action returns HTTP 202. The worker sets `agent_adapter` and calls `deliver`. Both settings also work when web and worker share one initializer.

If the worker's attempt fails, the saved view reports the failure without a **Retry AI follow-up** button, because this web process cannot deliver. Retry from the worker with `retry_failed: true`. A web process that has the adapter keeps the button.

To watch both processes work, run the [demo with a worker]({% link _getting_started/demo.md %}#deliver-from-a-worker).

## Run a Host Job After Commit

```ruby
class ContinueViewJob < ApplicationJob
  def perform(interaction_id, membership_id:, retry_failed: false)
    membership = Membership.active.find(membership_id)
    scope = RailsToolViews::Scope.new(
      actor: membership.actor_ref, tenant: membership.tenant_ref)
    RailsToolViews.deliver(interaction_id, scope: scope,
      retry_failed: retry_failed)
  end
end
```

`Membership` is a host model in this example. Re-resolve current identity and permissions from trusted host data. Deliver outside database transactions; an open transaction raises `DELIVERY_IN_TRANSACTION` before calling the adapter. Dispatch can join a host transaction, but enqueue the job only after commit.

When your code calls `dispatch`, enqueue the job with the receipt's `interaction_id`. The mounted controller has no enqueue hook, and a process can stop between commit and enqueue. Cover both cases with a recurring scan of committed work:

```ruby
class DeliverPendingViewsJob < ApplicationJob
  def perform
    RailsToolViews::AgentInteraction.where(status: "pending").includes(:surface).find_each do |interaction|
      surface = interaction.surface
      membership = Membership.active.find_by(
        actor_ref: surface.actor_ref, tenant_ref: surface.tenant_ref)
      ContinueViewJob.perform_later(interaction.id, membership_id: membership.id) if membership
    end
  end
end
```

Enqueueing the same interaction twice is safe: one job claims it and the other does nothing. Resolve and authorize each owner again. Do not automatically retry `failed` work without an explicit host decision. A fresh `delivering` lease skips another call; an expired lease can be reclaimed.

The maintained demo includes `DemoV1::ContinuationJob`. Its tests boot another process, stop it after the host effect commits and restart delivery with the same key. The host receipt prevents a second reply. The gem provides no job scheduler.

## Handle Uncertain Remote Outcomes

An unfinished claim has a `delivery_lease`. After expiry it can be reclaimed. The process may fail after a remote service accepted a request but before local completion, so the receiver must deduplicate by delivery key. Exactly-once remote delivery is not guaranteed. Each claim increments the existing attempt counter. Only that attempt can acknowledge success or failure; a late callback cannot overwrite a newer claim or emit its terminal event. This fence protects Engine status, not remote effects.

`RailsToolViews::Adapters::RubyLLM::Continuation` accepts `chat_resolver:` and `delivery:` callables. The resolver returns an authorized chat; the delivery callable performs durable deduplication around the provided block. The adapter starts a supported user turn with `Chat#ask`. The host owns its conversation and pending-tool lifecycle.

A lease takeover records durable uncertainty for [lifecycle protection]({% link _advanced/lifecycle.md %}#protect-uncertain-delivery). Do not treat an expired lease or a terminal status as proof. When your deduplication record settles the outcome, [reconcile the delivery]({% link _advanced/lifecycle.md %}#reconcile-an-uncertain-delivery).

## Next Steps

* [Production Boundaries]({% link _advanced/production.md %}) covers outbox and retention choices.
* [Configuration]({% link _getting_started/configuration.md %}) lists delivery settings.

* [Operational Diagnostics]({% link _advanced/diagnostics.md %}) explains metadata-only outcome events.
