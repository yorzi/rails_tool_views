# Re-entry

1.1.0 is the published gem. It includes an independent persisted-chat demo on RubyLLM 2.2.3, a payload-aware resolver and opt-in pending delivery for split web/worker deployments. See [delivery evidence](docs/evidence/RELEASE_1_1_0.md) and [Current Work](docs/agent/02_CURRENT_WORK.md).

Use `bin/demo` for invoice review, `DEMO_DELIVERY=worker bin/demo` with `bin/demo-worker` for delivery from a second process, and `bin/demo-workbench` for the original examples. Install the core, adapter and demo bundles before `bin/check`. Run the standalone demo's system tests, including the launcher test, from `examples/demo` with `bin/rails test:system`.

The RubyLLM adapter stays experimental. The live OpenAI and Anthropic trials were not run and need approval for models and spend. For the next release, add `v1.1.0` to `scripts/upgrade_smoke.rb` and follow the [release checklist](docs/operations/02_RELEASE_CHECKLIST.md).
