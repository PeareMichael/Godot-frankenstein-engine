[Shared rules and approvals are governed by the [Development Constitution](../DEVELOPMENT_CONSTITUTION.md). This file defines only Gen 30-specific scope and acceptance criteria.]

# Gen 30 — Android Runtime & Performance Assurance
**Duration:** 70-minute focused sprint.

## Objective
Establish repeatable performance/stability measurements for the Android-first project, define evidence-based budgets and address one measured high-impact bottleneck.

## Scope
- Repeatable scenarios: cold startup, world load, idle, Frank decision cycle, navigation, resource interaction, save/load and lifecycle transitions.
- Capture frame-time distributions, physics/script hotspots, object counts, save/load duration, memory indicators and local AI startup/inference/fallback where available.
- Add lightweight opt-in diagnostics labelled with build/generation identity and no personal data.
- Set budgets only when supported by measurements; label unknowns/provisional values honestly.
- Optional AI/provider failure must not block core simulation.
- Review Android ABIs, minimum API, renderer, texture import and native dependencies without silently changing targets.
- Make one bounded reversible optimisation only when measurements justify it; record before/after.
- Performance discipline applies progressively in Gen 27–29 too.

## Execution
Inspect actual build settings/instrumentation; define scenarios and provisional budgets; implement benchmark/diagnostic harness; capture baseline; optimise one evidenced hotspot or record no safe optimisation warranted; rerun benchmarks/regressions; deep-review and document device protocol.

## Acceptance
- [ ] Repeatable benchmark protocol and structured results exist.
- [ ] Measurements identify scenario, build/commit, renderer, host/device and duration.
- [ ] Baseline covers relevant frame-time, memory, startup and simulation costs.
- [ ] Evidence-led optimisation has before/after results, or evidence shows none is safe.
- [ ] Diagnostics are low-overhead/opt-in and do not alter simulation.
- [ ] Optional AI failure does not block core simulation.
- [ ] Headless validation and Gen 27–29 regressions pass.
- [ ] Exact-final-commit Android APK built; integrity/readiness verified.
- [ ] Physical-device status is labelled untested until genuinely measured.
- [ ] Evidence, budgets, limitations and Gen 31 handoff recorded.

**Hard gates:** no invented performance claims; no risky unmeasured optimisation.

**Defer to Gen 32:** target/ABI/renderer changes, replacement AI runtime, telemetry SDKs, speculative optimisations and broad performance architecture rewrites. Desktop/CI results are not physical-device claims.
