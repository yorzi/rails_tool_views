# 1.1.0 local candidate

On 2026-12-14, after this review, the owner asked to merge and release 1.1.0 without the live provider trials. The gates below describe the candidate before that decision.

## Branch review on 2026-12-14

WORK-20261214-04..07 reviewed the branch from `074635f`. The results below are for `6e20da7` and replace the counts and checksum in the next section. Suites ran one at a time.

### Defects found and fixed

| Area | Defect |
| --- | --- |
| Gem | A web process without an adapter showed **Retry AI follow-up** after a worker failure. The button could only return 503. |
| Gem | The adapter treated any `chat_resolver` object with its own `parameters` method as a Proc and raised `ArgumentError`. |
| Demo | A new draft hid earlier confirmed replies from the team lead. |
| Demo | One card with a changed component contract made the whole page return 500. |
| Demo | A blank reply reported highlighted fields without a field message. The chat stayed stale after a confirmation. |
| Guides | The worker example called an undefined `HostDelivery`, and no guide said how a worker finds pending follow-ups. |
| Runbook | The failure exercise started `bin/demo`, which no longer reads `TOOLVIEWS_DEMO_AGENT_FAILURE`. It now names `bin/demo-workbench`. |

### Local results

| Check | Result |
| --- | --- |
| Ruby 3.3.5 with Rails 8.0.5.2 and 8.1.4.1, Ruby 4.0.10 with Rails 8.1.4.1 | Each passed 154 tests / 1,337 assertions, eager load, the packaged host, docs examples and the upgrade replays. |
| PostgreSQL 17.12 | 158 / 1,357 and eager load on a private socket. The server stopped. |
| RubyLLM 2.0.0 and 2.2.3 | Each passed 15 / 108 and the guide examples. |
| Standalone demo | 9 / 100 in the checkout and against the installed gem, plus eager load and the restart check. |
| Standalone demo in headless Chrome | 5 / 56, four consecutive passes. One test starts `bin/demo` and `bin/demo-worker` as separate processes against a disposable database. |
| Workbench in headless Chrome | 9 / 81. |
| Manual review in Chrome | 1200px and 360px, reviewer view. No horizontal overflow. The only console error is the expected 422 for a blank reply. |
| Dependencies | `bin/check-dependencies` found no advisories in nine locks. The clean install audited its activated gems against ruby-advisory-db `d11a2222`. |
| Documentation | 5,222 local links resolved. Guide check: zero errors and the two expected candidate warnings across 25 pages. |
| Release checks | `--candidate` passed. The normal check refused the unreleased docs. The metadata rehearsal in a disposable copy accepted only a matching tag, date and history row. |

The package has 35 files. RubyGems stamps the build time into the archive, so each build has its own checksum even when the files are identical. The build used for these checks was `c111d4fcc32b94f3e0b698cce43d406e3d8697290fdfdc77084b3cd7461fbdd7`. For a checksum you can reproduce, set `SOURCE_DATE_EPOCH` to the commit time. With Ruby 3.3.5 and RubyGems 3.5.16, this command at `6e20da7` gives `1fa341035443d8d0c2d1785ad405ea20f8bb4c92c5ae810d548600110bfb920d`:

```sh
SOURCE_DATE_EPOCH=$(git log -1 --format=%ct 6e20da7) gem build rails_tool_views.gemspec
```

### Open observation

The `action.executed` event carries no interaction ID, and the mounted controller has no enqueue hook. A host that delivers from a worker has to scan for pending follow-ups. Adding the ID to the event would extend the public contract, so it is left to the owner.

## Revalidation on 2026-12-14

The published gem is 1.0.2. The local changes on `feat/rubyllm-1-1-host-integration` are based on `a0c5caf`, one commit ahead of official main `31c89d6`. All 59 reference files match the pinned Spec at `0ea28b1`. The package preserves the core gemspec and engine schema.

[Registry versions](https://rubygems.org/gems/ruby_llm) still show RubyLLM 2.2.3 as the latest stable SDK. The demo and current adapter use it. The floor remains 2.0.0. Targeted updates brought Puma to 8.2.0, ViewComponent to 4.25.0, Selenium WebDriver to 4.55.0 and jekyll-vitepress-theme to 1.16.0. Minitest stays at 5.27.0 within the existing 5.x constraint.

### Dependency decision

Before replacement, Rails 7.2.3.2 passed 152 tests and 1,309 assertions but its lock flagged actionmailbox, actionpack, actionview, activestorage and activesupport. The advisories list no patched 7.2 version. The compatibility job now uses [Rails 8.0.5.2](https://rubygems.org/gems/rails/versions/8.0.5.2). 7.2 remains installable and is no longer continuously tested. This does not fix existing 7.2 deployments. Both older branches have passed their [security support deadlines](https://rubyonrails.org/maintenance). Use Rails 8.1.4.1 or a later maintained patch for deployment.

`bin/check-dependencies` refreshed ruby-advisory-db to `d11a2222` and checked all nine manifests and locks without exemptions. The same command runs before release and in candidate CI. The clean install independently resolved Rails 8.1.4.1, loaded the installed gem without RubyLLM, exercised the host and audited the activated dependencies successfully.

### Local verification

| Check | Result |
| --- | --- |
| Ruby 3.3.5 with Rails 8.0.5.2 and 8.1.4.1, Ruby 4.0.10 with Rails 8.1.4.1 | Each passed 152 tests / 1,309 assertions, eager load, packaged host, docs examples and seven upgrade replays from 0.1.0 through 1.0.2. |
| PostgreSQL 17 | 156 / 1,329 and eager load. The private socket server stopped. |
| RubyLLM 2.0.0 and 2.2.3 | Each passed 14 / 100 and guide examples. The release trial ran both protocols with scripted transports, checked the user selection and rejected a fourth request. |
| Independent Rails demo | 2 / 40 in the checkout and 2 / 40 against the installed artifact. The new process restored the transcript and confirmed outbox record. |
| Headless Chrome | Workbench 9 / 81 and standalone host 1 / 7. Both servers and drivers exited. |
| Documentation | Production build served 1.0.2 at root, candidate 1.1.0 under /next/ and 0.4.0 under /v0/. All 5,217 local links resolved. The preview stopped. Guide lint found zero errors and two expected candidate warnings across 25 pages. |
| Release checks | Candidate passed. The normal check refused unreleased docs. Disposable metadata fixtures rejected an incorrect tag, missing date and missing release row and passed with matching inputs. No tag was created. |

At `074635f`, the tested 35-file artifact was `pkg/rails_tool_views-1.1.0.gem` with SHA-256 `2299ca930e7f041bbe36bc82e17f6d7965f4096f1f669e438e269f736ee6de8b`. Rebuild and verify again after editing the release date. The published artifact will have its own checksum.

## Release gates

- The owner deferred paid OpenAI and Anthropic trials. Follow the [release checklist](../operations/02_RELEASE_CHECKLIST.md#provider-trials-before-tagging) after approval of models and spend. Scripted results do not establish live schema acceptance, mixed-catalog accuracy, reliability or cost.
- Keep `released: false` and the changelog undated until release approval. Update the changelog, release history and docs flag together, rebuild and verify the exact approved commit in remote CI and Docs before tagging. Publication and hosted checks are pending.
- External trials, a measured bespoke Rails comparison, recurring two-week host usage, independent security review and formal H2/C/R disposition remain open. MySQL remains outside the supported matrix.

## Earlier candidate on 2026-12-03

Prepared on 2026-12-03. RubyGems lists RubyLLM 2.2.3 as the current stable SDK. The optional adapter also supports the tested 2.0.0 floor. The independent demo uses the 2.2.3 Rails generator. No engine migrations or new runtime gem dependencies.

### Original local results

- Branch `feat/rubyllm-1-1-host-integration` started from the freshly fetched official `31c89d6` and fast-forwarded to the existing host fix `a0c5caf`. All 59 external reference files matched pinned OddlyNiche commit `0ea28b1`.
- Ruby 3.3.5 / Rails 8.1.4.1 and Rails 7.2.3.2, and Ruby 4.0.10 / Rails 8.1.4.1 each passed 152 tests / 1,309 assertions and eager load. An isolated PostgreSQL 17 instance passed 156 / 1,329 and was stopped.
- RubyLLM 2.0.0 and 2.2.3 each passed 13 / 92, including the OpenAI Chat Completions and Anthropic Messages tool loops with in-process transports. The newer SDK assigns invocation IDs and preserves separate provider IDs. The restored workbench transcript sends the original provider ID back to the provider transport.
- The standalone Rails 8.1.4.1 host passed 2 integration tests / 40 assertions against the built and locally installed gem. A fresh process recovered the confirmed outbox entry and persisted conversation. Two host connections delivered the same key with one new user/assistant pair. Chrome passed the keyboard, Turbo focus, narrow layout, failure, retry and lead/outbox test (1 / 7). The original browser suite passed 9 / 81. The normal development launcher served the invoice review form and a CSRF token at a loopback URL, then stopped.
- A temporary copy of the standalone host used Sprockets 4.4.1 / sprockets-rails 3.5.2 in place of Propshaft. Its manifest linked the app modules, stylesheet and `rails_tool_views_controller.js`. Asset precompilation, both host tests (2 / 40) and the same Chrome flow (1 / 7) passed.
- The independent host exposed a missing Turbo require in the engine entry point. Without a direct host Gemfile declaration for Turbo, actions failed at response negotiation. Loading the existing dependency in the gem fixed both native and Turbo paths. There is no engine migration.
- Core and adapter documentation examples, candidate metadata and 35-file package checks passed. The actual old runtimes at v0.1.0, v0.2.0, v0.3.0, v0.4.0, v1.0.0, v1.0.1 and v1.0.2 migrated and replayed saved workflows. Clean network installation, installed host smoke and activated dependency audit passed in an empty GEM_HOME. Stable v1.0.2, next 1.1.0 and archived v0.4.0 documentation built locally with 5,215 links checked and zero broken. Guide lint found zero errors and two expected unreleased-version warnings across 25 pages.
