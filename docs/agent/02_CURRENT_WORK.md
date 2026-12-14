# Current work

## Owner-authorized 1.1.0 release (2026-12-14)

- [x] WORK-20261214-08: fast-forward `main`, 1.1.0 release date, `released: true`, release history, owner decision on the provider trials and the release checks.
- [x] WORK-20261214-09: push `main`, exact CI/Docs, annotated `v1.1.0`, OIDC publication, registry/checksum/Release, hosted docs, delivery evidence.

Published 1.1.0 at 58960b1; see ../evidence/RELEASE_1_1_0.md. No next iteration, provider call or future release is automatically authorized. Open for the owner: live provider trials, and whether `action.executed` should carry the interaction ID.

## 1.1.0 candidate review (2026-12-14)

Andy asked for a review of this branch, fixes, a stronger demo, integration and E2E coverage, per-fix commits and a branch push. Tagging and publication are not authorized.

- [x] WORK-20261214-04: split web/worker delivery over HTTP, the dead retry button, resolver detection and the host delivery guide.
- [x] WORK-20261214-05: standalone demo correctness: lead queue, changed contracts, field feedback, transcript refresh.
- [x] WORK-20261214-06: demo worker mode, layout and E2E coverage.
- [x] WORK-20261214-07: full local matrix, candidate evidence and stale launcher references. The branch push and its remote CI follow this commit.

## 1.1.0 dependency and release verification (2026-12-14)

- [x] WORK-20261214-01: Refresh compatibility coverage, audit all bundles, exercise the demo and verify the offline candidate and publication checks.

## 1.1.0 local preparation (2026-12-03)

- [x] WORK-20261203-01: Prepare the optional adapter on RubyLLM 2.2.3, exercise a standalone persisted-chat host and verify the compatible local candidate.

## Owner-requested host integration fixes (2026-11-11)

- [x] WORK-20261111-01: DEP-010 actionable parent-controller diagnostics with independent Rails host coverage. DEP-011 esbuild setup using the bundled Stimulus factory. Verified locally.

## Owner-authorized consumer findings and 1.0.2 release (2026-10-30)

- [x] WORK-20261030-01: rails_ai_admin DEP-006 fixed (installer keeps an existing Engine mount); DEP-001 confirmed as a documented process-wide constraint, documented in Configuration and listed as an owner decision in ROADMAP.
- [x] WORK-20261030-02: 1.0.2 metadata, changelog, release history and full local release checks.
- [x] WORK-20261030-03: push `main`, exact CI/Docs, annotated `v1.0.2`, OIDC publication, registry/checksum/Release, hosted docs, delivery evidence.

- [x] WORK-20261030-04: the new installer test leaked a mount into the shared route helpers under some seeds (CI red on the record commit); it now draws under a stand-in engine. Test-only.

Published 1.0.2 at 1964ed5; see ../evidence/RELEASE_1_0_2.md. No next iteration, provider call or future release is automatically authorized. The roadmap's "Decisions for the owner", now including one runtime per process, stay open.

## Owner-requested standalone demo planning (2026-10-28)

- [x] WORK-20261028-04：制定仓库内独立 Rails demo 计划；owner 选择独立宿主以验证真实 gem 接入。范围为 `examples/demo/`、普通组件往返与持久化 RubyLLM 回复审阅，默认离线。

计划是本地可选材料：`drafts/2026-10-28-standalone-rails-demo-plan.md`，不纳入版本控制。截至 2026-10-28 仅完成规划。2026-12-03 的实现和验收见 WORK-20261203-01。不自动启动新版本、provider 调用或发布。

## Owner-authorized review and 1.0.1 release (2026-10-28)

- [x] WORK-20261028-01: review of WORK-20261026-03..08; demo follow-ups; adapter CI on RubyLLM 2.0.0, the new floor.
- [x] WORK-20261028-02: 1.0.1 metadata (`released: true`), changelog, release history, Upgrading, 1.0.0 upgrade coverage, full local release checks.

- [x] WORK-20261028-03: owner go-ahead; `main` fast-forwarded and pushed, exact CI/Docs, annotated `v1.0.1`, OIDC publication, registry/checksum/Release, stable 1.0.1, `/next/`, `/v0/` HTTPS acceptance, delivery evidence.

Published 1.0.1 at 7f50284; see ../evidence/RELEASE_1_0_1.md. No next iteration, provider call or future release is automatically authorized. The roadmap's "Decisions for the owner" stay open.

## Owner-requested post-1.0 audit, demo and roadmap (2026-10-26)

- [x] WORK-20261026-03: the RubyLLM adapter refuses RubyLLM 1.x, where its tool was never callable.
- [x] WORK-20261026-04: demo correctness: the published-version label and an interactive cleanup window.
- [x] WORK-20261026-05: an agent-chat demo that runs the real RubyLLM loop offline, a reusable demo setup, tests and guides.
- [x] WORK-20261026-06: importmap setup for the Stimulus controller, verified in a generated Rails host.
- [x] WORK-20261026-07: roadmap after 1.0, status and acceptance records.
- [x] WORK-20261026-08: browser suite retries elements that Chrome 153+ reports as unknown inspector errors (CI red on Chrome 155).

Branch `claude/laughing-pasteur-p18ora`. No version bump, tag, publication or provider call is authorized.

All six units are committed and pushed. Next: the owner reviews them and the roadmap's "Decisions for the owner", then decides on a 1.0.1 release.

## Owner-authorized 1.0.0 release (2026-10-26)

- [x] WORK-20261026-01: owner exception (DELTA-008), 1.0.0 metadata (`released: true`), release history, What's New and Upgrading for stable, final local checks, push and exact main CI/Docs.
- [x] WORK-20261026-02: annotated `v1.0.0`, OIDC publication, registry/checksum/Release and stable 1.0, `/next/`, `/v0/` HTTPS acceptance, delivery evidence.

The owner chose 1.0.0 over rc1 and waived conditions 5 and 6's independent review and formal disposition. Published 1.0.0 at 5ded407; see ../evidence/RELEASE_1_0_0.md. No next iteration, provider call or future release is automatically authorized.

## Owner-requested audit and 1.0 RC preparation (2026-10-21)

- [x] WORK-20261021-01: pre-flight record; focus moves only after a Turbo replacement (browser regression first).
- [x] WORK-20261021-02: malformed registrations fail with stable codes.
- [x] WORK-20261021-03: identifier encoding, plain-String normalization, digest envelope, race-path rejection event, frozen discovery Access.
- [x] WORK-20261021-04: Engine page stylesheet carries the host CSP nonce.
- [x] WORK-20261021-05: prerelease-safe GitHub Release and verified stable-docs behavior for an rc tag.
- [x] WORK-20261021-06: declared public contract, experimental adapter, MySQL exclusion, 0.1-0.4 upgrade coverage.
- [x] WORK-20261021-07: `1.0.0.rc1` candidate metadata (`released: false`), What's New in 1.0, Upgrading from 0.4, full local matrix and [readiness record](../evidence/RC1_READINESS.md).

## rc1 lifecycle decisions (owner-approved, 2026-10-21)

- [x] WORK-20261021-08: ADR 010, DELTA-007 and pre-flight record before implementation.
- [x] WORK-20261021-09: D3, delivery without an adapter raises `AGENT_NOT_CONFIGURED`.
- [x] WORK-20261021-10: D1, keyset paging for `purge_closed`.
- [x] WORK-20261021-11: D2, attested `reconcile_delivery`.
- [x] WORK-20261021-12: installed-host and upgrade evidence, full matrix, readiness update.

D4/D5 were decided on 2026-10-26; see the 1.0.0 release section above.

## Owner-authorized 0.4 delivery

- [x] WORK-20261020-01: attempt-fenced recovery, transaction guard and host-job/process-death checks.
- [x] WORK-20261020-02: metadata-only diagnostics and browser keyboard/focus/loading/mobile/retry coverage.
- [x] WORK-20261020-03: owner-approved DELTA-006, compatible replayed metadata and optional transient notice.
- [x] WORK-20261020-04: full local compatibility/PG/browser/upgrade/installed/isolated/audit/docs acceptance.
- [x] WORK-20261020-05: release metadata, candidate push, exact main/tag CI, annotated v0.4.0 and OIDC publication, registry/assets/hosted acceptance.
- [x] WORK-20261020-06: observed delivery evidence and living docs complete. The record commit is pushed and its own CI/Docs checked as the final handoff gate; results are reported in the final response.

Published0.4.0 at e93f8df; see ../evidence/RELEASE_0_4_0.md and V0_4_VALIDATION.md. Existing provider/MySQL/adoption/independent review/formal gaps remain open. ROADMAP.md retains the1.0 conditions; no next feature iteration, provider call or future release is automatically authorized. No new schema/dependency/queue/dashboard.
