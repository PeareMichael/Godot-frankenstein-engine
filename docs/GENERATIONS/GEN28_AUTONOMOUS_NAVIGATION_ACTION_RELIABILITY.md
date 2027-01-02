[Shared rules and approvals are governed by the [Development Constitution](../DEVELOPMENT_CONSTITUTION.md). This file defines only Gen 28-specific scope and acceptance criteria.]

# Gen 28 — Autonomous Navigation & Action Reliability
**Duration:** 70-minute focused sprint.

## Objective
Make Frank reliably navigate to and complete a small set of real world interactions, or terminate with a bounded, explicit failure reason.

## Scope
- Add a replaceable navigation adapter between goal/action selection and movement.
- Prefer Godot 4.8 NavigationServer3D/NavigationRegion3D/NavigationAgent3D where compatible; validate walkable coverage.
- CharacterBody3D physics remains the sole movement/collision authority; navigation supplies direction/velocity and never teleports.
- Define lifecycle: selected, validating, travelling, interacting, verifying, completed, failed, cancelled.
- Revalidate target identity, reachability, affordance and distance before interaction.
- Add bounded retry/backoff and deterministic recovery/abandonment for blocked, unreachable, moved or removed targets.
- Detect stuck travel from progress and expose failure reasons to cognition.
- Preserve player controls and shared interaction contract.

## Execution
Inspect movement/action code; choose one representative resource interaction; define adapter/lifecycle contract; implement the smallest reliable vertical slice; test obstacle, unreachable target, target changes, stuck recovery and cancellation; run inherited regressions; review path-query cost and physics safety.

## Acceptance
- [ ] Frank reaches at least one real interaction target around an obstacle using a valid path.
- [ ] Actor physics remains authoritative.
- [ ] Invalid/unreachable/removed targets terminate with explicit reason.
- [ ] Interaction is complete only after world state confirms the change.
- [ ] Stuck travel has bounded recovery/retry/abandonment.
- [ ] Navigation queries are not needlessly repeated every frame.
- [ ] Gen 27 simulation, survival, player movement, interaction and cognition regressions pass.
- [ ] Exact-final-commit Android APK built; integrity/readiness verified.
- [ ] Evidence, limitations and Gen 29 handoff recorded.

**Hard gates:** no infinite task loops, false success, physics bypass or unbounded retries.

**Defer to Gen 32:** multi-agent crowds, advanced group movement, full planner rewrite, new animation/content, expensive avoidance without evidence and broad navigation refactoring. Do not defer defects that make the selected feature unusable.
