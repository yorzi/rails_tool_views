# Acceptance matrix — v0 local evidence

Source: pinned 04_FEATURE_MVP_SPECS and SEC-01..18. LOCAL is not CI, PROVIDER, USER or BUSINESS proof. Read ../evidence/VALIDATION.md for exact commands and limits.

V0 evidence is retained as the original milestone record. The full suite now includes V1 regression coverage; see [V1 acceptance](08_V1_ACCEPTANCE.md) and [current validation](../evidence/V1_VALIDATION.md). No V1 evidence closes the external gates below.

| AC | Evidence | Local result / boundary |
|---|---|---|
| FR-01-AC-01 | registry_test.rb; privacy_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-01-AC-02 | registry_test.rb; privacy_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-01-AC-03 | registry_test.rb; privacy_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-02-AC-01 | rendering_test.rb; registry_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. A ViewComponent can also receive Surface context and post actions (ADR 004). |
| FR-02-AC-02 | rendering_test.rb; registry_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-03-AC-01 | adapter/ruby_llm_test.rb; privacy_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-03-AC-02 | adapter/ruby_llm_test.rb; privacy_test.rb | LOCAL_PASS; Real Chat acknowledgment and authorized HTML share an explicit reference; no model-text renderer. |
| FR-03-AC-03 | adapter/ruby_llm_test.rb; privacy_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-03-AC-04 | adapter/ruby_llm_test.rb; privacy_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-04-AC-01 | runtime_test.rb; durability_test.rb; rendering_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-04-AC-02 | runtime_test.rb; durability_test.rb; rendering_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-04-AC-03 | runtime_test.rb; durability_test.rb; rendering_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-05-AC-01 | runtime_test.rb; controller_test.rb; durability_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-05-AC-02 | runtime_test.rb; controller_test.rb; durability_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-05-AC-03 | runtime_test.rb; controller_test.rb; durability_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-05-AC-04 | runtime_test.rb; controller_test.rb; durability_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-06-AC-01 | continuation_test.rb; adapter/ruby_llm_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-06-AC-02 | continuation_test.rb; adapter/ruby_llm_test.rb | LOCAL_PASS; Actual RubyLLM ask/new-user-turn API; pending tool calls reject. No live provider. |
| FR-06-AC-03 | continuation_test.rb; adapter/ruby_llm_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-07-AC-01 | controller_test.rb; rendering_test.rb; manual browser evidence | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-07-AC-02 | controller_test.rb; rendering_test.rb; manual browser evidence | LOCAL_PASS; Ready/loading/empty/invalid/denied/conflict/pending/failed/completed tested by browser or integration fixtures. |
| FR-07-AC-03 | controller_test.rb; rendering_test.rb; manual browser evidence | LOCAL_PASS; 360px Space/Tab/Enter, native labels/legend, error-describedby and focus observed; no full screen-reader audit. |
| FR-07-AC-04 | controller_test.rb; rendering_test.rb; manual browser evidence | LOCAL_PASS; JSON/Turbo parity and bounded targets pass; ActionCable N/A, disabled. |
| FR-08-AC-01 | scripts/package_smoke.rb; README; release checklist | LOCAL_PASS; Offline positive/negative behavior covered. |
| FR-08-AC-02 | scripts/package_smoke.rb; README; release checklist | LOCAL_PASS; Mocked real Chat loop passes; live-provider script documented but NOT_RUN. |
| FR-08-AC-03 | scripts/package_smoke.rb; README; release checklist | LOCAL_PARTIAL / RELEASE_OPEN; Contribution/security/release documentation exists; license/disclosure/release approval remain pending. |
| NFR-01-AC-01 | registry_test.rb; rendering_test.rb; controller_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| NFR-02-AC-01 | durability_test.rb; runtime_test.rb; controller_test.rb | LOCAL_PASS; Offline positive/negative behavior covered. |
| NFR-02-AC-02 | durability_test.rb; runtime_test.rb; controller_test.rb | LOCAL_PASS; Fresh process and concurrent workers pass. Channels N/A while absent. |
| NFR-03-AC-01 | local Ruby/Rails matrix; .github/workflows/ci.yml | LOCAL_PARTIAL / RELEASE_OPEN; Three exact local combinations pass on SQLite and one on PostgreSQL 17.11 (../evidence/AUDIT_VALIDATION.md); MySQL NOT_RUN, but every index key is now asserted inside utf8mb4's 3072-byte limit (WORK-20261017-02); remote Linux CI is configured but NOT_RUN. |
| NFR-04-AC-01 | privacy_test.rb; offline network guard; package smoke | LOCAL_PASS; Offline positive/negative behavior covered. |
| NFR-05-AC-01 | privacy_test.rb; SECURITY.md; host projection/retention contract | LOCAL_PASS; No transcript/credentials/raw domain dump is persisted by core; accepted display fields require host projection. |
| NFR-06-AC-01 | manual browser evidence; rendering_test.rb | LOCAL_PASS; Desktop/360px no-overflow, restored choice and focus; assistive-technology audit still a release review. |

## Security coverage

| SEC | Executable evidence / applicability |
|---|---|
| SEC-01 | Registry unknown component/untrusted renderer/unknown props; no eval/constantize. |
| SEC-02 | Escaped script title in native Partial; ViewComponent safe render. |
| SEC-03 | Unknown action and missing policy reject before handler. |
| SEC-04 | Runtime/HTTP different actor or tenant returns unavailable with no props. |
| SEC-05 | Trusted host option allowlist rejects values even when model props offer them. |
| SEC-06 | Stale revision and independent concurrent workers produce conflict without overwrite. |
| SEC-07 | Action replay receipt, tool correlation and provider retry create once; concurrent same key effects once. |
| SEC-08 | Presentation keys isolate actor/tenant/adapter/context; chat scopes differ. |
| SEC-09 | Digest/missing component fails recoverably without deleting state. |
| SEC-10 | Size/depth/unknown-field/ref/schema tests; every nested value position must be typed, closed and item-bounded (registry_test, WORK-20261013-01); TCP blocked in tests. |
| SEC-11 | Provider callback failure, unchanged committed selection, explicit retry and active lease; failure reported to Rails.error with a metadata-only event. |
| SEC-12 | Metadata-only notifications, Engine-scoped request/SQL/inspect redaction with host parameters and columns left visible (privacy_test, ADR 003), snapshot projection and retention deletion. |
| SEC-13 | HTTP business_rules/tenant/policy-like extra fields rejected; host policy recomputed. Only Rails' inert `commit`/`button` submit names are tolerated (controller_test, ADR 004). |
| SEC-14 | Forged source and action not declared on registered component reject. |
| SEC-15 | Actor/tenant HTTP read/write denial. ActionCable subscription/broadcast N/A; no channel shipped. |
| SEC-16 | Client target body rejects; replacement target is authorized Surface only; browser ignores older revision. |
| SEC-17 | Identical JSON/Turbo committed state and replay; format does not branch mutation. |
| SEC-18 | SQLite and PostgreSQL 17.11 restored in new Ruby process; two separate concurrent workers; durable receipts; database rollback returned as retryable CONFLICT. |

## Evidence gates outside local v0

Gate V remains PARTIAL: actual upstream loader/catalog and package probes ran, and RailsToolViews controls pass, but no complete DSPy/A2UI runtime security comparison, neutral-core upstream extraction or measured extension comparator exists. SP-06 schema byte sizes are local measurements, not live model reliability/token benchmarks. SP-07 maintainer contact and external developer trials were not authorized/performed. Gate H2/R remains OPEN. No acceptance row turns those limits into a PASS.

## Identity upgrade — WORK-20261016-01

Supplemental TV-01/04/05, existing FR-01/02/05/07 and SEC-06/07/09/15: canonical namespace, compatibility requires/helpers, real pre-rename database replay, independent packaged-host install and original authorization/digest rejection checks. See ADR 005 and `docs/evidence/RENAME_VALIDATION.md`. This is local evidence; OddlyDock TV-02/03, remote CI and gem release remain unverified.

## Single identity — WORK-20261018-01

Supplemental TV-05 now takes its explicit-migration branch: a 0.2 host renames indexes and tables with one reversible migration, and saved Surfaces restore and replay under the new names (OddlyDock development database). `test/identity_test.rb` asserts the legacy constant, entrypoints, generator and helpers are absent and that every index name fits PostgreSQL's 63 bytes. Core suite on Rails 8.1 and 7.2, optional adapter, packaged install and docs examples pass. Ruby 4 and PostgreSQL were NOT RUN locally (see IDENTITY_V3_VALIDATION). ADR 006, DELTA-004.

## Documentation usability — WORK-20261016-03

FR-02/03/05/07/08 documentation now has executable tutorial blocks, core/optional-adapter checks, a generated API reference and linked guides. Local build/link/preview evidence in DOCS_VALIDATION; no external onboarding or hosted-access evidence is inferred.

## Demo presentation follow-up — WORK-20261016-04

README and reference host presentation refreshed. Existing action/persistence/validation/tenant boundaries remain covered by 83 tests / 665 assertions. Browser checks exercised all four workspaces with an isolated fixture database. This is local showcase evidence, not a new production or human-approval gate. See [validation](../evidence/DEMO_SHOWCASE_VALIDATION.md).

## Audit hardening — WORK-20261017-02

SEC-04, SEC-07, SEC-08, SEC-18 and NFR-02/03 gain executable coverage: the suite now asserts that every index key stays inside utf8mb4's 3072-byte limit (closing the MySQL `CREATE TABLE` failure recorded under NFR-03), that stored identifiers are byte-capped, and that a lookup only a non-binary collation could match is refused for a Surface, a correlation and an idempotency key. 88 tests / 702 assertions pass on SQLite and PostgreSQL 17.11. MySQL stays NOT_RUN: the fix is proven by column introspection and arithmetic, not a real MySQL migration. See [AUDIT_V2_VALIDATION.md](../evidence/AUDIT_V2_VALIDATION.md).

## First public release — WORK-20261018-02

FR-08/NFR-03 分发与文档：首次公开版本 0.1.0，MIT、自定义域名 GitHub Pages、私密安全报告及 GitHub OIDC 标签发布流程。三组本地核心套件各 89/723、适配器 7/45、打包主应用、文档与六份 lockfile 安全审计通过。Rails 7.2 样例更新到 7.2.3.2，并显式约束五个易被旧 Ruby 默认版本满足的运行时依赖。精确提交的远端验证、实际发布和 HTTPS 见 `../evidence/RELEASE_0_1_0.md`；先前 NOT_RUN 的历史行不替代本次证据，开放的 MySQL/provider/adoption/H2 等边界不变。

### Verified release delivery — WORK-20261018-04

FR-08/NFR-03 的精确发布证据：`v0.1.0` / `f2d4303` 的 [release run 39117821018](https://github.com/yorzi/rails_tool_views/actions/runs/39117821018) 全绿，三组 SQLite 与 PostgreSQL 各 89/723，adapter 7/45；包检查、lockfile/实际激活依赖审计、独立网络安装和 2,152 文档链接均通过。RubyGems 0.1.0 与 GitHub Release 附件/SHA256SUMS 一致。发布后的 Pages run 39118079958 全绿；稳定/next、API、llms、搜索、DNS 与强制 HTTPS 已验证。MIT、MFA/OIDC、私密安全报告属于已观察的配置/发布事实，不替代独立安全审核或正式产品门槛。完整证据见 RELEASE_0_1_0。

## Documentation ownership and proposed roadmap — WORK-20261018-05

FR-08 documentation: README now routes to canonical hosted tutorials/API; contribution/maintenance/roadmap material stays in the repository. Markdown links, 15-guide style check, executable examples and the stable/next build with 2,152 generated links pass. No runtime acceptance changes. ROADMAP's 0.2..1.0 exit conditions are proposals and cannot be counted as delivered functionality or completed baseline gates.

## 0.2 development foundation — WORK-20261018-06

FR-07/08 LOCAL_PASS: `bin/check-browser` Chrome 3/18，Partial/ViewComponent 保存刷新、移动端字段错误及纠正；截图保存在 ignored tmp/browser，CI 配置上传。`clean_install_smoke.rb --audit` 在空 GEM_HOME 外部 Bundler 完成完整 Rails host 行为与激活依赖审计；不再只加载入口。core 89/723、adapter 7/45、eager load、package/docs examples 通过。远程 CI、外部采用、provider 和完整辅助技术审核未运行。

## Partial generator — WORK-20261018-07

FR-01/02/08 LOCAL_PASS: 三文件生成器，64 字符 key，closed schema、双 policy deny、无 agent exposure，reload 多定义保留。非法名/越界 symlink/冲突（含 --force）先拒绝无部分写入。3/46 聚焦、全套 92/769 + eager load；实际 package host 默认拒绝、显式授权渲染/保存与生成 Minitest 1/2 PASS。docs lint 16 guides clean；最终构建/matrix 由 WORK-09 执行。

## Complete HTML correction — WORK-20261018-08

FR-07 LOCAL_PASS: HTML page/403 CSRF/404 scoped denial/409 conflict/422 escaped retained fields、safe reload、correction redirect 均有 HTTP assertions。JSON/Turbo 回归保留。core 97/835/eager load；Chrome 4/28，真实禁用 JS 的 390px 表单纠正和刷新 PASS。截图人工检查，screen-reader/物理设备/完整 a11y 未运行。最终 matrix/package/docs 留 WORK-09。

## Public 0.2 local acceptance — WORK-20261018-09

FR-01/02/07/08 LOCAL_PASS: generator 默认展示/动作拒绝（公开 dispatch 验证）、closed schemas、路径/冲突守卫、多文件 reload；完整 HTML 403/404/409/422、字段保留/escaping、纠正后安全跳转；嵌入/JSON/Turbo 回归保留。三个 Ruby/Rails SQLite 组合与 PostgreSQL 各 97/837/eager load；adapter 7/45；Chrome 4/28，禁用 JS/390px/实际键盘复查。冻结 artifact 的实际 host 在三个组合通过，独立 GEM_HOME full host + generated Minitest + activated audit PASS。七份锁审计、16-guide lint（两条预期版本警告）、build/2,210 links 通过。详见 ../evidence/V0_2_VALIDATION.md。

仅本地候选，未推送/未发布，remote CI NOT_RUN。无新 schema/migration/runtime dependency；不关闭 MySQL/provider/外部采用/独立安全/正式 H2/C/R。

## Public 0.2 delivery — WORK-20261018-11

FR-08/NFR-03 RELEASE_PASS: exact tag 3156fd3 CI and OIDC publication complete, RubyGems/Release/client checksum agreement, full isolated installed host and dependency audits PASS. FR-01/02/07 remote regressions: three Ruby/Rails and PostgreSQL each 97/837; adapter 7/45; Chrome 4/28. Hosted stable0.2/next Pages, new feature search/version navigation, 15 HTTPS entries, 17-guide lint and 2,450 generated links PASS. No migration/runtime dependency change. Exact run/hash details in ../evidence/RELEASE_0_2_0.md. Formal H2/C/R, MySQL/provider/adoption/independent security/full a11y remain open.

## WORK-20261019-01 — 生命周期本地验证

FR-04/05/06/07/08 LOCAL_PASS：close/abandon 专用授权、跨租户拒绝、关闭后旧回执/关联重放、新动作拒绝；pending/failed 显式放弃，delivering/持久 uncertain 保护。两个并行回调的过期租约测试证明旧回写不能移除保护，callback 在事务外。core 106/923 + eager load、实际 package host + generated Minitest 1/2 PASS；19 guides zero errors/two expected unreleased warnings。完整矩阵、迁移旧数据、清理、browser 留后续单元；未推送或运行远端 CI。

## WORK-20261019-02 — 保留清理本地验证

FR-04/05/06/07/08 LOCAL_PASS：默认 deny、严格 true policy、preview 零写入、cutoff/deadline/batches、跨 scope/锁后变更、stale restore 后 dispatch、未知/unfinished/uncertain 保护、删除故障事务回滚。core 114/988 + eager load、实际 package host 生命周期/preview/apply/410 + generated Minitest 1/2 PASS。Chrome 5/40，closed-preview 和 cleaned-business-log 截图检查；host Effect 保留。19 guides zero errors/two expected unreleased warnings。旧版本升级/完整 matrix 与 PG 并发由下一单元完成。

## WORK-20261019-03 — 0.3 本地候选验收

FR-04/05/06/07/08 LOCAL_PASS：三个 Ruby/Rails SQLite 组合各 114/988/eager load；PostgreSQL 116/1000（真实双 cleaner 和 action/close 锁竞争）；adapter 7/45。真实 v0.2 runtime 的五组持久数据在三个组合迁移/replay/correlation/backfill/rollback/purge 保留业务验证通过；三个 installed host 与 generated Minitest 1/2，空 GEM_HOME network/full host/activated audit PASS。Chrome 5/40（生命周期原生无 JS），core/adapter guide snippets PASS；19 guides zero errors、两条预期 unreleased warning，stable/next build/2,571 links PASS。七份 locks audit clean。35-file candidate package gate PASS；formal gate 因 released:false 正确拒绝。详见 ../evidence/V0_3_VALIDATION.md，原始失败/修复与证据边界不隐藏。远端 CI/发布、provider/MySQL/adoption/独立审核/正式 gates 未完成。

## WORK-20261019-05 — 0.3 verified public delivery

FR-08/NFR-03 RELEASE_PASS：immutable v0.3.0→d12996e，main CI39229304949/Docs39229304982，tag CI39229612275/Release39229612284全绿。精确tag三组114/988、PG116/1000、adapter7/45、Chrome5/40，真实0.2升级/包/isolated安装/审计、2,692文档链接通过。registry API/direct/client/Release/SHA256SUMS均为01e004ba5deb2cba23d175a3d8110d1ed3cbbcc6c128cc9b735c0f380aed76a3；35files与本地一致，normalized gemspec契约相同。Pages39230070227全绿，stable0.3/next、16 HTTPS/搜索/版本切换/API/migration docs/MFA/OIDC observed PASS。详见../evidence/RELEASE_0_3_0.md。此记录自己的post-push CI在提交后检查，不提前声称。formal/security/MySQL/provider/adoption/full a11y gaps保持。

## WORK-20261020-01 — 0.4 recovery local unit

FR-05/06/07、SEC-04/06/11/18 LOCAL_PASS：stale success/failure 不覆盖新 attempt，late failure 不降级 completed 或发 false event；外层事务拒绝 delivery。host Active Job 重新解析 active staff/scope，独立 boot 恢复 pending，真实 process exit(73) 在 host effect/receipt commit 后恢复同一 key、无第二次 reply。原保护仍阻止 uncertain lifecycle。core122/1057/eager load、实际 installed-gem host/generated1/2 PASS；20-guide lint零错误/两条预期候选警告。PG/matrix/完整browser与最终包/upgrade由后续单元覆盖；无远端 CI/发布。

## WORK-20261020-02 — diagnostics and browser feedback

SEC-11/18、FR-07 LOCAL_PASS：ordinary handled-error log does not copy host exception sentinel; Rails.error retains exception behind host controls. privacy8/67, core123/1063/eager load。Chrome6/61 covers keyboard activation, busy/disabled loading, validation error focus, post-replacement status focus, mobile failed delivery/explicit retry/refresh, exactly one local reply/receipt. Three screenshots manually checked. Existing catalog documented with no payload/catalog change; replay/notice decisions pending.21-guide lint/build/2,822links PASS(two expected unreleased warnings)。Full a11y/screen reader/device testing NOT_RUN.

## WORK-20261020-03 — approved compatibility implementation

FR-05/07、SEC-04/06/11/18 LOCAL_PASS：action.executed adds replayed boolean under DELTA-006; exact receipt stays deterministic and metadata excludes notice. notice≤500bytes escaped/plain even SafeBuffer, invalid feedback rolls back host effects, state/snapshot independent, JSON/Turbo and exact scope-bound HTML flash once. feedback6/65; core129/1129/eager load, Chrome8/77(Turbo and JS-disabled refresh, existing message compatibility) PASS. Database rollback sends existing code-only action.conflict, failing regression reproduced/fixed.22 guides/build/2,897links PASS. Final matrix/package/upgrade/PG/isolated audit acceptance is WORK-04, not yet claimed.

## WORK-20261020-04 — 0.4 full local acceptance

FR-05/06/07/08、SEC-04/06/11/18 LOCAL_PASS：三个Ruby/Rails SQLite各129/1129/eager load，PG17.11独立DB132/1145（真实双claim/旧callback/cleaner/action-close），adapter7/45，Chrome8/77。真实0.2/0.3runtime→当前代码在三组合PASS，包括旧closed/purged/correlation/replay/业务记录保留；三组actual gem host/generated1/2与空GEM_HOME full host/activated audit PASS。最终35-file SHA58fd80ccd37505015fada90c10b561e24167e30b391ada153eaef60a162ce86a。七份locks无已知漏洞（刷新fa229525），22-guide lint/build/2,897links与internal exclusion PASS；formal gate因released:false正确拒绝。详见V0_4_VALIDATION。无新schema/runtime依赖；未推送/未跑remote CI/未发布，不关闭provider/MySQL/adoption/独立安全/full a11y/正式gates。

## WORK-20261020-06 — 0.4 verified public delivery

FR-05/06/07/08, NFR-03 RELEASE_PASS: immutable v0.4.0→e93f8df, mainCI39360489574/Docs39360489799, tagCI39360617577/Release39360617626 all PASS. Exact-tag three SQLite combinations129/1129, PG132/1145, adapter7/45, Chrome8/77; actual0.2/0.3 upgrade, package/generated1/2, isolated full host/audits/docs3102links PASS. Registry API/direct/client/Release/SHA256SUMS agree at7efc0b470a60aec8526cb110066ae308aace2d9793c620a4c3e858b561d3f627; all35 files match preparation. Downloaded artifact reinstalled/activated audit PASS. Pages39360929392 and18HTTPS entries stable0.4/next, search/version navigation PASS. Details ../evidence/RELEASE_0_4_0.md. No new migration/dependency; drain old callbacks, host dedup and uncertainty remain. Formal/provider/MySQL/external adoption/independent review/full a11y not closed.

## WORK-20261021-01..07 — 1.0.0.rc1 local candidate

FR-01/02/04/05/07/08、SEC-04/06/18、NFR-03 LOCAL_PASS on the rc1 candidate: Ruby3.3.5/Rails8.1.4, 3.3.5/7.2, 4.0.2/8.1.4 SQLite each 134/1162 with eager load; PG17.11 unique temporary DB 137/1178 (dropped); adapter 7/45; Chrome 9/81 (focus only after replacement). Real 0.1.0/0.2.0/0.3.0/0.4.0 runtime upgrades, installed-gem host/generated scaffold, empty GEM_HOME activated audit and seven-lock bundle-audit PASS. 35-file candidate gate PASS, local SHA9bba50bd3a38136ef351fecfc1ba0a1526aa42e257278b53918a6c738b802ed8; formal gate correctly refuses released:false. Docs stable0.4/next, 3254 links, 24 guides 0 errors. Remote CI, provider, MySQL, external trials, independent review and formal gates NOT_RUN. See ../evidence/RC1_READINESS.md.

## WORK-20261021-08..12 — rc1 lifecycle decisions

FR-04/05/06, NFR-05, SEC-04/06/18 LOCAL_PASS on the final candidate: three SQLite combinations 144/1254 with eager load; PG17.11 temporary DB 148/1274 (reconcile-versus-reclaim race; dropped); adapter 7/45; Chrome 9/81. Installed-gem host covers Partial and ViewComponent, missing-adapter delivery, takeover reconciliation from its own receipt and paged cleanup; empty GEM_HOME runs the Partial path with activated audit. Real 0.1.0..0.4.0 data upgrades and its protected histories reconcile and clean up. Mutation checks on lease guard, policy, idempotency, uncertainty clear and row locks all fail their tests. Docs 3261 links, 24 guides 0 errors; the reconciliation job example executed verbatim. External trials, independent review, formal gates and remote CI NOT_RUN. See ../evidence/RC1_READINESS.md.

## WORK-20261026-01..02 — 1.0.0 verified public delivery

FR-04/05/06/07/08, NFR-03/05 RELEASE_PASS: immutable v1.0.0→5ded407; main CI 40255325539/Docs 40255325572, tag CI 40255472016, Release 40255472062 (8 jobs), Pages 40255852479 all PASS. Exact-tag three SQLite combinations 144/1254, PG 148/1274, adapter 7/45, Chrome 9/81; installed host both renderers, upgrades from real 0.1.0..0.4.0, seven lockfile audits and activated audit clean at 03da937a, docs 5119 links. Published SHA c71a31c8… matches API/download/asset/SHA256SUMS; 35 files identical to the tested build; empty GEM_HOME registry install loads. Stable 1.0, `/next/`, `/v0/` HTTPS PASS. Condition 5 and condition 6's independent review/formal disposition: NOT_MET, waived by DELTA-008. See ../evidence/RELEASE_1_0_0.md.

## WORK-20261026-03..07 — post-1.0 audit (unreleased, branch claude/laughing-pasteur-p18ora)

FR-02/03/04/06/07, 1.0 conditions 2 and 4 LOCAL_PASS on Ruby 3.3.6 / Rails 8.1.4 SQLite: core 144/1254 with eager load (core and adapter bundles), adapter 12/83 including five demo agent-chat integration tests (three mutations caught), docs examples core/adapter, package smoke, real 0.1.0..0.4.0 upgrades, versioned docs build 5123 links. RubyLLM adapter: real 1.16.0 now refuses to load (before: tool refused at runtime, 0 Surfaces); 2.0.0/2.1.0/2.1.1 present a Surface; adapter suite 7/45 on each. Chromium: agent chat present/act/continue/reload, real-clock cleanup after the one-minute demo deadline, generated Rails 8.1 importmap host attaches the controller and saves via Turbo Stream (control without pin fails to resolve). Selenium 9/81 in 2 of 4 runs; the intermittent Chrome 153 inspector error also occurs on base f741646 (3/3 runs). Ruby 4, Rails 7.2, PostgreSQL, remote CI, live provider: NOT_RUN for this work.

## WORK-20261026-08 — browser suite on Chrome 153+

Branch CI run 40325055783 failed only its browser job on Chrome 155 with chromedriver's "Node with given id does not belong to the document" UnknownError inside Capybara's visibility check. Mapping that error to StaleElementReferenceError in test/browser_test_helper.rb restores Capybara's retry: local full suite 5/5 runs at 9/81 (before: base f741646 0/3, branch 2/4). Test-only change.

## WORK-20261028-01..02 — 1.0.1 candidate (local, unpublished)

FR-02/04/06/07, NFR-03/05 LOCAL_PASS on the uncommitted 1.0.1 tree, which is the WORK-20261028-02 commit apart from its records: Ruby 3.3.5 / Rails 8.1.4 SQLite core 144/1254 with eager load; Rails 7.2 144/1254; Ruby 4.0.9 144/1254; adapter on RubyLLM 2.1.0 12/83 with eager load and on 2.0.0 12/83; docs examples core and adapter; package smoke; upgrades from real 0.1.0, 0.2.0, 0.3.0, 0.4.0 and 1.0.0 to 1.0.1; bundle-audit (updated DB) clean on Gemfile.lock, seven gemfiles locks and docs; `rake build` and `verify_release.rb` RELEASE_PACKAGE_PASS (35 files, `released: true`); clean install from RubyGems with activated-dependency audit PASS; versioned docs build with 5127 links and 0 broken; Chrome 9/81. PostgreSQL, remote CI, the tag workflow and hosted docs: NOT_RUN (no local PostgreSQL; push and tag not yet authorized).

## WORK-20261028-03 — 1.0.1 verified public delivery

FR-02/04/06/07, NFR-03/05 RELEASE_PASS: immutable v1.0.1→7f50284; main CI 40615340900 (seven jobs incl. PostgreSQL, browser, adapter on RubyLLM 2.1.0 and 2.0.0)/Docs 40615340842, tag CI 40615530643, Release 40615530715 (nine jobs), Pages 40615978017 all PASS. Published SHA b35d7926… matches API/download/asset/SHA256SUMS; 35 files identical to a local build of 7f50284; empty GEM_HOME registry install (57 gems) loads 1.0.1 without ruby_llm. Stable 1.0.1, `/next/`, `/v0/` HTTPS PASS, 19 entries 200, internal paths 404. Condition 5 and condition 6's independent review/formal disposition: still NOT_MET, waived by DELTA-008. See ../evidence/RELEASE_1_0_1.md.

## WORK-20261030-01 — installer keeps an existing mount

FR-01 installation LOCAL_PASS on Ruby 3.3.5 / Rails 8.1.4 SQLite: core 148/1268 with eager load, including `test/install_generator_test.rb` (4/14). The consumer's duplicate-mount failure (rails_ai_admin DEP-006) no longer occurs for a custom path. Process-wide configuration (DEP-001) is a documented constraint, not a defect; no runtime change.

## WORK-20261030-02 — 1.0.2 candidate (local)

FR-01/02/04/06/07, NFR-03/05 LOCAL_PASS on the uncommitted 1.0.2 tree, which is the WORK-20261030-02 commit apart from its records: Ruby 3.3.5 / Rails 8.1.4 SQLite core 148/1268 with eager load; Rails 7.2 148/1268; Ruby 4.0.9 148/1268; adapter on RubyLLM 2.1.0 12/83 and on 2.0.0 12/83; docs examples core and adapter; package smoke; upgrades from real 0.1.0, 0.2.0, 0.3.0, 0.4.0, 1.0.0 and 1.0.1 to 1.0.2; bundle-audit (updated DB) clean on Gemfile.lock, seven gemfiles locks and docs; `rake build` and `verify_release.rb` RELEASE_PACKAGE_PASS (35 files, `released: true`); clean install from RubyGems with activated-dependency audit PASS; versioned docs build with 5137 links and 0 broken; Chrome 9/81. PostgreSQL, remote CI, the tag workflow and hosted docs: NOT_RUN locally (no local PostgreSQL); they run on the exact candidate in WORK-20261030-03.

## WORK-20261030-03 — 1.0.2 verified public delivery

FR-01/02/04/06/07, NFR-03/05 RELEASE_PASS: immutable v1.0.2→1964ed5; main CI 40977195850 (seven jobs incl. PostgreSQL, browser, adapter on RubyLLM 2.1.0 and 2.0.0)/Docs 40977195868, tag CI 40977410022, Release 40977410069 (nine jobs), Pages 40978013823 all PASS. Published SHA 3d169601… matches API/download/asset/SHA256SUMS; 35 files identical to the local candidate build; empty GEM_HOME registry install (57 gems) loads 1.0.2 and its installer without ruby_llm. Stable 1.0.2, `/next/`, `/v0/` HTTPS PASS, 20 entries 200, internal paths 404. Condition 5 and condition 6's independent review/formal disposition: still NOT_MET, waived by DELTA-008. See ../evidence/RELEASE_1_0_2.md.

## WORK-20261030-04 — installer test isolation

Test-only. Record-commit CI 40978385564 failed Ruby 4.0 and PostgreSQL on seed order caused by the new installer test. LOCAL_PASS after the fix: core 148/1268 on ten seeds including both CI seeds; Rails 7.2 and Ruby 4.0.9 on seed 10767. Remote CI result for this commit is reported in the session handoff.

## WORK-20261111-01 — independent host configuration and esbuild

FR-08 / NFR-03 LOCAL_PASS for these integration paths. The independent host suite passes on Rails 7.2.3.2, 8.1.4 and 8.1.4.1. It checks both controller errors in eager and lazy hosts and checks eager boot with an explicit HTML parent. Core on Rails 8.1.4 passes 151 tests and 1,304 assertions with eager load. The packaged-host smoke, docs examples, lint and versioned site build pass. A disposable esbuild 0.28.2 build resolves the alias from the locally installed gem and registers the resulting subclass with Stimulus 3.2.2. Remote CI and browser interaction were not checked in this work unit.

## WORK-20261203-01 — offline 1.1.0 candidate

FR-02/03/04/05/06/07/08 LOCAL_PASS for the generated persisted-chat host, both renderers, scoped confirmation, role and tenant boundaries, repeated/concurrent delivery, installed-gem restart, new worker option and upgrade history. OpenAI and Anthropic transports were scripted. Advisory audit remains blocked on the Rails 7.2 compatibility lock. See [candidate validation](../evidence/V1_1_CANDIDATE.md) for per-lane results and release limits.

## WORK-20261214-01 — dependency and release verification

FR-08 / NFR-03 LOCAL_PASS on the refreshed [1.1.0 candidate](../evidence/V1_1_CANDIDATE.md). All nine current locks and the installed dependency set passed advisory checks. CI now covers 8.0.5.2 and 8.1.4.1. The historical 7.2 result is functional evidence only. FR-06 and FR-07 passed with both scripted provider protocols on both SDK versions. Live providers, remote CI and publication remain unverified.

## WORK-20261214-04..07 — branch review, worker delivery and demo E2E

FR-06/07 LOCAL_PASS for delivery split across processes: an action through the mounted controller without an adapter, delivery in a separate process, no duplicate on a second run, and no retry control that the web process cannot honor. FR-04/05/08 LOCAL_PASS for the standalone host: earlier confirmed replies stay reachable, one changed contract affects one card, field errors are associated with their input, and the real launchers pass a browser test through pending, delivered, failed, retried and restarted states. NFR-03 LOCAL_PASS on the [full matrix](../evidence/V1_1_CANDIDATE.md). Transports were scripted. Live providers, assistive-technology review and publication remain unverified.

## WORK-20261214-08 — 1.1.0 release metadata (local)

FR-08 / NFR-03 LOCAL_PASS on the release tree: Ruby 3.3.5 / Rails 8.1.4.1 core 154/1337 with eager load, package smoke, upgrades from all seven published versions, docs examples, `verify_release.rb` RELEASE_PACKAGE_PASS (35 files), advisory checks on nine locks, clean install with activated-dependency audit, versioned docs build with 5,222 links and none broken. The other lanes carry over from `5e1ced0` ([remote run 49260973167](https://github.com/yorzi/rails_tool_views/actions/runs/49260973167), nine jobs) and run again on this commit before the tag. Live provider trials: NOT_RUN.

## WORK-20261214-09 — 1.1.0 verified public delivery

FR-06/07/08, NFR-03/05 RELEASE_PASS: immutable v1.1.0→58960b1. Main CI 49262487884 (nine jobs), Docs 49262487962, tag CI 49262887479, Release 49262887594 and Pages 49263517557 all PASS. Published SHA d5322f73… matches API, download, asset and SHA256SUMS, with 35 files identical to the tag. An empty GEM_HOME registry install (57 gems) loads 1.1.0 and its installer without ruby_llm. Stable 1.1.0, `/next/` and `/v0/`: 22 HTTPS entries 200, internal paths 404. Live provider trials NOT_RUN by owner decision. DELTA-008 conditions stay NOT_MET. See ../evidence/RELEASE_1_1_0.md.
