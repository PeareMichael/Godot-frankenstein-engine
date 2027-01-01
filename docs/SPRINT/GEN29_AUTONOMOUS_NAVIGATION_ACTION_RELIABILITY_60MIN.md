# Gen29 — Autonomous Navigation & Action Reliability

**Duration:** 60 minutes.  
**Primary objective:** Replace fragile direct-to-target steering for Frank's core tasks with a reliable, observable navigation/action loop while preserving the existing actor and interaction contracts.

## Why this generation exists

Frank currently uses direct vector steering and a stuck-travel watchdog. This is a useful prototype but it does not provide robust obstacle-aware routing, unreachable-target handling or a complete action lifecycle. The first goal is not sophisticated pathfinding; it is reliable completion or honest failure for a small set of tasks.

## 60-minute execution

| Time | Work |
|---|---|
| 0–6 | Inspect resident goal selection, movement, collision, world geometry, target affordances and travel watchdog. |
| 6–12 | Select one representative task and define action lifecycle states and navigation contract. |
| 12–34 | Implement a narrow navigation adapter and robust travel/action state transitions. |
| 34–45 | Add obstacle, unreachable target, target moved/deleted and stuck recovery tests. |
| 45–55 | Run movement/action + inherited regression; profile path query frequency. |
| 55–60 | Deep review, evidence and Gen30 handoff. |

## In scope

- A replaceable navigation adapter between Frank's cognitive goal/action selection and physical movement.
- Use the current navigation mesh/regions if present; if absent, add the smallest valid NavigationRegion3D bake for the existing island and prove it covers only walkable ground.
- Evaluate Godot 4.8 NavigationAgent3D for pathfinding and path following. Keep avoidance disabled for the single-agent case unless measurements show a concrete need; avoid treating avoidance as pathfinding.
- Keep actor movement under the existing CharacterBody3D physics controller. Navigation returns desired direction/velocity; it must not teleport or directly own actor physics.
- Define action lifecycle: selected, validating, travelling, interacting, verifying outcome, completed, failed, cancelled.
- Revalidate target identity, reachability, affordance and distance before interaction.
- Add bounded retry/backoff and a deterministic fallback/abandon policy for blocked or invalid targets.
- Improve stuck detection using progress over time, not only a fixed timer; expose the failure reason to the cognitive layer.
- Keep player controls and shared interaction contract unchanged.

## Out of scope

- Multi-agent crowd simulation, advanced group movement or large-scale pathfinding.
- Full planner rewrite, new animation system or new world content.
- Enabling expensive avoidance for one actor without evidence.
- Changing survival rates or memory model.
- APK build/install/release.

## Critical acceptance criteria

1. Frank can navigate to at least one resource/interaction target around a real obstacle using a valid path.
2. The actor physics controller remains the sole authority for movement and collision.
3. Unreachable, removed or invalid targets terminate safely with an explicit reason; Frank does not loop forever.
4. Frank verifies the interaction result before marking an action complete or recording success.
5. Stuck travel triggers bounded recovery, retry or abandonment without corrupting actor/world state.
6. Navigation queries are not needlessly repeated every frame; path updates follow Godot's documented physics-frame contract.
7. Existing survival, player movement, interaction and cognition regressions pass.

## Automated tests

- Path around a fixed obstacle to a known reachable target.
- Unreachable target and no-navigation-data failure.
- Target removed or moved during travel.
- Target affordance disappears before interaction.
- Stuck actor and bounded retry termination.
- Interaction succeeds only when the world confirms the resource/object state changed.
- Cancellation when a higher-priority survival need supersedes the task.
- Physics collision remains active while following navigation output.

## Device validation

Later, after APK approval, validate touch/player movement remains unaffected and Frank's navigation does not create frame spikes on the Xperia L3 minimum target. Capture actual frame times and CPU cost; do not claim physical navigation acceptance from editor tests.

## Open-source/reuse decision

Prefer built-in Godot 4.8 NavigationServer3D, NavigationRegion3D and NavigationAgent3D. Official docs: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationagents.html and https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationmaps.html. NavigationAgent3D avoidance is a separate optional cost; do not enable it by default. Do not add a third-party navigation plugin unless a tested requirement cannot be met by Godot's built-ins.

## 100-point evidence ledger

- 10 pts: current movement/action architecture and contract.
- 20 pts: navigation adapter and walkable-region validation.
- 15 pts: physics-safe path following.
- 20 pts: action lifecycle and verified interaction outcome.
- 15 pts: unreachable/stuck/target-change recovery.
- 10 pts: focused automated tests and query-cost checks.
- 10 pts: inherited regression, review and evidence.

**Hard gate:** no infinite task loop, false success or movement that bypasses physics.

## Risks and fallback

- Risk: navmesh bake on generated terrain is unstable or expensive. Fallback: add a small deterministic walkable navigation surface or retain direct steering for unsupported terrain while reporting a bounded, explicit failure.
- Risk: NavigationAgent3D API/behaviour changes. Fallback: isolate it behind the adapter and test the adapter contract.
- Risk: obstacle pathfinding is too much for the sprint. Fallback: deliver action lifecycle, target validation and bounded stuck recovery first; leave navmesh expansion as an explicit remaining item.

## Handoff to Gen30

Gen30 consumes explicit action outcomes and failure reasons. It must not learn that an action succeeded merely because it was selected or attempted.
