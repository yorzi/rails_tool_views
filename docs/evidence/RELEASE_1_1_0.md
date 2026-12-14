# 1.1.0 verified public delivery

Date: 2026-12-14. Andy asked to merge the reviewed branch to `main` and formally release 1.1.0 (SPEC_BASELINE, 2026-12-14). WORK-20261214-08 prepared the release commit. WORK-20261214-09 records the observed outcome. The review and the local matrix are in [candidate validation](V1_1_CANDIDATE.md).

## Immutable identity

- [RubyGems rails_tool_views 1.1.0](https://rubygems.org/gems/rails_tool_views/versions/1.1.0). The latest-version API reports `1.1.0`, MFA is required, and the runtime dependencies match the gemspec without `ruby_llm`.
- Annotated [v1.1.0](https://github.com/yorzi/rails_tool_views/releases/tag/v1.1.0) points to `58960b1fe5e10f173dc38bdab355aa15a03b356a`, the `main` commit whose CI and Docs passed before tagging.
- GitHub Release "RailsToolViews v1.1.0" was published at `2026-12-14T10:18:24Z`. It is neither a draft nor a prerelease, and it is the repository's latest release.
- Published SHA-256: `d5322f73cceff4bf43de96ff46308d8cba6d15eaff5e4925a604d6fab182b4af`. The RubyGems API, a direct registry download, the GitHub asset and SHA256SUMS agree.
- All 35 published files match the tag's contents and the local release build byte for byte. The archives differ because RubyGems stamps the build time.

`main` was fast-forwarded from `31c89d6`. Earlier tags and versions are unchanged. The existing OIDC publisher and `release` environment were reused, with no credential, permission or DNS change.

## Exact remote runs

| Run | Observed result |
| --- | --- |
| [Branch CI 49260973167](https://github.com/yorzi/rails_tool_views/actions/runs/49260973167) | PASS on 5e1ced0, nine jobs. |
| [Main CI 49262487884](https://github.com/yorzi/rails_tool_views/actions/runs/49262487884) | PASS on 58960b1 before the tag, nine jobs: candidate checks, three core lanes, PostgreSQL, both RubyLLM versions, workbench browser and the standalone demo with its launcher test. |
| [Main Docs 49262487962](https://github.com/yorzi/rails_tool_views/actions/runs/49262487962) | Build and deploy PASS before the tag. |
| [Tag CI 49262887479](https://github.com/yorzi/rails_tool_views/actions/runs/49262887479) | PASS on v1.1.0. The candidate job skips tags by design. |
| [Release 49262887594](https://github.com/yorzi/rails_tool_views/actions/runs/49262887594) | PASS: exact-tag compatibility, package metadata, advisories, isolated install and docs, then OIDC publication and the GitHub Release. |
| [Post-release Pages 49263517557](https://github.com/yorzi/rails_tool_views/actions/runs/49263517557) | Build and deploy PASS. |

## Published artifact and hosted acceptance

`gem install rails_tool_views -v 1.1.0` into an empty GEM_HOME installed 57 gems. Outside Bundler it loaded 1.1.0, Turbo and the install generator on Rails 8.1.4.1, without RubyLLM, and `record_pending_without_adapter` defaulted to false.

After Pages deployed, 22 HTTPS entries returned 200 across the stable, `/next/` and `/v0/` sites, including the API, search, sitemap and llms files. Stable pages install `--version 1.1.0`, Upgrading names `~> 1.1`, and What's New states that the adapter is not tested with live providers. `/next/` installs from `main` and `/v0/` names 0.4.0. Canonical URLs match their channel, HTTP redirects to HTTPS and four internal record paths return 404.

## Evidence boundaries

- The live OpenAI and Anthropic trials were not run. The owner released without them. Scripted transports do not establish live schema acceptance, accuracy, reliability or cost, and the adapter stays experimental.
- DELTA-008 still applies: external setup trials, the bespoke comparison, recurring non-dummy use, an independent security review and the formal disposition are open, not met. MySQL is outside the supported matrix.
- `action.executed` carries no interaction ID, so a host that delivers from a worker scans for pending follow-ups. Adding the ID is an owner decision.
- GitHub warns that `actions/checkout@v4` and `actions/upload-artifact@v4` target the deprecated Node 20. Runs pass on Node 24.
