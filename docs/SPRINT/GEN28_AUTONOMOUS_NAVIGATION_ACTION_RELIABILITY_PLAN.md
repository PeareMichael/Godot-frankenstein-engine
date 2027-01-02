# Gen 28 — Autonomous Navigation and Action Reliability

**Status:** Started by explicit owner instruction on 2027-01-02; active execution checkpoint is authoritative for current progress.  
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

## Pre-sprint technology and open-source review (2027-01-02)

**Review status:** Desk research complete; implementation compatibility and scene-level prototype remain sprint work. No external dependency is approved or added by this review.

### 1. Godot-native navigation — preferred implementation candidate

Primary sources:
- Godot 4.8, Using NavigationAgents: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationagents.html
- Godot 4.8, Using NavigationMaps: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationmaps.html
- Godot 4.8, NavigationPathQueryParameters3D: https://docs.godotengine.org/en/4.8/classes/class_navigationpathqueryparameters3d.html
- Godot 4.8, NavigationPathQueryObjects: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationpathqueryobjects.html

Findings:
- `NavigationAgent3D` provides path queries and path-following state; the parent actor remains responsible for movement. This fits the existing `CharacterBody3D` authority and preserves physics/collision as the only movement authority.
- `NavigationRegion3D`/navigation meshes describe traversable geometry. The native system is the appropriate first candidate for a real route around static world obstacles, unlike local ray steering.
- `get_next_path_position()` must be advanced once per physics frame while a path is active. Do not call it after navigation has finished.
- A path queried before navigation-map synchronisation can appear empty. Wait for the map-changed/synchronisation condition or defer the initial query.
- Repeated target/path updates and unsuitable `path_desired_distance` / `target_desired_distance` values can cause path churn, jitter, backtracking or repath loops. Set a target when it changes, not every frame; tune distances to actor speed and mesh scale.
- Native avoidance is optional and separate from static pathfinding. RVO avoidance does not make a route through static geometry; do not enable it for a single resident without a demonstrated need.
- For this generation, use the higher-level agent first. Direct `NavigationServer3D.query_path()` with `NavigationPathQueryParameters3D` is a fallback only if profiling or required query control proves the node insufficient.

Decision: **Build on Godot-native navigation; do not introduce a third-party pathfinding library.** This avoids native extension binaries, extra Android ABI packaging, licensing and upgrade burden while aligning to the pinned Godot 4.8 runtime. Verify on the actual project scenes and export configuration during the sprint.

### 2. Existing Gen28 local steering helper — retain only as a bounded fallback if justified

Current branch files inspected:
- `scripts/autonomous_navigation_steering.gd`
- `tests/gen28_navigation_steering_test.gd`
- `scripts/autonomous_resident.gd`

The helper uses direct ray tests and five deterministic candidate directions. Its own header correctly says it is not global pathfinding. The current test verifies a local detour, a clear corridor, a fully blocked local corridor and invalid-target safety; it does not prove that Frank can traverse a complete route around a meaningful obstacle or reach and interact with the target.

Risk: a locally clear candidate can lead into a dead end or oscillation. Do not present this helper as the completed navigation solution. The sprint must compare it against a native navigation-mesh vertical slice. Keep it only if it serves a clearly bounded fallback/test role without competing with the native route authority; otherwise remove/replace it with regression evidence.

### 3. Open-source candidate review

**LimboAI** — https://github.com/limbonaut/limboai  
- MIT-licensed; upstream README advertises Godot 4.8 support in the 1.9.x line.
- Provides behaviour trees, hierarchical state machines, GDScript task support, editor/debugger and unit-tested components.
- It is a C++ GDExtension or engine module, so Android packaging, native ABI coverage, release pinning and runtime/memory costs require explicit validation.
- It addresses behaviour orchestration, not geometric pathfinding or authoritative interaction completion.
- Decision: **do not add to Gen28**. It is a possible Gen29 research candidate only; Gen29 must independently reassess current release, licence, target-device support and net benefit before adoption.

Other general-purpose A*/steering/behaviour-tree packages were not selected because the current need is a Godot-native 3D navmesh route with collision-authoritative movement, not a separate graph engine or cognition framework. Reopen this decision only if a measured requirement cannot be met natively.

### 4. Android, performance, security and dependency assessment

- Godot-native navigation avoids introducing third-party native libraries or additional ABI packaging into the Android export. This is the lowest integration-risk option for the Android 8.1 / Xperia L3 target, but it is not a substitute for actual export and device validation.
- Keep navigation queries event-driven and bounded: update target on meaningful target/goal change, avoid full path queries every rendered frame, and record query/repath counts in deterministic tests or diagnostics.
- Keep movement in `CharacterBody3D` physics; navigation supplies a next path position/direction only. Never teleport or bypass collision.
- Keep navigation mesh data small and scoped to actual walkable world geometry. Do not bake or rebuild meshes continuously at runtime for this single-agent feature.
- No external runtime dependency is introduced, so there is no new licence, supply-chain, permission, privacy or native-binary attack surface from a navigation package.
- CI/headless tests prove deterministic logic and export integrity only; owner-device runtime/performance acceptance remains separate.

### 5. Required sprint prototype and decision gate

Before committing to a final navigation implementation:
1. Inspect actual world/scene geometry, collision layers, actor capsule/footprint, floor surfaces and spawn timing.
2. Build a minimal native navigation-mesh route around one static obstacle in a representative scene.
3. Move Frank using the returned next path position through existing `CharacterBody3D` physics and collision.
4. Verify map synchronisation, reachable and unreachable targets, target moved/removed, stale path, no-progress detection and bounded re-path.
5. Verify arrival is only a navigation milestone; interaction must independently revalidate target identity, range/line-of-sight and affordance, then commit authoritative effects exactly once.
6. Measure path query/repath frequency and confirm there is no per-frame target reset or navigation-mesh rebuild.
7. Compare with the existing local steering helper. Record the decision and evidence; do not add a plugin unless the native prototype fails a defined acceptance criterion and a candidate demonstrates net benefit.

### 6. Research sources

- Godot 4.8 NavigationAgents: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationagents.html
- Godot 4.8 NavigationMaps: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationmaps.html
- Godot 4.8 NavigationPathQueryParameters3D: https://docs.godotengine.org/en/4.8/classes/class_navigationpathqueryparameters3d.html
- Godot navigation path query objects: https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationpathqueryobjects.html (stable documentation; verify exact APIs against pinned 4.8 before use)
- LimboAI upstream and licence: https://github.com/limbonaut/limboai
- LimboAI documentation: https://limboai.readthedocs.io/en/stable/

## 70-minute execution cadence

- **00–07 — Orient and protect:** inspect the Gen27 predecessor head, trace one real supported autonomous task end to end, map movement/physics/navigation/target/interaction owners and existing tests; inspect the existing ray-steering helper and its unproven limits.
- **07–17 — Contract and test design:** prototype the native NavigationAgent3D route in a representative scene; verify map synchronisation and physics ownership; define canonical action lifecycle, bounded recovery and test scenarios.
- **17–48 — Implement:** build the smallest coherent native-navigation vertical slice; integrate target validation, progress/stuck detection, authoritative interaction completion and action-state persistence; add deterministic tests alongside code.
- **48–60 — Verify and harden:** run end-to-end obstacle traversal, unreachable/stale-target, stuck recovery, success/failure/interruption and save/restore tests plus inherited regression subset; fix defects without weakening constraints.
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

The PR remains draft and unmerged. The sprint is active under the execution checkpoint. No protected action is authorised.


Execution note (2027-01-02): The current validation and APK workflows must run against the final sprint head; no acceptance points are awarded from code inspection alone.
