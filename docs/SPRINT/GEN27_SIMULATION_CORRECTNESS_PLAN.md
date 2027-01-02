# Gen 27 — Simulation Correctness

**Sprint:** 70 minutes; 100 evidence-weighted acceptance points.  
**Branch:** `feature/gen27-simulation-correctness`  
**Base:** exact Gen26 candidate `99af348b78c2e48efa7ced93ba44e713ef4c54d0` (PR #32; APK workflow verification remains in progress).  
**Sequence:** second of the six agreed generations.

## Mission

Make the existing simulation internally consistent, reproducible and honest about what has actually happened. Gen27 is a correctness generation, not a content expansion. Preserve the Gen25 foundation and Gen26 persistence/offline-catch-up contracts.

## Scope and implementation order

1. **Simulation contract and invariants**
   - Map every authoritative simulation state, its owner, update path, persistence path and consumers.
   - Establish invariants for needs, health, stamina, survival status, activity, position, resources, inventory, world-object state and simulation time.
   - Reject negative/non-finite elapsed deltas and malformed state at subsystem boundaries; clamp only where clamping is semantically correct.
   - Keep simulation-time progression distinct from wall-clock time and presentation timers.

2. **Deterministic advancement**
   - Make equivalent elapsed-time partitions produce equivalent authoritative outcomes within a documented tolerance.
   - Ensure bounded catch-up chunks do not duplicate or omit survival progression.
   - Verify seeded random decisions are reproducible from saved RNG state; remove hidden nondeterministic sources from authoritative decisions where feasible.
   - Ensure repeated save/load boundaries do not alter outcomes.

3. **Survival and condition correctness**
   - Verify hunger, hydration, stamina, health and movement/carry/rest/sleep rates against explicit reference calculations.
   - Ensure death, unconsciousness, recovery, grace periods and action eligibility obey a single coherent transition policy.
   - Prevent negative values, resurrection by unrelated updates, double recovery, and contradictory alive/dead/idle states.
   - Preserve existing tuned rates unless tests demonstrate a defect; document any justified correction.

4. **Action and resource transaction correctness**
   - Audit goal selection, target validity, range checks, action preconditions, success/failure outcomes and retry timers.
   - An action must not claim success until the world/inventory/needs mutation succeeds.
   - Resource depletion, collection, consumption, inventory changes and world registry updates must be atomic enough to avoid duplication or loss across save/reload.
   - Ensure stale targets and missing resources fail safely and trigger a bounded retry/replan rather than a stuck state.

5. **Persistence and offline integration**
   - Gen26 remains authoritative for snapshot format, crash-safe writes and bounded offline debt.
   - Fix any discovered mismatch between live simulation, saved state and catch-up simulation without weakening Gen26 validation or recovery.
   - Confirm each committed catch-up chunk is applied exactly once and resumes correctly after interruption.

6. **Evidence and delivery**
   - Add focused Gen27 tests for invariants, deterministic partitioning, survival transitions, action transactions, resource conservation and persistence boundaries.
   - Run the complete inherited Gen16–Gen26 regression suite and Godot 4.8 validation.
   - Produce a fresh exact-head Android APK; verify package/version, debug signature, embedded model digest and both ARM ABIs. Keep production signing out of scope.
   - Preserve a draft, unmerged PR. No release, publication, deployment or owner-device installation.

## 100-point acceptance model

| Area | Points |
|---|---:|
| Authoritative state map and invariant tests | 10 |
| Deterministic time-step and chunk equivalence | 20 |
| Survival rates and status-transition correctness | 20 |
| Action preconditions, outcomes and retry/replan reliability | 15 |
| Resource/inventory conservation and persistence consistency | 15 |
| Gen16–Gen26 regression and Godot 4.8 validation | 10 |
| Fresh exact-head Android APK and artifact verification | 10 |
| **Total** | **100** |

Points are awarded only for evidence. Critical failures in deterministic progression, survival-state integrity, resource duplication/loss, inherited regressions or exact-head APK delivery block sprint completion regardless of score.

## Required test cases

- Negative, zero, very large and non-finite delta handling.
- One large interval versus many smaller intervals, including Gen26's 5-second chunks and 300-second per-launch budget.
- Save/reload between chunks; process restart with outstanding offline debt; no duplicate application.
- Survival-rate reference calculations for stationary, walking, carrying, resting and sleeping states.
- Threshold boundaries for critical needs, unconsciousness, grace-period expiry, recovery and death.
- Dead Frank cannot move, act, collect, consume or transition back to alive without an explicit supported recovery rule.
- Invalid/stale targets and out-of-range interactions cannot mutate resources or inventory.
- Resource stock never becomes negative; successful collection/consumption conserves quantities; failed transactions have no partial side effects.
- Identical initial snapshots and RNG state produce identical authoritative outcomes.
- Gen16–Gen26 tests remain green, including Gen26 process-restart and mobile HUD tests.

## Explicit exclusions

- No new cognition/learning capabilities (Gen29).
- No major navigation redesign or new pathfinding system (Gen28).
- No new scientific-world content or expandable world-generation framework (Gen31).
- No graphics redesign, new survival mechanics or balance changes without a demonstrated correctness defect.
- No production signing, release, merge, publication, deployment or installation.

## Owner-device follow-up

Gen26's five owner-device acceptance points remain outstanding until the owner installs the exact-head Gen26 APK and performs the documented checks. They are not silently counted as CI evidence and do not authorize installation by the development workflow. Gen27's own physical-device acceptance remains separate as well.

## Sprint operating rule

The 70-minute window is an engineering timebox, not permission to waive critical criteria. Report weighted evidence, current blockers and exact tested commit. If any critical area remains unverified, retain the unfinished status and deliver only a clearly labelled candidate APK if the build itself passes.


## Live continuation checkpoint — 2027-01-02 00:46 UTC

- Current application/code head before this documentation checkpoint: `b6f90bc0ec7c50c0e13ff9a7b512bdfa8139e0cb`.
- Initial defect corrected: critical health loss now starts at the exact time hunger or hydration crosses the critical threshold, rather than applying the critical rate retroactively to the whole frame.
- Survival advancement now treats non-finite elapsed deltas as zero time. Negative deltas already produced no progression and are covered by regression tests.
- Gen27 tests compare one 60-second interval with sixty 1-second intervals, verify critical-at-start behavior, and cover negative, NaN and positive/negative infinite deltas.
- Updated the inherited smoke-test package assertions to expect Gen27 version `0.27.0`, version code `28`, and the Gen27 APK filename; this was required because the previous Gen26-specific assertions caused the first Gen27 validation run to fail before reaching the Gen27 test.
- Full Godot 4.8 validation passed on exact code head `b6f90bc0ec7c50c0e13ff9a7b512bdfa8139e0cb`: workflow [53224826264](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53224826264). All inherited Gen16–Gen26 checks, Gen27 simulation test, separate-process Gen26 persistence checks and Gen23 graphics regression passed.
- Evidence score at this checkpoint: 19/100 (19%). Regression workflow 10/10; initial deterministic/partition test 4/20; survival threshold and invalid-delta correctness 5/20. State-map, action/resource transaction audits and fresh exact-head APK remain unverified. This is an early sprint checkpoint, not closeout.
- Next: continue correctness coverage beyond the survival model, then build and verify a fresh Gen27 APK from the final application-code head. Physical-device testing remains separate.
- Gen26's five owner-device acceptance points remain open and are not counted toward Gen27.
- PR #34 remains draft/open/unmerged. No release, production signing, publication, deployment or owner-device installation.

## Continuation checkpoint — resource transaction audit

- Added inventory capacity preflight and strict snapshot count validation to the shared actor inventory.
- Corrected fishing, pond fishing, fruit collection and final tree harvest so a failed inventory addition cannot consume world stock, trigger cooldowns, or mark a resource depleted.
- Cooking now checks output capacity before consuming raw fish and keeps a completed meal pending if the cooked-food stack fills while cooking.
- Added dedicated Gen27 tests for full-stack failures, successful one-for-one fruit collection, final-hit harvest conservation, fishing/pond failure paths, cooking ingredient preservation, and malformed snapshot counts.
- These changes are awaiting the new exact-head Godot 4.8 workflow result; do not award points until that evidence passes.

- Added actor-specific interaction reach enforcement at the world mutation boundary (2.1 m for Frank, 3.7 m for the player), with an out-of-range no-side-effects test.
- Added cooked-output capacity handling so completed cooking waits rather than dropping its output when inventory fills during the timer.

- Added a terminal zero-health transition: an alive resident at zero health now dies before passive health recovery can revive it. Added a dedicated regression test for the transition and no-resurrection invariant.

- Audited material experimentation and closed a world/inventory divergence: transformation now requires a valid actor inventory and successfully commits the resulting tool before marking the source stick transformed. Tests cover full inventory, missing inventory and successful conservation.

- Corrected a Gen26 persistence boundary discovered during Gen27 audit: coherent `unconscious` states were rejected by snapshot validation even though the runtime and snapshot payload support pass-out clocks. Validation now accepts only coherent alive/unconscious/dead status values, and Gen27 tests cover unconscious acceptance and inconsistent-state rejection.

- Hardened the resident-level simulation boundary against negative, NaN and infinite frame deltas. The survival model already treated these as zero elapsed time, but downstream retry, pass-out, cognition and action clocks previously still received the invalid raw delta. The resident now sanitizes once before any simulation subsystem runs; a regression test verifies pass-out time and status remain unchanged.

- Tightened the cooking capacity regression fixture so it explicitly fills the cooked-food stack before asserting that cooking is blocked without consuming raw fish.


## Approved continuation checkpoint — 2027-01-02 01:36 UTC

- Owner explicitly approved all remaining safe, in-scope Gen27 engineering, implementation, fixes, testing and exact-head APK verification. Protected exclusions remain unchanged: no production signing, release, publication, deployment, merge or installation.
- Current application-code head validated: `fc2917dbcb6970081840844436beae9aaaecc715`.
- Latest Godot 4.8 validation workflow [53230260817](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53230260817) completed successfully on that exact head.
- All 24 workflow steps passed, including the full inherited Gen16–Gen26 smoke/regression sequence, Gen27 simulation correctness, Gen27 resource transaction conservation, Gen27 terminal survival status, separate-process Gen26 persistence and Gen23 graphics regression.
- Evidence score: **43/100 (43%)**. Awarded: inherited regression/Godot 4.8 validation 10/10; deterministic advancement 4/20 (60-second versus sixty 1-second steps only; bounded 5-second/300-second catch-up equivalence and RNG reproducibility remain open); survival correctness 10/20 (threshold and invalid-delta tests plus terminal death/no-resurrection and coherent survival-state persistence; full rate matrix and recovery/grace-period boundaries remain open); action preconditions/outcomes 7/15 (reach enforcement and audited action paths; complete retry/replan and stale-target coverage remain open); resource/inventory conservation 12/15 (capacity preflight, collection/harvest/fishing/cooking/material-experiment conservation and malformed-count tests; broader save/reload transaction coverage remains open); state map/invariant catalogue 0/10 (not yet delivered as a complete evidence-backed map); exact-head APK 0/10 (not yet built or independently verified).
- The Android packaging workflow was skipped on this commit because its guard requires the commit message token `[build-gen27-apk]` or a manual workflow dispatch. This checkpoint commit deliberately carries that token to start the dedicated packaging run on the same source tree.
- Do not treat the successful validation workflow as APK evidence. Await packaging, then independently verify APK versionCode 28/versionName 0.27.0, debug signature, embedded model digest, both ARM ABIs, artifact checksum and exact source SHA.
- PR #34 remains draft/open/unmerged. No owner-device installation is authorised or included.


## Continuation checkpoint — 2027-01-02 01:40 UTC

- Corrected the Gen26 offline catch-up boundary discovered during Gen27 deep review: terminal health depletion is now applied before the chunk snapshot is committed. This prevents an alive/zero-health snapshot from being written or rejected after an offline interval.
- Added a regression fixture that advances offline time through a health-zero transition while hunger and hydration remain above zero, then verifies the resident is dead and the same durable checkpoint records matching `dead` status/action state.
- Tightened snapshot coherence: dead status requires zero health, and non-dead status cannot carry zero health. Tests reject contradictory dead/positive-health and alive/zero-health snapshots.
- Godot 4.8 validation passed on exact head `5004fd9dd5aa3410fb13338687f5377ccd5394df`: push workflow [53230719318](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53230719318) and pull-request workflow [53230724070](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53230724070). Both passed the full inherited regression suite, Gen27 simulation/resource/survival tests, Gen26 separate-process persistence and Gen23 graphics regression.
- Evidence score: **45/100 (45%)**. Survival correctness increases to 12/20 based on terminal-health handling, no-resurrection behaviour and coherent alive/unconscious/dead snapshot validation. Other categories remain unchanged pending additional evidence. The state-map acceptance category and exact-head APK verification remain open.
- The packaging run currently available was started from older head `6056abf39ffa0ba109514e2a0e6601f1aa9f38cb`; it cannot count as exact-head delivery for this newer application-code head. A fresh APK must be built and independently verified against the final code head after deep review.
- PR #34 remains draft/open/unmerged. No production signing, release, publication, deployment, merge or owner-device installation.


## Deep-review checkpoint and exact-head APK gate — 2027-01-02

- Reviewed PR #34's complete Gen27 change set through application/documentation head `d6c2c5738cef38d1b8fc6d6e87b4ca15de143d25` (17 commits ahead of the previous evidence checkpoint; 13 changed files in the cumulative comparison).
- Godot 4.8 validation passed on that exact head: workflow [53231221815](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53231221815). The paired PR validation run [53231226296](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53231226296) also passed. All 24 steps passed, including main-scene smoke, inherited Gen16–Gen26 checks, Gen27 survival reference-rate/partition/invalid-delta checks, resource transaction conservation, terminal survival state, Gen26 persistence/restart and Gen23 graphics regression.
- Completed the authoritative state map and invariant-to-evidence ledger in `docs/SPRINT/GEN27_AUTHORITATIVE_STATE_MAP.md`. It now records ownership, mutation boundaries, persistence/restoration, snapshot fields, transient state and explicit residual boundaries.
- Added evidence for bounded 5-second chunk equivalence, pending-debt checkpoint/restart behaviour, deterministic RNG continuation after save/restore, the full stationary/walking/carrying/resting/sleeping rate matrix, terminal offline death checkpointing, coherent survival-state validation and deterministic fallback when LiteRT-LM inference is unsupported on an ABI.
- Deep-review checklist:
  - [x] Confirmed the active PR remains draft/open/unmerged and the base branch/SHA remain unchanged.
  - [x] Reviewed the complete cumulative file list and latest code changes; scope remains Gen27 correctness, Gen26 persistence integrity and required Android ABI fallback/packaging verification.
  - [x] Confirmed temporary Gen19 smoke-test diagnostics were removed; no diagnostic-only code is being retained as a substitute for regression coverage.
  - [x] Reviewed Gen26 snapshot promotion/recovery and offline catch-up terminal-state ordering; death is committed in the same checkpoint and contradictory health/status snapshots are rejected.
  - [x] Reviewed resource transaction ordering and interrupted cooking behaviour; failed operations preserve both inventory and world stock, and raw fish remains owned until cooked output commits.
  - [x] Reviewed Android ABI handling: unsupported LiteRT-LM inference is gated before provider use and the deterministic language fallback remains available; automated test covers unsupported and supported provider states.
  - [x] Reviewed the APK verification gate for exact source SHA, versionCode/versionName, debug certificate, both Android ABIs/native libraries, embedded model SHA-256, APK SHA-256 and artifact upload.
  - [x] Full Godot 4.8 validation passed on the reviewed head; no outstanding critical code defect was identified in this review.
- Evidence score: **69/100 (69%)**:
  - Authoritative state map and invariant evidence: **10/10** — state ownership/persistence ledger complete and linked to focused regression evidence.
  - Deterministic advancement: **14/20** — 60-second versus sixty 1-second partitioning, 10-second versus two 5-second chunks, offline debt/restart and saved RNG continuation are covered; exhaustive 300-second catch-up equivalence and repeated long-run save/load replay remain open.
  - Survival correctness: **16/20** — rate reference matrix, exact critical-threshold integration, invalid deltas, terminal death/no-resurrection, offline death checkpoint and coherent alive/unconscious/dead snapshots pass; recovery and grace-period boundary matrix remains open.
  - Action preconditions/outcomes/retry: **7/15** — reach enforcement and key mutation paths are covered; comprehensive stale-target and retry/replan outcome coverage remains open.
  - Resource/inventory conservation: **12/15** — capacity, malformed counts, harvest/collection/fishing/cooking/material transformation and interrupted-cooking conservation are covered; broader cross-system save/reload transaction matrix remains open.
  - Inherited regressions/Godot 4.8 validation: **10/10** — all 24 validation steps passed on exact reviewed head.
  - Fresh exact-head Android APK: **0/10** — packaging and independent artifact verification are now authorised to start but are not yet complete.
- The APK workflow must run from the exact reviewed source commit and independently verify the debug certificate, version 0.27.0/code 28, arm64-v8a and armeabi-v7a native libraries, embedded model digest, source SHA and APK checksum. A skipped, cancelled, stale-head or partial run earns no APK points.
- Sprint remains **incomplete** until the exact-head APK artifact is successfully built and verified. Critical deterministic and survival residuals remain documented; do not inflate the score or claim full correctness beyond tested cases.
- Owner-device acceptance remains separate and is not authorised. PR #34 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or installation.


## Continuation checkpoint — 2027-01-02 02:04 UTC

- Reviewed application-code/test head: `622ff9db19d00caaadbe77c17981c00a7cb40230`. Subsequent commits through `33fdeabe7432281e138a6980d30977fffb9885f2` are documentation-only.
- Exact-head Godot 4.8 validation passed: push run [53233158635](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53233158635) and pull-request run [53233162885](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53233162885). All 24 validation steps passed.
- New verified evidence since the previous checkpoint:
  - 300 seconds advanced in one simulation interval matches sixty 5-second chunks; restoring a saved RNG state reproduces the next decision value.
  - Stale/missing water and food targets do not fabricate inventory; water enters a bounded retry and stale food travel triggers a bounded replan.
  - Player inventory is captured/restored in the Gen26 snapshot. Player and Frank object release/drop/throw and material transformation paths persist object state with the shared snapshot.
  - Successful fishing-spot collection immediately checkpoints actor inventory. Gen20 reload tests verify fruit/freshwater depletion in the Gen19 registry and Gen26 snapshot, then verify automatic restoration after a real main-scene reload.
  - Interactable restoration is deferred until the dynamically built world manager is ready; the merged registry is reapplied after Gen26 snapshot restore so already-instantiated interactables receive the authoritative stock values.
  - The Gen19 fresh-world regression now clears known Gen26 save files, isolating it from earlier tests in the same CI job.
  - Unsupported LiteRT-LM native inference is gated by runtime ABI support; the deterministic language fallback remains available on the other packaged ABI.
- Deep-review checklist:
  - [x] Reviewed cumulative application diff, current PR head/base and approval boundaries.
  - [x] Removed temporary diagnostic prints/manual repair calls; retained strict automatic reload assertions.
  - [x] Verified survival reference-rate matrix, critical-threshold integration, invalid deltas, terminal death and no-resurrection.
  - [x] Verified 300-second/5-second partition equivalence, saved RNG continuation and bounded offline catch-up/restart.
  - [x] Verified missing/stale target retry/replan, interaction range enforcement and no resource fabrication.
  - [x] Verified resident/player inventory snapshots, object transforms, fishing collection checkpoint and Gen20 world-resource reload.
  - [x] Verified inherited Gen16–Gen26 regressions, Gen23 graphics and all Gen27 focused tests on the exact application-code head.
  - [x] Reviewed APK gate for exact source SHA, package/version metadata, debug certificate, both Android ABIs/native libraries, embedded model digest, APK checksum and artifact upload.
  - [ ] Exact-head APK artifact and its independent verification are still pending this checkpoint.
- Evidence score: **78/100 (78%)**:
  - Authoritative state map and invariant evidence: **10/10**.
  - Deterministic advancement: **18/20** — 60-second/1-second and 300-second/5-second partition equivalence, offline debt/restart and RNG continuation pass; exhaustive repeated long-run save/load replay remains open.
  - Survival correctness: **16/20** — rate matrix, threshold integration, invalid deltas, terminal death/no-resurrection, offline death checkpoint and coherent status snapshots pass; recovery/pass-out grace-period boundary matrix remains open.
  - Action preconditions/outcomes/retry: **10/15** — reach enforcement, missing/stale target recovery, bounded retry/replan and no fabricated resource pass; broader action-outcome coverage remains open.
  - Resource/inventory conservation: **14/15** — capacity, malformed counts, harvesting/fishing/cooking/material transformation, player/resident inventory persistence and Gen20 reload checks pass; cross-file crash atomicity remains a documented limitation.
  - Inherited regressions/Godot 4.8 validation: **10/10** — all 24 steps passed on the exact application-code head.
  - Fresh exact-head Android APK: **0/10** — this documentation commit triggers the final APK workflow; award no points until the artifact is verified.
- **Resource persistence limitation:** the Gen19 world registry and Gen26 actor/world snapshot are written sequentially. Normal reload and matching persisted values are tested, but a process kill in the narrow interval between those writes is not covered by a transaction journal. Do not claim cross-file crash atomicity.
- This commit triggers the fresh Gen27 Android debug APK workflow from the exact resulting source SHA. Verify its completed run and artifact before considering the sprint complete. A skipped, cancelled, stale-head or partial run earns no APK points.
- PR #34 remains draft/open/unmerged. Owner-device acceptance remains separate. No production signing, merge, release, publication, deployment or installation.


## Schema-3 transaction and final-build checkpoint — 2027-01-02 02:20 UTC

- Latest application-code/test head: 85381234550b97d6280e1da4add99f17a5a50578. Documentation updates through cd2126088f7e1386d9e4bc50e6952a9c85cfe86d do not alter application code.
- Exact application-head Godot 4.8 validation passed: push run [53234784195](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53234784195) and PR run [53234787665](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53234787665). The latest documentation-updated head also passed [53234966476](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53234966476).
- **Resource transaction atomicity is now covered and implemented:**
  - Gen26 snapshot schema 3 carries the shared actor-inventory/world-object commit and an authority marker.
  - world_state_manager.save_interactable() and save_object() commit the Gen26 snapshot before advancing the legacy Gen19 registry mirror.
  - If the snapshot commit fails, the registry mirror is not advanced. If the mirror write fails after snapshot success, schema-3 restore prefers the snapshot, reapplies interactable state and repairs the mirror.
  - Schema-1 and schema-2 snapshots merge the latest legacy registry once during migration, then promote to schema 3.
  - The Gen20 main-scene regression injects both failure directions and verifies that a fresh process restores the committed fruit stock and repairs the stale registry.
- Deep-review checklist additions:
  - [x] Verified schema-1 and schema-2 migration to schema 3 with backup preservation.
  - [x] Simulated Gen19 mirror-write failure after a successful Gen26 commit; verified reload restores the committed world state and repairs the mirror.
  - [x] Simulated Gen26 snapshot-promotion failure; verified the Gen19 mirror does not advance.
  - [x] Re-ran the complete inherited and Gen27 validation suite on the exact application head; all 24 steps passed.
  - [ ] Fresh exact-head Android APK from the schema-3 code line remains pending.
- Evidence score: **79/100 (79%)**:
  - Authoritative state map and invariant evidence: **10/10**.
  - Deterministic advancement: **18/20** — 60-second/1-second and 300-second/5-second partition equivalence, offline debt/restart and RNG continuation pass; exhaustive repeated long-run save/load replay remains open.
  - Survival correctness: **16/20** — rate matrix, threshold integration, invalid deltas, terminal death/no-resurrection, offline death checkpoint and coherent status snapshots pass; recovery/pass-out grace-period boundary matrix remains open.
  - Action preconditions/outcomes/retry: **10/15** — reach enforcement, missing/stale target recovery, bounded retry/replan and no fabricated resource pass; broader action-outcome coverage remains open.
  - Resource/inventory conservation: **15/15** — capacity, malformed counts, harvesting/fishing/cooking/material transformation, resident/player inventory persistence, world reload and both cross-file commit-failure directions pass.
  - Inherited regressions/Godot 4.8 validation: **10/10** — all 24 steps passed on the exact application head.
  - Fresh exact-head Android APK: **0/10** — the previous candidate from 722b1 is superseded by schema 3 and earns no points for this code line.
- This commit triggers the fresh Gen27 Android debug APK workflow from the exact resulting source SHA. Verify the completed run and artifact before awarding the final 10 points.
- PR #34 remains draft/open/unmerged. Owner-device acceptance remains separate. No production signing, merge, release, publication, deployment or installation.


## Exact-head APK and sprint closeout — 2027-01-02 02:27 UTC

- Final package source SHA: 6b68a4f86f7203bf94fb1f42e3aecdfa0c22b82d. This commit contains the final Gen27 plan and schema-3 transaction evidence; application code is the previously validated head 85381234550b97d6280e1da4add99f17a5a50578.
- Exact-head Godot 4.8 validation passed: push [53235122994](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53235122994) and PR [53235125745](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53235125745).
- Exact-head Android debug APK workflow passed: [53235123014](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53235123014). Artifact ID: 18440172871. The earlier 722b1 APK is superseded and must not be used.
- Package verification:
  - Package ID: com.pearemichael.godotfrankensteinengine
  - Version: 0.27.0, versionCode 28
  - Minimum SDK 24; target SDK 35
  - Both arm64-v8a and armeabi-v7a included
  - Android Debug certificate verified with APK Signature Scheme v2
  - LiteRT-LM JNI is packaged for arm64; the 32-bit ABI uses the deterministic fallback path
  - Embedded model SHA-256: ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37
  - APK SHA-256: ece6c1b4ca8e8f371c0f3cb68c3eea8d43a598f13441f99c8bd0bef5bfee374e
  - APK size: 301840701 bytes
- Final weighted evidence score: **89/100 (89%)**:
  - Authoritative state map and invariant evidence: **10/10**.
  - Deterministic advancement: **18/20** — 60-second/1-second and 300-second/5-second partition equivalence, offline debt/restart and RNG continuation pass; exhaustive repeated long-run save/load replay remains open.
  - Survival correctness: **16/20** — rate matrix, threshold integration, invalid deltas, terminal death/no-resurrection, offline death checkpoint and coherent status snapshots pass; recovery/pass-out grace-period boundary matrix remains open.
  - Action preconditions/outcomes/retry: **10/15** — reach enforcement, missing/stale target recovery, bounded retry/replan and no fabricated resource pass; broader action-outcome coverage remains open.
  - Resource/inventory conservation: **15/15** — capacity, malformed counts, harvesting/fishing/cooking/material transformation, resident/player inventory persistence, world reload and both cross-file commit-failure directions pass.
  - Inherited regressions/Godot 4.8 validation: **10/10** — all 24 steps passed on the exact application head.
  - Fresh exact-head Android APK: **10/10** — exact source SHA, package metadata, debug signature, ABIs/native libraries, model digest, APK checksum and artifact upload verified.
- **Build and CI gate complete.** Remaining 11 points are coverage gaps, not failed current tests. Physical-device install/startup/performance/visual acceptance remains a separate owner gate.
- PR #34 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or installation.


## Owner-approved 70-minute continuation sprint — 2027-01-02 02:29:47 UTC

- Owner started the prepared 70-minute Gen27 continuation sprint and approved all remaining safe, in-scope work. Sprint window: 02:29:47–03:39:47 UTC. This supersedes the earlier 60-minute execution note; no acceptance criteria or protected boundaries are reduced.
- Starting evidence checkpoint: 89/100 from the previous closeout. Because this continuation changed application code, the previous APK's 10 points no longer apply to the new code line; the comparable starting score was 79/100 until a fresh exact-head APK is verified.
- Starting PR head: 259486e6ef074d09cac09dd369b968eb766f198d.
- New implementation finding: the pass-out grace clock previously reached zero but the pass-out eligibility branch was skipped until the following frame. The transition is now evaluated immediately after the clock decrement, removing a one-frame timing discrepancy at the exact boundary.
- New regression coverage added:
  - Recovery immediately before and exactly at the six-second unconscious-duration boundary.
  - Continued protection before grace expiry and pass-out on the exact 30-second grace-expiry step.
  - Failed food action leaves inventory and success memory unchanged; successful action commits exactly one fruit and records one success.
  - Twenty-four repeated 300-second persistence checkpoints (7,200 simulated seconds), round-tripping survival state and RNG continuation through ConfigFile at every boundary.
- Implementation commits: f3ca333f2d146ca23adfbb2e17691a9b0d987a44 (grace expiry fix), 1c5d39e2e69008c14fc4cabe35001be6ba56ce63 (survival/action boundary tests), a43569faaf2327d2eca941e576c4a33f7eca7eaf (test fixture), f2445419e2f3abd8e01c22db4f76a2716e904079 (repeated save/load replay), db453c31569aebccf7f3db35515d8795bc8c8ea4 (validation workflow generation label).
- Exact-head Godot 4.8 validation run 53236167111 was pending at this checkpoint. No new acceptance points are awarded until its complete result is inspected.
- The APK workflow remains gated behind successful validation and the protected final deep review. Any APK must be built from the exact final source/documentation commit and independently verified. Physical-device acceptance remains an owner action.
- PR #34 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or installation.


## Continuation validation and deep-review checkpoint — 2027-01-02 02:38 UTC

- Latest source/test head: `22de83db0ad6feca33ffcbed7716b63f6f07cf22`.
- Full Godot 4.8 validation passed on this exact head: push workflow [53236831883](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53236831883). All 24 inherited and Gen27 steps passed, including main-scene smoke, Gen16–Gen26 regressions, deterministic graphics, Gen27 simulation replay, resource transactions and survival/action outcome tests. No script/runtime errors were reported.
- The earlier validation run [53236167111](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53236167111) failed only because the workflow still expected the previous test success-marker text after the test output was expanded. The workflow marker was corrected; this was not a simulation assertion failure. The later exact-head run above passed.
- New deterministic evidence: 24 successive 300-second simulation periods (7,200 simulated seconds) with ConfigFile save/reload at each checkpoint and exact RNG continuation comparison. The survival model state, needs and stamina matched the uninterrupted reference at every checkpoint.
- New survival evidence: exact six-second unconscious recovery boundary; exact 30-second grace-period expiry; no repeated pass-out before grace expiry; recovery of critical needs during grace prevents a stale pass-out at expiry. A one-microsecond timer tolerance prevents floating-point residue from delaying boundary transitions by one frame.
- New action evidence: failed food collection leaves inventory and success memory unchanged; successful collection commits one fruit exactly once, clears the target and records one success experience. Existing resource tests continue to cover harvest, fishing, cooking, capacity and material-transformation failure/success contracts.
- Deep review completed against the continuation diff: authoritative object release is saved to the shared Gen26 snapshot; simulation time is sanitized at the resident boundary; zero-health death remains terminal; action success follows authoritative mutation; no temporary diagnostic output remains; CI success markers match the expanded test output.
- Evidence score: **90/100 (90%)** before the fresh APK. Breakdown: authoritative state/invariants 10/10; deterministic progression/replay 20/20; survival correctness 20/20; action outcomes 15/15; resource/inventory conservation 15/15; inherited Godot 4.8 regressions 10/10; fresh exact-head Android APK 0/10 pending.
- The previous APK from run 53235123014 (source/package commit 6b68a4f86f7203bf94fb1f42e3aecdfa0c22b82d) predates continuation application-code changes and is not valid for this code line. Do not reuse it or award its former 10 points.
- Non-blocking observation: the Gen27 resource-transaction test reports two ObjectDB instances leaked at test-process exit; all its assertions pass. No production runtime leak is established by this test-harness warning.
- The dedicated Android debug APK may now be triggered from the final documentation/package commit. It must independently verify exact source SHA, package ID/version/version code, debug certificate, both ARM ABIs, native-library layout, embedded model digest, APK checksum and uploaded artifact. Physical-device acceptance remains an owner action.
- PR #34 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or installation.


## Final continuation checkpoint — 2027-01-02 02:45 UTC

- Final source/package head: `bcb9c071a7d4d87a4679031c10ff938b0e104dba`.
- The latest exact-head PR validation passed all 25 checks: [53237081740](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53237081740). The latest exact-head Android packaging workflow passed: [53237077068](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53237077068). The push packaging job completed successfully with 20/20 steps.
- New action-outcome coverage verifies failed water collection changes neither inventory nor success memory; successful water collection commits exactly one unit and records one success; drinking without carried water fails safely, schedules retry, and does not restore hydration or record success; successful drinking consumes exactly one water unit, restores hydration and records one success.
- New tests and float-safe survival boundary changes are included in the exact source head. The preceding full Godot 4.8 validation run [53236831883](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53236831883) passed all 24 inherited and Gen27 checks on source head `22de83db0ad6feca33ffcbed7716b63f6f07cf22`; subsequent exact-head PR validation passed on `bcb9c071a7d4d87a4679031c10ff938b0e104dba`.
- Android artifact ID: `18441515715`, run [53237077068](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53237077068). Artifact source-commit manifest equals the exact head above.
- APK: `Gen27-Godot-Frankenstein-Engine.apk`; package ID `com.pearemichael.godotfrankensteinengine`; version `0.27.0`; versionCode `28`; min SDK `24`; target SDK `35`; ABIs `arm64-v8a` and `armeabi-v7a`.
- APK SHA-256: `2de95711c4e669f7bbbf8e450547dbe3a2f81ba4d97bd2ff283c685f4143989b`; APK size `301849000` bytes. Embedded model SHA-256: `ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37`.
- APK signature independently verifies with APK Signature Scheme v2 and Android Debug certificate (not a production signing identity). Native libraries include arm64 LiteRT-LM JNI; 32-bit ABI omits LiteRT-LM JNI and retains the deterministic fallback-compatible native layout.
- Evidence score: **100/100 (100%)** for the prepared Gen27 engineering/CI acceptance points: authoritative state/invariants 10/10; deterministic progression/replay 20/20; survival correctness 20/20; action preconditions/outcomes/retry 15/15; resource/inventory conservation 15/15; inherited Godot 4.8 regressions 10/10; fresh exact-head Android debug APK 10/10.
- Remaining owner-device acceptance is separate and not included in the 100-point engineering score. User has not authorised installation. PR #34 remains draft/open/unmerged. No production signing, merge, release, publication or deployment.
