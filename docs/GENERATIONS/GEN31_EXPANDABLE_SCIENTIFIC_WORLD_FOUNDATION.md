[Shared rules and approvals are governed by the [Development Constitution](../DEVELOPMENT_CONSTITUTION.md). This file defines only Gen 31-specific scope and acceptance criteria.]

# Gen 31 — Expandable Scientific World Foundation
**Duration:** 70-minute focused sprint.

## Objective
Create a small data-driven environmental simulation seam that can grow into a scientific world without replacing the deterministic island or breaking persistence/performance budgets.

## Scope
- Replaceable environment coordinator driven by Gen 27's authoritative simulation-time semantics.
- Data-driven environment/resource definitions.
- One proven resource lifecycle end-to-end (e.g. finite fruit stock, growth delay, harvest reset); do not enable regrowth for all resources.
- Deterministic seeded behaviour and stable resource identities across save/load.
- Bounded scheduled updates; do not scan every world entity every rendered frame.
- Persist lifecycle state through the existing save contract.
- Keep visual terrain/vegetation separate from authoritative simulation state.
- Add region/chunk abstraction only if safe and useful now.
- Document extension seams for weather, day/night, seasons, soil/water, ecology and larger worlds; do not implement all of them here.

## Execution
Inspect world/resource systems, stable IDs, Gen 27 clock/state contract and Gen 30 budgets; define one environment tick and resource lifecycle; implement the smallest integrated example; test deterministic seed, pause/resume, save/load and bounded updates; run world/persistence/simulation regressions; review cost/compatibility.

## Acceptance
- [ ] One authoritative simulation clock drives environment updates.
- [ ] Lifecycle is deterministic for fixed seed/time sequence.
- [ ] Harvest/depletion/regrowth/save/load preserve stock and remaining time.
- [ ] No duplicate stock or instant regrowth on load.
- [ ] Updates are bounded/scheduled.
- [ ] Definitions are data-driven and validated.
- [ ] Natural-resource-only start and existing player/Frank interaction remain intact.
- [ ] Gen 27–30 regressions pass.
- [ ] Exact-final-commit Android APK built; integrity/readiness verified.
- [ ] Evidence, limitations and Gen 32 audit handoff recorded.

**Hard gates:** no competing clock, resource duplication, loss of natural-resource-only start or unbounded per-frame processing.

**Defer to Gen 32:** full weather/climate/seasons, water flow, full ecosystem, large continents, streaming chunks, multiplayer, population dynamics, starter shelter/camp and broad world-architecture refactoring.
