# Re-entry

1.0.2 is the published gem. The local 1.1.0 candidate includes an independent persisted-chat demo on RubyLLM 2.2.3, a payload-aware resolver and opt-in pending delivery for split web/worker deployments. See [candidate evidence](docs/evidence/V1_1_CANDIDATE.md) and [Current Work](docs/agent/02_CURRENT_WORK.md).

Use `bin/demo` for invoice review, `DEMO_DELIVERY=worker bin/demo` with `bin/demo-worker` for delivery from a second process, and `bin/demo-workbench` for the original examples. Install the core, adapter and demo bundles before `bin/check`. Run the standalone demo's system tests, including the launcher test, from `examples/demo` with `bin/rails test:system`.

Before public release, run `bin/check-dependencies`, obtain approval for and run both provider trials and verify exact candidate CI and docs. The owner requested an offline candidate and deferred live trials.
