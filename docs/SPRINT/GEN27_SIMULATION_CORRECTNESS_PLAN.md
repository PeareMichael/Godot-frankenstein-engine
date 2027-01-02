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
