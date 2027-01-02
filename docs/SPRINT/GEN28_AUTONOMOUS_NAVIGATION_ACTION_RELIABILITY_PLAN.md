# Gen 28 — Autonomous Navigation and Action Reliability

**Status:** Prepared; sprint has not started.  
**Sprint:** 70 minutes / 100 evidence-weighted acceptance points.  
**Branch:** `feature/gen28-autonomous-navigation-action-reliability`  
**Base:** Gen27 candidate PR #34 head `aa890bd5f09c2ee7be40dcb6abc5a16c28944343`.  
**Engine:** Godot 4.8, GL Compatibility, Android-first.  
**Required delivery:** Fresh Android debug APK built from the exact final application-code commit and independently verified.

## Mission

Make Frank reliably translate an intention into a feasible, observable and genuinely completed action in the actual world. Connect target selection, navigation, movement, interaction, authoritative world mutation, recovery and truthful status through one traceable action lifecycle.

This generation builds on Gen27's simulation correctness and action/state contracts. It does not add new action categories; it makes existing supported autonomous tasks reliable.

## Preserved invariants and boundaries

- Preserve the Gen25 accepted forward baseline and all inherited Gen16–Gen27 functionality and regression coverage.
- Gen27 is the immediate predecessor candidate; do not merge PR #34 or silently change its status.
- Simulation systems remain authoritative. Cognition may propose/select; validated simulation systems alone execute world mutations.
- Preserve the natural/environmental-resource-only new-world invariant. No starter house, shelter, camp, settlement, tools or supplies.
- Preserve Godot 4.8, GL Compatibility, Android package identity, existing save compatibility and both ARM ABIs.
- No production signing, merge, release, publication, deployment or owner-device installation. Physical-device acceptance remains owner-controlled.
- A successful action must be evidenced by its authoritative world/inventory/needs effect, not by animation, intent, an optimistic status label or a completed timer.
- No unsupported capability may be represented as working.

## 70-minute execution cadence

- **00–05 — Orient and protect:** inspect the Gen27 predecessor head, trace one real supported autonomous task end to end, map movement/physics/navigation/target/interaction owners and existing tests.
- **05–15 — Contract and test design:** define the canonical action record and lifecycle transitions; establish bounded timeout/retry/recovery and cancellation rules; select representative test scenarios.
- **15–48 — Implement:** make the smallest coherent changes to target validation, navigation progress/stuck detection, authoritative interaction completion and action-state persistence; add tests alongside code.
- **48–60 — Verify and harden:** run focused success/failure/interruption tests, inherited regression subset and save/restore checks; fix defects without weakening constraints.
- **60–70 — Delivery evidence:** run full Godot 4.8 validation and trigger fresh exact-head Android packaging; verify package/version, signature type, model digest, ARM64 and ARMv7 contents, artifact checksum and source SHA. If pipelines extend beyond the window, continue verification in a clearly labelled follow-on session; do not claim completion early.

The 70 minutes is an engineering timebox, not permission to skip acceptance or evidence.

## Implementation scope

### 1. Reconnaissance and canonical action lifecycle
- Audit existing movement, collision, navigation, interaction range, resource targeting and action execution before introducing or replacing systems.
- Define one canonical action record containing: stable action ID, goal, target stable ID, preconditions, status, phase, start time, timeout/retry budget, result and cancellation reason.
- Route supported autonomous tasks through this lifecycle; prevent incompatible concurrent actions from controlling movement or mutating the same target.
- Keep transitions explicit and diagnosable.

### 2. Target validity and navigation
- Validate target existence, current state, reachability and relevant preconditions before committing to a goal.
- Use the existing Godot-compatible navigation/physics architecture; avoid heavyweight dependencies without measured need.
- Respect actual world geometry, collision and interaction constraints. Do not bypass obstacles or use omniscient shortcuts.
- Track genuine displacement/progress and distinguish being stuck from legitimate waiting or slow movement.

### 3. Bounded recovery and truthful completion
- Recover within a finite budget: re-path, choose a safe alternate approach, abandon a stale target, or report blocked/failed.
- Removed, depleted, invalid, unreachable and stale targets must terminate or recover without endless retries.
- Interaction checks must enforce authoritative distance, line-of-sight or other existing relevant preconditions.
- Successful gathering and other existing supported actions commit their world/inventory effects exactly once before reporting success.
- Failed/cancelled actions must not partially consume resources, fabricate inventory, or claim completion.

### 4. Persistence, interruption and status
- Persist action state safely through the Gen26 snapshot contract.
- On restore, revalidate target identity, target state and preconditions. Resume only when safe; otherwise cancel with a recorded reason.
- Test interruption/save/load during each supported action phase.
- Ensure HUD activity, target, phase, failure and completion labels reflect the canonical lifecycle rather than a parallel approximation.

### 5. Regression and Android delivery
- Add deterministic scenarios for reachable and blocked targets, obstacles, removed/depleted targets, stale goals, no-progress movement, legitimate waiting, cancellation and save/load interruption.
- Every supported action included in this generation must have success, failure and interruption/recovery coverage.
- Run the complete inherited Gen16–Gen27 regression suite and Godot 4.8 validation.
- Build a fresh Gen28 Android debug APK from the exact final application-code commit. Verify package identity, version/version code, min/target SDK, temporary debug signature, embedded model digest, ARM64 and ARMv7 ABIs/native libraries, artifact checksum and source SHA.
- Device installation, visual review, performance and thermal acceptance remain separate owner-controlled checks.

## 100-point evidence-weighted acceptance model

| Area | Points |
|---|---:|
| Canonical action record and lifecycle used by supported tasks | 15 |
| Target validation, reachable navigation and collision/interaction constraints | 20 |
| Stuck detection, bounded retry/recovery and stale-target handling | 15 |
| Authoritative action outcomes; no false success or partial side effects | 15 |
| Save/load, interruption, safe resume/cancel and recorded reasons | 10 |
| Truthful HUD/diagnostics integration | 5 |
| Focused scenarios plus full inherited Gen16–Gen27 Godot 4.8 regression | 10 |
| Fresh exact-head Android APK and independent artifact verification | 10 |
| **Total** | **100** |

Award points only for passing, attributable evidence on the stated commit. Critical failures in collision/precondition enforcement, false completion, resource duplication/loss, unbounded retry, persistence corruption, inherited regressions or exact-head APK delivery block completion regardless of the numeric score. Distinguish passed, failed, blocked, not run and deferred; never award points for a placeholder or documentation-only assertion.

## Required scenario matrix

- Valid reachable target: approach, satisfy interaction preconditions, commit expected world/inventory effect exactly once.
- Obstacle or unreachable target: detect lack of progress, bounded re-path/recovery, then success or explicit failure.
- Removed, depleted or stale target: no fabricated effect; abandon/replan within bounded retries.
- Invalid range/preconditions: no world or inventory mutation and no success status.
- Legitimate waiting/slow movement: do not misclassify as stuck solely because a timer elapsed.
- Competing actions: only one compatible action controls movement or mutates a target at a time.
- Cancellation and timeout: terminate with a reason and no partial side effects.
- Save/load during each supported lifecycle phase: safely resume after revalidation or cancel with a recorded reason.
- HUD/diagnostics: current action, target, phase and outcome match authoritative state.
- Repeatable fixtures: identical inputs and seeded state produce equivalent supported outcomes.

## Explicit exclusions

- No new crafting, building, combat, social or scientific actions.
- No major cognition/learning redesign (Gen29).
- No Android-wide performance/thermal instrumentation programme (Gen30), beyond correctness checks necessary for Gen28.
- No expandable scientific-world framework (Gen31).
- No animation-driven success, omniscient navigation, multiplayer or remote pathfinding.
- No renderer/engine replacement or unrelated UI redesign.

## Deferred-work policy for Gen32

Move unnecessarily time-consuming, nonessential engineering work out of Gen27–Gen31 and into Gen32's dedicated consolidation/deferred-work scope, so these generations prioritise working features and verified Android APKs. Do not defer essential correctness, safety/security, build integrity, compatibility, regression coverage, persistence integrity, or work required for Gen28 features to function. Record every deferral explicitly in Gen32's deferred-work register with rationale, impact, dependency and evidence needed to close it. No deferral may conceal a failed or untested acceptance criterion.

## Completion gate

Gen28 is complete only when:
1. Every supported action in scope has success, failure and interruption/recovery tests.
2. Valid reachable targets complete under real collision and interaction constraints.
3. Invalid, unreachable, stale, removed and depleted targets recover or terminate within bounded retries.
4. Successful effects commit exactly once; failures/cancellations produce no false completion or partial mutation.
5. Action state restores safely or cancels with a recorded reason.
6. HUD/diagnostics match the canonical lifecycle.
7. Full inherited regression passes.
8. A fresh exact-final-head Android APK is independently verified and accessible.

The PR remains draft and unmerged. The sprint is prepared only; no implementation has started and no protected action is authorised.
