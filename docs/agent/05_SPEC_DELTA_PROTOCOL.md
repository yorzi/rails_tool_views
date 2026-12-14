# Spec Delta Protocol

Distinguish IMPLEMENTATION_BUG (repair code), INTENTIONAL_DELTA (record temporary implementation boundary), and PRODUCT_INTENT_CHANGE (owner revises intended product). Never edit the external baseline to hide a mismatch.

## DELTA-001 — local build from a REVIEW reference

Opened 2026-10-10; INTENTIONAL_DELTA; owner Andy Wang. The reference requires formal H2/C/R before independent public handoff. The current user explicitly authorized building v0 in this local workspace. Proceeded with reversible local implementation; no formal approval signature, public repository, license grant, push or publication was fabricated. Status: ACCEPTED_TEMPORARY for local development. Formal release/handoff needs separate owner action. Scope and security acceptance remain the pinned product contract.

Keyword registration, ViewComponent props kwargs and JSON/Turbo-only transport are reversible technical choices recorded in ADR 001. Conditional broadcasting acceptance is N/A because no channel is enabled. Remote CI, upstream runtime comparison and external trials stay open evidence gates rather than being relabeled PASS.

## DELTA-002 — owner-authorized V1 before manual inspection

2026-10-10; INTENTIONAL_DELTA; ACCEPTED_TEMPORARY for local development. Andy explicitly approved proceeding to V1 and will inspect after completion. Promote pinned P1 UC-02..05 and Demo B/C into local executable scope without fabricating external adoption, release viability or formal gate signatures. Ticket/customer/artifact data and services live in the reference host, not built-in gem business models. Customer sending is demonstrated by a local durable outbox only; no external contact.

## Audit 2026-10-13 — no new delta

WORK-20261013-01 repaired two IMPLEMENTATION_BUGs against the pinned contract: nested schemas that were not closed (SEC-10, FR-01-AC-02) and native forms for zero-argument actions (FR-05-AC-01). Redaction scope, failure reporting and overridable wording are reversible technical choices recorded in ADR 003; form helpers, ViewComponent context, host controller choice and PostgreSQL support are recorded in ADR 004 and stay inside FR-02/05/07/08 and NFR-03. Product intent, DELTA-001 and DELTA-002 are unchanged.

## DELTA-003 — owner-authorized RailsToolViews identity

2026-10-16; PRODUCT_INTENT_CHANGE; approved by the owner's explicit request in this chat. WORK-20261016-01 / ADR 005 adopts `rails_tool_views` / `RailsToolViews`, retaining legacy API and persisted identifiers. Supplemental source: OddlyNiche c100a73d80b92de2246901922caa2b7bd819d889 naming contract. No external Specs rewrite or fabricated H2 approval. Commit and push are authorized; owner subsequently specified `yorzi/rails_tool_views`, private, now created as origin. Gem publication and OddlyDock integration are not included.

## DELTA-004 — single public identity before release

2026-10-18; PRODUCT_INTENT_CHANGE; approved by the owner in this session ("Full single identity"). WORK-20261018-01 / ADR 006 removes the `ToolViews` compatibility layer that DELTA-003 retained and renames the `tool_views_*` persisted and wire identifiers to `rails_tool_views_*`. The naming supplement (OddlyNiche c100a73, supporting/07, TV-05) allowed either reading old records or an explicit migration; this delta takes the explicit-migration branch, documented in the Upgrading guide and exercised on OddlyDock's development database. Component keys, versions, digests, Surface IDs and replay semantics are unchanged. The pinned Specs are not edited from here; OddlyNiche records the matching decision separately.

## DELTA-005 — owner-authorized first publication

2026-10-18; INTENTIONAL_DELTA; accepted by the owner's explicit request to publish `0.1.0` with GitHub Pages and DNS. Andy separately confirms MIT, GitHub private vulnerability reporting, the public repository and `rails-tool-views.wangyaodi.com`. WORK-20261018-02 packages the existing implementation and removes historical publication blocks. No runtime/API/schema change and no external Specs edit. Formal H2/C/R, independent security review, live provider/MySQL qualification and external adoption remain open; release authorization is not evidence that these gates passed. Internal `0.2` and `0.3` versions were unpublished development candidates; public versioning begins at 0.1.0.

## 2026-10-18 — public 0.2 release authorization

Owner explicitly authorizes pushing the completed 0.2 candidate, checking remote CI, then publishing 0.2.0. This extends DELTA-005's publication authorization to the bounded implementation in WORK-06..09; no product/API/schema intent changes. Formal/security/provider/MySQL/adoption evidence limits remain open. External Specs are unchanged. WORK-10/11 records preparation and observed delivery separately.

## 2026-10-19 — 0.3 execution alignment

Andy explicitly authorizes continued 0.3 development and tests. FR-04/05/06/07/08 host-controlled retention is implemented through explicit lifecycle and opt-in scoped cleanup; no automatic deletion, domain ownership, transcript write or notification catalog change. ADR 008 records implementation decisions and uncertainty protection. 59 copied Specs files match pinned 0ea28b1 exactly. No external Specs edit or new product-intent delta; recovery/telemetry, formal gates and publication remain separate.

## 2026-10-19 — public 0.3 release authorization

Andy explicitly authorizes publication and related documentation/commits after local candidate acceptance. Candidate push/remote CI/tag/OIDC/Release/Pages verification is in scope. No new product-intent/API/schema/dependency change is added to the accepted candidate. Original 59 Specs remain pinned and equal; previous local-only authorization is superseded for this release.

## DELTA-006 — owner-approved 0.4 notification metadata and additive feedback

2026-10-20; PRODUCT_INTENT_CHANGE (notification contract supplement), approved by Andy's explicit replies in this chat. Preserve action.executed.rails_tool_views and add replayed:false for a new execution / true for an exact authorized receipt replay. No new event name or payload data. Keep existing state["message"] persistence; add explicit Transition.notice as action-response feedback, absent on refreshed Surface snapshots. Durable action receipts retain that response field so exact retries remain deterministic; HTML flash is scoped to Surface/actor/tenant and shown once. This is presentation transience, not a secret/erasure guarantee. No business-state migration or external Specs edit. WORK-20261020-03 records implementation and compatibility tests; acceptance follows separately.

## 2026-10-20 — public 0.4 release authorization

Andy explicitly authorizes remote CI, release acceptance, documentation and publication after local completion. Extend the existing publication authorization to WORK-20261020-05..06; no additional runtime/API/schema/dependency intent is introduced. DELTA-006 remains the approved notification supplement. All 59 copied Specs still match pinned 0ea28b1; external files are unchanged. Prior local-only limits are superseded for this release, without claiming formal/provider/MySQL/adoption/independent review completion.

## DELTA-007 — owner-approved rc1 lifecycle contract supplement

2026-10-21; PRODUCT_INTENT_CHANGE (public contract supplement), approved by Andy's explicit request to resolve D1..D3 with the best design before rc1 freezes the contract. Within FR-04/05/06 and NFR-05: add keyset paging to `purge_closed` (`after:`, `next_after`); add host-attested `reconcile_delivery` with a default-deny `reconciliation_policy`, `DELIVERY_ACTIVE`, `RECONCILIATION_CONFLICT`, `INVALID_RECONCILIATION` and the metadata-only `agent_reconciled` event; and make delivery without an adapter raise `AGENT_NOT_CONFIGURED` instead of terminally skipping committed work. Dispatch without an adapter still records `skipped` (FR-06-AC-03). Uncertainty still blocks lifecycle changes until reconciled; nothing is inferred from age. ADR 010 records the design. No schema, dependency or external Specs change.

## DELTA-008 — owner exception: 1.0.0 without conditions 5 and 6

2026-10-26; RELEASE_GATE_EXCEPTION, approved by Andy's explicit choice in this chat of "1.0.0 stable + exception" over `1.0.0.rc1` or holding the release. ROADMAP conditions 1 to 4 are met as RC1_READINESS records them (condition 2 on an engineering host, condition 3 locally, with exact remote CI required before the tag). Condition 5 (external setup trials, bespoke comparison, two weeks of non-dummy use) and condition 6's independent security review and formal baseline-gate disposition remain NOT_MET and are waived for 1.0.0 only. Advisories, licenses, private reporting, candidate CI, registry checksums and stable/next HTTPS from condition 6 still gate publication. No runtime, API, schema or dependency intent changes; the external pinned Specs are unchanged. Adoption and independent-review findings after 1.0.0 are handled as 1.x fixes or, if they require a contract change, a planned major.

## DELTA-009 — 1.1 opt-in worker delivery

Andy delegated the 1.1 design decisions on 2026-12-03. FR-06-AC-03 retains its default skipped outcome for a host without an adapter. A host can now explicitly request a pending interaction on a web tier that delegates delivery to a configured worker. The existing delivery, recovery, lease and reconciliation contracts apply. The pinned baseline and engine schema are unchanged.
