# Gen 29 — Unified Cognition & Learning: 70-Minute Implementation Sprint

**Status:** Scoped implementation, deep review and exact-head Godot 4.8 regression complete; fresh Android debug APK build and independent artifact verification pending.  
**Duration:** 70 minutes (focused, evidence-led; a timebox, not permission to waive hard gates).  
**Engine:** Godot 4.8, GL Compatibility, Android-first.  
**Base:** Gen28 PR #35 head `167f053cced8540959ad733132ad854500d05940`.  
**Implementation branch:** `feature/gen29-unified-cognition-learning`.  
**Owner-facing objective:** Make Frank's existing cognition, memory, evidence, goal selection and Gen28 action outcomes operate as one traceable, evidence-aware decision cycle.

## Readiness and dependency gate

The Gen28 feature and APK evidence remain the accepted technical baseline: 100/100 was awarded on application source `8e34fd4ea48f3c1b837f61631615d1b2f798f645`, and its independently verified debug APK is documented in the Gen28 handoff.

A later documentation-only head validation, run [53298823193](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53298823193), failed in the inherited `tests/smoke_test.gd:359` food-survival assertion. Its log shows Frank still in `seek_food`, hunger 24.24, a valid fruit target 2.10 m away, `nav_finished=true`, zero horizontal velocity, and a bounded re-path attempt. This is a demonstrated Gen28 navigation/smoke reliability issue on unchanged application code, not a Gen29 cognition failure.

**Implementation start gate (cleared):** Fresh Gen28 validation run [53299560517](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53299560517) passed all inherited smoke/regression steps on Gen29 preparation head `f97fb1ed92ba4cc9ec3d37e1b899c0826f6dc514`. The earlier failed run remains documented as a real issue; it was not waived or its assertion weakened. Gen29 implementation proceeds on its dependent branch and does not merge or alter PR #35.

## Current architecture audit

Inspected on the Gen28 branch:

- `scripts/frank_cognitive_core.gd` (519 lines): bounded knowledge (64), experiences (32), working memory (8), causal rules (48), plans (8), dialogue turns (16), vocabulary (64), action scoring, evidence retrieval and save/restore already exist.
- `scripts/autonomous_resident.gd` (1,461 lines): world observation, survival/curiosity goal selection, action execution, Gen28 canonical action records and terminal results, player communication, memory and persistence integration already exist.
- `scripts/frank_prompt_context.gd` (86 lines): provider context is copied/sanitised and capped at 1,800 characters; query-relevant evidence is already included.
- `scripts/frank_language_understanding.gd` (98 lines): deterministic intent/topic parsing exists.
- `scripts/gen26_world_persistence.gd`: the authoritative world snapshot already captures `cognition.save_state()`; do not create a competing save system.
- Existing regressions: Gen17 cognition, Gen22 intelligence/causal learning/plans, Gen25 grounded retrieval/provider context, Gen28 action lifecycle and the 39-case supported-action outcome matrix.

### Demonstrated integration gaps to address

1. Decision responsibilities are distributed across `_scan_world()`, `_choose_goal()`, direct resident state transitions, the cognitive core and dialogue handlers. There is no single inspectable decision-cycle trace linking one context snapshot to retrieved evidence, ranked candidates, selected action, Gen28 action ID, verified result and learning update.
2. The resident calls `record_experience()` manually at selected success/failure sites. It is not uniformly driven by the canonical Gen28 terminal action record; some terminal outcomes have no corresponding experience update, while direct call ordering varies. Gen29 should make the terminal action record the single outcome-learning input.
3. `record_experience()` has no action-ID idempotency guard. Repeated delivery/replay of the same terminal event could double-count learning.
4. Existing `select_action()` scores learned success/failure totals, but repeated failures do not yet have a clearly tested bounded same-context cooldown/replanning rule.
5. `retrieve_relevant_evidence()` has a default limit of six but does not enforce the declared global maximum when a caller asks for more; tie ordering is not explicitly deterministic.
6. Knowledge records carry a free-form source/confidence/status, but the decision cycle needs explicit distinctions between direct observation, inference, hypothesis, teaching and world-confirmed outcome. Dialogue/provider text must not be promoted to confirmed fact.
7. Existing prompt context is read-only and bounded; preserve that contract. Provider output may enrich wording only after the current evidence gate; it must never dispatch actions, mutate the world or write confirmed knowledge.

## 70-minute execution schedule

| Sprint time | Work | Exit evidence |
|---|---|---|
| 0–7 min | Confirm Gen28 start gate is green; inspect current branch/head, relevant diffs, cognitive/action call sites, existing tests, persistence schema and workflow triggers. | Exact base SHA; no duplicate cognitive subsystem; baseline workflow result recorded. |
| 7–13 min | Lock the decision-cycle contract and highest-risk cases: false success, duplicate outcome, provider-originated claim, stale context and repeated failure. | Small typed/dictionary contract with stable cycle/action identity, provenance and explicit terminal outcomes. |
| 13–35 min | Implement one integrated vertical slice using the existing cognitive core: capture current needs/observations; retrieve bounded evidence; rank only supported candidates; validate and dispatch through resident-owned action APIs; consume the canonical Gen28 terminal action record; update experience/reliability exactly once; emit a bounded trace. | Real resident path demonstrates observe → retrieve → score/select → validate → execute → verify → learn. Physics, interaction and save ownership remain with existing systems. |
| 35–47 min | Add focused deterministic tests for outcome idempotency, provenance, failure suppression/replanning, retrieval bounds/order, provider isolation and persistence. | New Gen29 test suite passes; tests assert real state/evidence, not just method presence. |
| 47–57 min | Deep review the full diff; audit every success/failure/interruption/cancellation path and every fact-write/provider path; rerun affected Gen17/22/25/28 and Gen26 persistence tests. Fix critical findings and rerun affected tests. | No false success memory, no duplicate learning, no unverified fact promotion, no provider bypass, no save regression. |
| 57–70 min | Freeze the final source commit; run exact-head full Godot validation and Gen29 Android debug APK workflow; independently verify source SHA, package/version, min/target SDK, both ABIs, signature type, model digest, APK checksum and artifact digest. | Passing exact-head workflows and APK evidence tied to the same final source SHA. If CI/artifact work exceeds the timebox, keep the sprint open and continue; do not award unverified points. |

## Implementation contract

### Decision-cycle record

Create one bounded, serialisable decision-cycle record/history entry containing:

- stable cycle ID and timestamp/clock source;
- compact current-state/need snapshot;
- selected observation/evidence IDs with source, evidence type, confidence and relevance;
- supported candidate actions and their score components/reasons;
- selected action family and the resident's canonical Gen28 `action_id`;
- validation/dispatch status;
- terminal result and reason from the authoritative action record;
- whether the learning update was applied (idempotency key).

Keep the trace bounded (maximum 24 recent cycles, or reuse the existing decision-history cap). Do not store whole scene nodes, live object references, provider objects or unbounded prompt text.

### Ownership boundaries

- Cognitive core: context ranking, evidence retrieval, candidate scoring, cycle trace and outcome learning.
- Resident/action layer: authoritative observations, physical affordance/precondition validation, action dispatch, world mutation and verified terminal outcome.
- Persistence layer: existing Gen26 snapshot remains the authoritative world/cognition save contract.
- Language provider: read-only bounded context in; optional grounded wording out. No action execution or fact-write authority.

### Evidence and learning rules

- Explicitly classify `observation`, `inference`, `hypothesis`, `teaching`, `dialogue_memory` and `confirmed_outcome` (or equivalent stable enums).
- A hypothesis/inference may guide investigation but cannot be exposed as an observed or confirmed fact.
- A success experience is recorded only from a Gen28 terminal success whose resident-side completion path has checked the corresponding world/inventory/object effect. Audit every success call site before trusting the label.
- Failure, interruption and cancellation remain distinct; none increments success reliability.
- Feed each terminal `action_id` to learning at most once. Repeated delivery, save/reload or history replay must not double-count.
- Repeated failures should cause bounded same-context cooldown/replanning, not permanently disable a capability. Changed target, affordance, need or context must allow reevaluation.
- Preserve the current transparent deterministic scoring; do not claim optimal or self-improving general intelligence.

### Retrieval and provider boundaries

- Enforce a hard retrieval ceiling of six results even if callers request more; define deterministic tie-breaking for equal scores.
- Keep prompt context at or below the existing 1,800-character budget and preserve provenance labels.
- Provider-generated text may be retained as dialogue with an explicit provider/dialogue source, but cannot become a world observation, confirmed outcome, causal fact or action command.
- The user's prompt and the model's own response are not evidence that a claim is true.

### Persistence compatibility

- Extend `save_state()/restore_state()` additively with a cognitive schema version and safe defaults for old snapshots.
- Preserve all existing Gen17/22/25 fields and Gen26 snapshot compatibility.
- Keep new histories/cooldowns bounded. Use stable serialisable IDs and timestamps; do not persist monotonic tick values as wall-clock timestamps.
- Add old-schema restore coverage and a separate-process round-trip test where the existing harness supports it.

## Focused test matrix

1. End-to-end resident decision cycle: fixed context/observations → relevant evidence → deterministic candidate ranking → supported action dispatch → verified terminal outcome → one learning update.
2. World-confirmed success: resource/object/inventory state must actually change before success experience/reliability increases.
3. Failure/interruption/cancellation: distinct outcomes; no success learning; no false causal confirmation.
4. Exactly-once learning: repeated terminal event for one `action_id`, history replay and save/reload do not double-count.
5. Failure recovery: repeated same-context failure triggers bounded cooldown/replanning; an alternate feasible action can win; changed context restores eligibility.
6. Epistemic provenance: observed facts remain observed; derived claims are inference/hypothesis; only explicit world confirmation becomes confirmed outcome; teaching remains labelled taught.
7. Retrieval: maximum six results, stable tie order, relevant evidence outranks unrelated records, and confidence/source/evidence type survive.
8. Provider isolation: hostile/incorrect model output cannot mutate actor/world/inventory, dispatch an action, create a confirmed fact or override the deterministic grounded response.
9. Persistence: new cognitive fields survive Gen26 save/load and old cognitive schema restores safely.
10. Regression: Gen17, Gen18 provider, Gen22, Gen25, Gen26 persistence (including process restart), Gen27 correctness and all Gen28 navigation/action outcome tests.

## 100-point evidence ledger

| Area | Points |
|---|---:|
| Current architecture audit and decision-cycle contract | 10 |
| Integrated observe/retrieve/score/select/validate/execute/verify/learn cycle | 15 |
| Evidence provenance, epistemic states and confidence discipline | 15 |
| Verified action-outcome learning, idempotency and bounded failure recovery | 20 |
| Bounded, reproducible memory retrieval and prompt context | 10 |
| Language-provider read-only boundary and decision diagnostics | 10 |
| Cognitive persistence compatibility and inherited regression | 10 |
| Exact-final-commit Android APK and independent verification | 10 |
| **Total** | **100** |

**Hard gates:** no success without verified world effect; no duplicate outcome learning; no hypothesis/provider output promoted to confirmed fact; no provider bypass of physical validation; no lost cognitive state; no critical inherited regression.

## Technology and open-source review

### Adopt/build decision

- **Use existing project-owned systems first.** The current cognitive core, resident, prompt-context builder, language-understanding layer and Gen26 persistence adapter already provide the needed foundations. A narrow orchestrator/adapter and idempotent outcome bridge are lower-risk than replacing them.
- **Godot 4.8 built-ins:** continue using GDScript, typed arrays/dictionaries and the existing ConfigFile/Gen26 snapshot path. Godot's official saving guidance uses serialisable data/JSON and FileAccess; no extra persistence framework is justified for this vertical slice. Keep profiler use targeted and separate from ordinary runs.
- **LimboAI review (not adopted in Gen29):** LimboAI is MIT-licensed and its v1.9.0 release supports Godot 4.8; it offers behaviour trees, hierarchical state machines and a C++ GDExtension/module. Its GDExtension Android package and native build/ABI surface add integration, package-size, memory and supply-chain work. Gen29 is an evidence-aware cognitive decision cycle, not a wholesale behaviour-tree rewrite; the existing supported-action contract is already in place. Keep LimboAI as a future candidate only if measured decision/goal complexity demonstrates a need. Do not add its native dependency in this 70-minute sprint.
- No vector database, LangChain/agent framework, cloud service, model training or new mandatory local model. Retrieval corpus is intentionally bounded and the current deterministic lexical retrieval is sufficient for this scope; any future semantic index requires a separate measured build-vs-adopt review.

### References reviewed

- Godot 4.8 GDScript reference: https://docs.godotengine.org/en/4.8/classes/class_gdscript.html
- Godot 4.8 saving games: https://docs.godotengine.org/en/4.8/tutorials/io/saving_games.html
- Godot 4.8 profiler: https://docs.godotengine.org/en/4.8/tutorials/scripting/debug/the_profiler.html
- LimboAI source, features, Godot compatibility and MIT licence: https://github.com/limbonaut/limboai
- LimboAI v1.9.0 release notes and Godot 4.8 Android GDExtension asset: https://github.com/limbonaut/limboai/releases/tag/v1.9.0

Evaluation factors: licence/attribution, current maintenance and release history, Godot 4.8 compatibility, Android/native ABI compatibility, build and integration burden, package size, memory/frame-time/startup cost, security/supply-chain risk and long-term dependency ownership.

## Gen32 deferral policy

Move only nonessential work to Gen32. Every deferral must record origin (Gen29), rationale, impact, priority, dependencies, evidence and proposed disposition in the canonical Gen32 deferred-work register. Do not defer provenance correctness, false-success prevention, idempotency, bounded retrieval, provider isolation, persistence compatibility, regression coverage, build integrity or exact-head APK verification. Avoid broad cognitive rewrites, speculative neural/semantic retrieval and optional tooling; if encountered, record them rather than expanding the sprint.

## Android delivery and protected boundaries

- Gen29 implementation must update the Android export version to `0.29.0` / versionCode `30` without changing package identity, min SDK 24, target SDK 35, ARMv7/ARM64 ABIs, renderer or signing identity.
- The dedicated Gen29 workflow is debug-only, creates a temporary CI debug key, embeds the exact source SHA and verifies APK signature/integrity/metadata/model/native libraries before upload.
- No production signing, release, publication, deployment, PR merge or owner-device installation is authorised. Owner physical-device acceptance remains separate.
- Do not change PR #35 or claim its later failed smoke run has passed. Gen29 implementation begins only after the Gen28 start gate is cleared.

## Live implementation log

- Sprint started after the cleared Gen28 gate. Implementation branch remains dependent on PR #35; no PR merge or release action has occurred.
- Added schema-v2 cognitive persistence fields for a bounded 24-cycle trace, bounded action-ID idempotency keys and bounded same-context failure cooldowns; old snapshots retain safe defaults.
- Added resident decision-cycle instrumentation from current need snapshot through candidate ranking, selection, canonical action ID and terminal status.
- Routed canonical terminal action records through the cognitive learning bridge. Success learning is rejected unless the resident marks the world effect as verified; cancellation is stored as inconclusive; replay is idempotent.
- Added explicit epistemic provenance for observations, teaching, hypotheses, inference, dialogue/provider-originated records and confirmed outcomes; prompt context carries the provenance labels.
- Enforced the six-result evidence ceiling and deterministic tie-breaking for evidence and action selection.
- Added `tests/gen29_unified_decision_cycle_test.gd` for trace bounds, provenance, terminal idempotency, success verification, cancellation and context-change recovery. The test is wired into the full Godot validation workflow.
- Updated Android export metadata to `0.29.0` / code `30`; corrected Gen29 APK export/verification paths and added cancellation of superseded APK builds.
- A first validation exposed a GDScript indentation parse error in candidate scoring. It was corrected in commit `f81cb6788c92f337e275f7490a79ea7074e6832e`; the test's provenance assertion was then made rank-independent. Fresh exact-head validation and APK workflows are pending. Do not count those checks as passed yet.
- Current source head at this log update: `6a565790e63242cbf204b5c773cecf56ce3bdfa8`.
- No production signing, release, publication, deployment, merge or owner-device installation has been performed.

## Live implementation log

- Sprint started after the cleared Gen28 gate. Fresh preparation-head validation [53299560517](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53299560517) passed; the earlier Gen28 smoke failure remains documented and was not waived.
- Added schema-v2 persistence for bounded decision traces, action-ID idempotency keys, bounded failure cooldowns and a saved cycle sequence. Cooldowns now preserve wall-clock expiry safely across process restarts; legacy tick-only cooldowns expire safely.
- Integrated resident need selection, evidence retrieval, candidate scoring, action dispatch and Gen28 action IDs into bounded traces. Terminal outcomes are attached to the originating trace(s), not whichever cycle happens to be newest.
- Canonical action-family outcomes map back to learned goal actions. Success learning requires an explicit resident-verified effect; cancellation remains inconclusive; duplicate action IDs are ignored.
- Added explicit observation/teaching/hypothesis/inference/dialogue/confirmed-outcome provenance, included it in read-only provider context, capped retrieval at six and made tie-breaking deterministic.
- Added Gen29 tests for retrieval bounds, provenance, deterministic selection, delayed terminal attribution, idempotency, verified success, cooldown recovery and process-restart persistence. The suite is wired into the full Godot workflow.
- Updated Android metadata to `0.29.0` / code `30`, Gen29 artifact names and debug keystore path. The APK workflow is now intentionally gated by `docs/SPRINT/GEN29_ANDROID_APK_GATE.md` and the `[build-gen29-apk]` commit marker, so routine implementation pushes cannot start packaging before final deep review.
- Validation history: main-scene smoke and inherited Gen19–Gen26 tests passed on run `53300953684`, but that run exposed a strict-typing error in the new Gen29 test; a subsequent run exposed a stale restored-count assertion. Both test issues were corrected. Delayed-trace attribution and cooldown restart cases were then added. These later changes still require a fresh passing exact-head run; no Gen29 acceptance pass is claimed yet.
- Draft PR [#37](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/37) is open and unmerged. No merge, production signing, release, publication, deployment or owner-device installation has occurred.
- Current source head at this log update: `29e4f102092210865a71d5b2852c144e93263d6e`.

## Handoff

Gen30 consumes Gen29's decision-cycle trace and measures decision latency, retrieval cost, memory growth, action-selection frequency and local provider startup/fallback. Gen32 receives only explicitly registered nonessential deferred work.

## Gen29 continuation checkpoint — 2027-01-02 13:10 UTC

- Created draft PR #37 against the Gen28 navigation/action candidate branch; it remains open and unmerged.
- Exact reviewed change set includes the decision-cycle instrumentation, provenance-aware retrieval, action-outcome learning bridge, Android export metadata/workflow and Gen29 deterministic tests.
- Deep review found a trace-attribution defect: a delayed terminal action could be written to whichever decision cycle happened to be newest, rather than the cycle that dispatched that action. The cognitive core now updates traces by their bound canonical action ID; resident terminal handling no longer overwrites the newest cycle. Added a regression with a second, newer pending cycle while the first action completes.
- Deep review also found that same-context failure cooldown deadlines were stored as monotonic process ticks and therefore could be stale after restart. Cooldown expiry now carries a wall-clock deadline and is rebased to current monotonic ticks on restore, with a 30-second clamp. Legacy tick-only cooldowns expire safely; malformed entries are discarded. Tests cover restart persistence, legacy expiry and malformed records.
- Persisted observation, experience, causal-rule, plan and decision-cycle timestamps now use Unix wall-clock seconds rather than process-relative monotonic ticks.
- The first exact-head Gen29 validation run 53301097457 exposed a Gen29 test failure in the initial implementation; it was cancelled after later fixes. The next validation attempt 53301402236 passed the Gen29 test and all earlier checks through Gen28 native navigation, then was cancelled by subsequent commits before completing the final inherited checks. Do not count either as full exact-head regression evidence.
- Current source head after the latest test-hardening commit: 706fe105b92282d3acfd461cf7c123ba3685d06d. Exact-head Godot validation and debug APK workflows are pending; APK packaging was automatically triggered by the existing path filter before the final deep review was complete. This is a CI debug artifact only, not production signing or release.
- No merge, production signing, release, publication, deployment or owner-device installation.

## Gen29 continuation checkpoint — 2027-01-02 13:22 UTC

- Further lifecycle review found that `_sync_action_lifecycle()` could rebind an already-active canonical action to the newest decision cycle during repeated phase/physics synchronisation. This would undermine the earlier delayed-outcome attribution fix when a newer unrelated cycle begins.
- Corrected action-cycle binding so it occurs only when a new canonical action record is created. Added a resident-level regression that creates a later cycle, synchronises the still-active action, and asserts the later cycle remains unbound while the original cycle retains the action ID.
- Updated the validation workflow success marker to require this new originating-cycle regression.
- Current exact-head validation must be rerun; previous runs are stale and do not validate this change. No APK acceptance is claimed until the exact-head full regression passes.
- No merge, production signing, release, publication, deployment or owner-device installation.

## Gen29 exact-head validation checkpoint — 2027-01-02 13:23 UTC

- Latest full validation attempt `53303005918` passed project import, main-scene smoke, Gen11–Gen28 inherited checks through Gen26 persistence, then failed only when parsing the new Gen29 test: `later_cycle` was declared twice in the same GDScript scope (test line 142).
- Renamed the resident integration test variable to `resident_later_cycle_id` in commit `1512c727b1ff51324af7b619a4d3fcfd06d31de8`. This is a test-only correction; all earlier passed steps remain useful diagnostics but do not count as exact-head final acceptance.
- Fresh exact-head validation is required. APK gate remains closed.

## Final technical review and evidence-weighted acceptance — 2027-01-02

**Validated application head:** `8eaa15b34b3ca57c11ff2c327ceacad482e3127e`  
**Exact-head Godot 4.8 validation:** [run 53304302259](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53304302259) — success.  
**PR:** #37, still open/draft/unmerged.

### Deep-review findings closed

- Canonical action outcomes now feed learning through one idempotent terminal-record path; no resident call sites bypass it with direct `record_experience()` calls.
- Success learning requires an explicitly resident-verified world effect. Unverified success remains visible as rejected and does not change experience/reliability totals. Cancellation is inconclusive.
- Action IDs are session-scoped while preserving the numeric sequence component consumed by Gen26 restore. Delayed outcomes update only decision cycles explicitly bound to that action.
- A second lifecycle review caught and fixed active-action rebinding to newer decisions. Binding now occurs only when a new action starts and its selected goal matches the learning action. Resident tests cover terminal success attribution and ensure later unrelated cycles remain pending.
- Each bounded decision trace stores a compact state snapshot, evidence IDs and provenance/confidence/relevance summaries, ranked candidate scores/reasons, selected action, canonical action ID, dispatch status and terminal learning result. Trace history is capped at 24; evidence retrieval at six; candidate history is globally capped.
- Provider/model-originated content is forcibly capped at 0.25 confidence and labelled dialogue memory; hypotheses and inferences have lower confidence ceilings and distinct statuses. Provider context remains read-only and within the existing 1,800-character budget.
- Cooldown expiry survives process restart via persisted wall-clock expiry rebased to monotonic runtime ticks; legacy tick-only and malformed cooldown entries recover safely. Cognitive timestamps use Unix time.
- Gen26 remains the authoritative persistence owner. Legacy save snapshots restore with safe defaults; separate-process Gen26 persistence regression passes.
- Android export remains package-compatible (`com.pearemichael.godotfrankensteinengine`), version `0.29.0` / code `30`, min SDK 24, target SDK 35, ARMv7 and ARM64, GL Compatibility. APK workflow uses only a temporary CI debug key; manual dispatch was removed to prevent bypassing the gate.
- APK verification now checks package identity, version, min/target SDK, both ABIs, debug signature, pinned model digest, native library contents, exact build commit and APK checksum.

### 100-point acceptance ledger

| Acceptance area | Weight | Earned | Evidence |
|---|---:|---:|---|
| Integrated decision-cycle architecture and resident selection | 20 | 20 | Bounded state/evidence/candidate/dispatch/terminal traces and resident-path tests |
| Canonical action lifecycle and exactly-once verified learning | 20 | 20 | Delayed attribution, session IDs, unverified-success rejection, terminal success/failure/cancellation and replay tests |
| Evidence provenance and provider trust boundaries | 15 | 15 | Observation/teaching/hypothesis/inference/dialogue/confirmed-outcome separation; provider confidence cap and tests |
| Deterministic bounded retrieval and candidate ranking | 10 | 10 | Six-evidence cap, candidate cap, lexical tie-breaks, ranked scores/reasons and tests |
| Persistence, cooldown recovery and legacy compatibility | 10 | 10 | Schema-v2 round-trip, wall-clock cooldown rebase, malformed/legacy restore and Gen26 process tests |
| Exact-head Godot 4.8 full regression | 15 | 15 | Run `53304302259` passed all 29 validation steps |
| Fresh Android debug APK and independent artifact verification | 10 | 0 | Gated; not yet built or inspected |
| **Total** | **100** | **90** | **10 points reserved for the verified APK deliverable** |

**Implementation/work completion:** scoped Gen29 feature implementation and deep review complete. **Technical acceptance:** 90/100. The remaining 10 points are intentionally withheld until the fresh APK is built from the reviewed branch and its package/version/SDK/ABI/signature/model/source/checksum evidence is independently checked. Owner-device installation/acceptance remains outside this sprint and is not authorised.

### Remaining delivery sequence

1. Commit the reviewed `GEN29_ANDROID_APK_GATE.md` with the exact validated application SHA and `[build-gen29-apk]` marker. The gate commit is documentation-only; do not alter application code after the successful exact-head validation.
2. Let the gated workflow build a temporary-key-signed debug APK. Inspect every verification log and uploaded artifact; fix demonstrated packaging issues and rerun as needed.
3. Update this ledger only after exact artifact verification. Keep PR #37 open/draft/unmerged. Do not production-sign, release, publish, deploy or install to the owner device.

---


## Current acceptance checkpoint — 2027-01-02 13:34 UTC

**90/100 accepted points**

| Area | Awarded | Evidence |
|---|---:|---|
| Architecture audit and decision-cycle contract | 10/10 | Existing systems audited; end-to-end responsibility boundaries documented |
| Integrated observe/retrieve/score/select/validate/execute/verify/learn cycle | 15/15 | Resident integration and canonical terminal lifecycle tests pass |
| Evidence provenance, epistemic states and confidence discipline | 15/15 | Observation, teaching, inference, hypothesis, dialogue-memory and confirmed-outcome handling; provider output is capped at 0.25 confidence and remains dialogue-only |
| Verified outcome learning, idempotency and bounded failure recovery | 20/20 | Verified-success gate, cancellation separation, replay idempotency, same-context cooldown, restart recovery and instant experiment outcomes tested |
| Bounded retrieval and prompt context | 10/10 | Six evidence items, twelve ranked candidates, deterministic tie-breaks, bounded traces and existing 1,800-character provider-context regression |
| Provider read-only boundary and decision diagnostics | 10/10 | Existing provider boundary regressions plus trace-level evidence provenance, candidate scores and reasons |
| Cognitive persistence compatibility and inherited regression | 10/10 | Schema-v2 defaults, Gen26 snapshot compatibility, legacy action-sequence parsing and full 31/31 validation |
| Exact-final-head Android APK and independent verification | 0/10 | Deliberately gated; no final artifact accepted yet |
| **Total** | **90/100** | **APK verification remains outstanding** |

### Exact-head evidence and final review

- Full Godot 4.8 validation [run 53304857754](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53304857754) passed **31/31 steps** on exact application source/PR head `e06a457eb2d0ae413090a596d86869c71e93ee3d`.
- The run includes the Gen29 decision-cycle test, resident terminal success attribution, Gen28 canonical action lifecycle and supported-action outcome matrix, Gen26 persistence, Gen27 resource/survival regressions, Gen28 navigation and graphics checks.
- Final code review confirmed: no direct resident-side `record_experience` calls remain; canonical action outcomes are the learning input; action IDs preserve Gen26's numeric sequence field while adding a per-runtime session suffix; provider/dialogue output cannot become a confirmed fact; evidence and candidate traces are bounded.
- The Gen29 APK workflow is review-gated. Before export it verifies the recorded validation run's exact SHA and successful conclusion, confirms app/test inputs have not changed since that validated SHA, and reruns the Gen29 focused test plus application smoke preflight on the APK source head.
- Earlier APK workflow run `53301628087` completed before the final source/test hardening and is **not** an accepted Gen29 artifact. Do not install or use it as the generation deliverable.
- Draft PR [#37](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/37) remains open, draft and unmerged.
- No production signing, merge, release, publication, deployment or owner-device installation has occurred.



## Gen29 final sprint closeout — 2027-01-02 13:47 UTC

**Technical acceptance: 100/100 (100%).** All seven acceptance areas are evidenced, including the previously reserved Android artifact points.

### Exact source and validation evidence

- Reviewed application source SHA: `0e5a3ccf224320c445646827c952e705fd0ffca5`.
- Exact-head Godot 4.8 validation: [run 53305029176](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53305029176) — success, **31/31 steps**. This includes import, main-scene smoke, Gen29 focused decision-cycle tests, inherited Gen10–Gen28 regressions, navigation/action lifecycle, resource/survival checks and separate-process persistence.
- Final APK gate/build commit: `809151741f7c6700884318fc7fb374c2b5701352`. The gate verification passed and confirmed the application/test input directories are unchanged from the validated source SHA.
- Exact-head Android debug APK workflow: [run 53305212985](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53305212985) — success, all 20 build/export/verification/upload steps completed.

### Independently inspected uploaded artifact

- Artifact: `Gen29-Godot-Frankenstein-Engine-Android`, ID `18468971041`, uploaded 2027-01-02; archive digest reported by GitHub: `a2a7169cd9f34786c75d88e721fed7c578929c8da7cf4b468fa180c6027501ba`.
- Downloaded and independently inspected the artifact ZIP; ZIP CRC and the APK's internal ZIP integrity both passed.
- APK: `Gen29-Godot-Frankenstein-Engine.apk`, **301,912,719 bytes**.
- APK SHA-256: `80267de2f0c704077e8f38bcaa13f75c3a838f74dafc23f94134cac1347ab67f`; matches the packaged checksum sidecar.
- Package: `com.pearemichael.godotfrankensteinengine`; version `0.29.0`, versionCode `30`; min SDK 24; target SDK 35.
- Both `arm64-v8a` and `armeabi-v7a` ABIs are declared and their expected Godot/LiteRT native libraries are present. The LiteRT-LM JNI inference library is arm64-only; the documented deterministic fallback remains on armeabi-v7a.
- Temporary Android Debug certificate verified with APK Signature Scheme v2; no production signing identity used.
- Embedded SmolLM2 model SHA-256 independently matches pinned digest `ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37`.
- APK source sidecar matches build commit `809151741f7c6700884318fc7fb374c2b5701352`; workflow gate confirms application/test inputs match the validated source SHA.

### Final 100-point ledger

| Acceptance area | Weight | Earned | Evidence |
|---|---:|---:|---|
| Integrated decision-cycle architecture and resident selection | 20 | 20 | Bounded state/evidence/candidate/dispatch/terminal traces and resident-path tests |
| Canonical action lifecycle and exactly-once verified learning | 20 | 20 | Delayed attribution, session IDs, unverified-success rejection, terminal outcomes and replay tests |
| Evidence provenance and provider trust boundaries | 15 | 15 | Epistemic separation, provider confidence cap and tests |
| Deterministic bounded retrieval and candidate ranking | 10 | 10 | Six-evidence ceiling, candidate cap, deterministic ranking and trace reasons |
| Persistence, cooldown recovery and legacy compatibility | 10 | 10 | Schema-v2 round-trip, restart-safe cooldowns, legacy restore and Gen26 process tests |
| Exact-head Godot 4.8 full regression | 15 | 15 | Run 53305029176, 31/31 steps |
| Fresh Android debug APK and independent artifact verification | 10 | 10 | Run 53305212985 plus independent ZIP/APK, metadata, ABI, signature, model and checksum inspection |
| **Total** | **100** | **100** | **All technical acceptance criteria met** |

**Sprint technical work is complete.** Physical-device installation, startup, performance, memory/thermal and visual acceptance remain owner-controlled and are outside this technical score.

### Protected boundaries at closeout

PR #37 remains open, draft and unmerged. No production signing, release, publication, deployment or owner-device installation was performed. The APK is a temporary-debug-signed CI artifact only.
