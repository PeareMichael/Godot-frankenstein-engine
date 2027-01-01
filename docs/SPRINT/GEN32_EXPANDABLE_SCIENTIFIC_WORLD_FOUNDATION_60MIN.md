# Gen32 — Expandable Scientific World Foundation

**Duration:** 60 minutes.  
**Primary objective:** Establish a small, data-driven environmental simulation seam that can grow into a richer scientific world without replacing the current deterministic island or breaking persistence/performance budgets.

## Why this generation exists

The current world is a small deterministic island with terrain, natural resources, finite interactables and batched vegetation. It does not yet provide a coherent foundation for ecological cycles, resource regeneration, environmental conditions or larger world regions. The next step is a reusable system boundary, not a large content expansion.

## 60-minute execution

| Time | Work |
|---|---|
| 0–6 | Inspect world generation, resource definitions, stable IDs, Gen27 persistence, Gen28 clock and Gen31 budgets. |
| 6–12 | Define one environment tick contract and one data-driven resource lifecycle example. |
| 12–34 | Implement the smallest integrated environment system: seeded world/environment state, bounded tick scheduling and one resource lifecycle (e.g. fruit regrowth) behind data/config definitions. |
| 34–45 | Add deterministic seed, pause/resume, save/load, lifecycle and bounded-update tests. |
| 45–55 | Run world/persistence/simulation regressions and profile update cost. |
| 55–60 | Review architecture, record limits and prepare future expansion seams. |

## In scope

- A replaceable environment simulation coordinator driven by Gen28's authoritative simulation clock.
- Data-driven definitions for environment/resource parameters rather than hard-coded logic duplicated across individual objects.
- One proven resource lifecycle end-to-end, such as fruit regrowth with finite stock, growth delay and harvest reset. Do not add regrowth to every resource automatically.
- Deterministic seeded behaviour and stable resource identities across reloads.
- Bounded updates: update only due entities/regions; avoid per-frame scans across every world object.
- Persist environment clock/state through Gen27's authoritative save contract.
- Explicit separation between visual terrain/vegetation and simulation state.
- A region/chunk abstraction only if it can be introduced without changing the current island generation or causing a costly rewrite.
- Document extension points for weather, day/night, seasons, soil/water cycles, ecology, multiple agents and larger worlds; do not implement all of them in this sprint.

## Out of scope

- Full weather, climate, seasons, water-flow or ecosystem simulation.
- Large procedural continents, streaming world chunks or multiplayer.
- Multiple autonomous agents or population dynamics.
- New shelter/camp/settlement or starter resources.
- Replacing the Gen23 graphics foundation or changing the renderer.
- APK build/install/release.

## Critical acceptance criteria

1. Environment updates use the single authoritative simulation clock and do not create a competing time source.
2. The chosen resource lifecycle is deterministic for a fixed seed and simulation-time sequence.
3. Harvesting, depletion, regrowth and save/reload preserve a coherent stock value; no duplicate stock or instant regeneration on load.
4. Updates are bounded and do not scan/update all world entities every rendered frame.
5. Resource definitions and lifecycle parameters are data-driven and validated.
6. Existing natural-resource-only world start and player/Frank interaction remain intact.
7. Persistence, simulation, navigation and cognition regressions pass.
8. The new seam is extensible without requiring a redesign of Gen27/Gen28.

## Automated tests

- Same seed + same simulation ticks produces identical resource states.
- Harvest, wait, regrow, harvest again follows the defined lifecycle.
- Save/reload midway through a lifecycle preserves remaining time and stock.
- Clock rollback/large elapsed-time policy is inherited from Gen28.
- Invalid resource definition fails validation without crashing world generation.
- Large synthetic entity set proves bounded/scheduled updates and records cost.
- Existing world-generation determinism, stable-ID and interaction tests pass.

## Device validation

Later, after APK approval, verify resource lifecycle updates do not cause frame spikes or excess memory use on Xperia L3; compare on Galaxy A14. Confirm visual changes remain clear on mobile Compatibility renderer. No device acceptance may be claimed from CI alone.

## Open-source/reuse decision

Prefer native Godot Resources/typed data definitions and the existing seeded world generator. Avoid importing a general-purpose ECS or procedural-world framework unless measured future requirements justify it. Any candidate must pass the repository licence, Android compatibility and performance review.

## 100-point evidence ledger

- 10 pts: current world/resource architecture and extension-point map.
- 15 pts: environment tick contract integrated with authoritative time.
- 20 pts: data-driven resource lifecycle implementation.
- 15 pts: deterministic seed and stable identity behaviour.
- 15 pts: persistence and lifecycle recovery.
- 10 pts: bounded update/performance evidence.
- 15 pts: inherited regression, natural-start preservation, deep review and evidence.

**Hard gate:** no duplicate clock, no non-deterministic resource duplication, no loss of the natural-resource-only starting world.

## Risks and fallback

- Risk: the current resource model cannot support regrowth cleanly. Fallback: add the generic lifecycle data contract and test it with one isolated resource adapter; do not retrofit every object.
- Risk: time budget cannot support chunk/region streaming. Fallback: document the region interface only and keep the existing island intact.
- Risk: offline time semantics are not yet fully correct. Fallback: disable environmental catch-up until Gen28's time contract is proven; do not silently simulate unapproved offline ecology.

## Handoff beyond Gen32

Future generations may add weather, day/night, seasonal cycles, soil/water/ecology, material transformation, crafting/construction, larger streamed worlds and multiple agents. Each must consume the existing clock, persistence and performance contracts rather than create parallel foundations.
