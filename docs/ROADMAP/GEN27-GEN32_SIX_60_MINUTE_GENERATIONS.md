> **SUPERSEDED DRAFT — DO NOT USE AS THE CURRENT GENERATION ORDER.**  
> The active Gen 27–32 plan is maintained on `main` at [docs/GENERATIONS/README.md](https://github.com/PeareMichael/Godot-frankenstein-engine/blob/main/docs/GENERATIONS/README.md). The current sequence is Gen 27 Simulation Correctness; Gen 28 Autonomous Navigation & Action Reliability; Gen 29 Unified Cognition & Learning; Gen 30 Android Runtime & Performance Assurance; Gen 31 Expandable Scientific World Foundation; Gen 32 Consolidation, Integration & Deferred Engineering. Each generation requires working features and an exact-final-commit Android APK. Gen 32 audits and consolidates Gen 27–31 and receives tracked nonessential deferred work.
>
> This file and its linked per-generation sprint plans are retained as historical planning material only. The main-branch specifications take precedence.
>
# Gen27–Gen32: Six 60-Minute Foundation Generations

**Status:** Prepared sprint specifications; implementation not started by this planning change.  
**Repository:** PeareMichael/Godot-frankenstein-engine  
**Planning branch:** docs/gen27-gen32-60min-sprint-plans  
**Engine target:** Godot 4.8, GL Compatibility, Android-first.  
**Protected baseline:** Gen16 remains the accepted baseline until the owner explicitly promotes another baseline.

## Purpose

Turn the six audit priorities into six tightly scoped, evidence-led 60-minute implementation sprints. Each sprint delivers the smallest useful, integrated vertical slice in its domain, reuses the current project architecture, adds focused regression tests and records remaining work honestly.

A 60-minute sprint is a time-box, not permission to weaken acceptance criteria. If a critical test fails or the code inspection reveals that the planned slice is unsafe, stop the affected change, preserve the working state and report the blocker. Do not mark a generation complete by elapsed time alone.

## Generation sequence

| Generation | Name | 60-minute outcome |
|---|---|---|
| Gen27 | Authoritative Simulation Persistence | One clearly owned, versioned save contract for Frank, player and durable world state, with safe compatibility handling. |
| Gen28 | Simulation Correctness | Deterministic, bounded simulation-time accounting with tested survival, catch-up and lifecycle rules. |
| Gen29 | Autonomous Navigation & Action Reliability | Frank can plan, follow, recover and verify a small set of real-world movement/action tasks without silent stalls. |
| Gen30 | Unified Cognition & Learning | One evidence-aware decision loop connects perception/context, memory, action choice, outcomes and learning. |
| Gen31 | Android Runtime & Performance Assurance | Repeatable low-cost performance, memory, startup and stability measurements with explicit Android budgets and diagnostics. |
| Gen32 | Expandable Scientific World Foundation | A data-driven, deterministic environment simulation seam that supports resource lifecycle and future world expansion without a rewrite. |

## Dependency chain

Gen27 establishes durable state ownership. Gen28 depends on that state contract to account for simulation time without replay or loss. Gen29 depends on reliable actor/world state and the existing interaction contract. Gen30 builds on reliable action outcomes and durable memory. Gen31 measures the integrated systems and sets enforceable budgets. Gen32 uses the stable persistence, simulation and performance seams to add environment systems.

Gen31 assurance must also be applied progressively in every generation; it is not a reason to defer all performance checks until the end.

## Shared 60-minute execution pattern

- 0–5 min: inspect current branch, relevant code, tests, open defects and latest CI; confirm no duplicate system is being introduced.
- 5–10 min: lock the smallest vertical-slice contract and identify the highest-risk edge case.
- 10–38 min: implement the dependency-ordered core change and focused tests.
- 38–48 min: run focused tests and the relevant inherited regression checks; fix failures.
- 48–56 min: deep review of the full diff, lifecycle, Android cost, save compatibility and regressions; resolve critical findings.
- 56–60 min: record evidence, verified acceptance points, remaining defects and next-generation handoff.

The individual sprint plan may redistribute these minutes when its technical risk requires it, but it must total 60 minutes and preserve review and verification time.

## Progress accounting

Each generation uses 100 evidence-weighted acceptance points. Points are earned only when supported by a passing test, workflow result, reproducible measurement or explicit source inspection. Code presence, planned work and unverified assumptions earn no points. Critical acceptance criteria are hard gates even if the numerical score is high.

## Rules for open-source reuse

Search for an existing Godot 4.8-compatible solution before creating a new subsystem. Prefer built-in Godot facilities when they are sufficient. For any external dependency, verify:
- licence and attribution obligations;
- maintenance and release history;
- Godot 4.8 and Android compatibility;
- supported CPU architectures and native binary provenance;
- package size, memory, frame-time and startup cost;
- security, update and supply-chain risk.

Pin the exact upstream release or commit, preserve licence notices, wrap the integration behind a replaceable adapter, and add a small project-owned contract test. Do not add a dependency merely because it exists.

## Protected boundaries

- This plan does not authorise merging, production signing, release, publication, deployment or installation.
- No APK is to be built during the audit/planning hold. APK generation remains paused until the owner has reviewed the full project audit and explicitly authorises it.
- Keep PR #32 open and unmerged. These plans are stored on a separate documentation branch and must not be folded into the active Gen26 implementation branch without review.
- Do not change the accepted Gen16 baseline.
- Do not silently change the Android minimum target, Godot version, renderer, package identity or signing identity.
- Preserve the natural-resource-only starting world; do not reintroduce a starter camp, shelter or settlement.
- Preserve existing survival, cognition, memory, player interaction and graphics behaviour unless a specific test proves a necessary correction.

## Completion definition

A generation is complete only when its listed critical acceptance criteria pass, focused tests and inherited regressions pass, the final review has no unresolved critical defect, and its evidence/limitations are documented. Physical-device checks are separately labelled as not run until explicitly authorised and genuinely performed.

## Per-generation specifications

- [Gen27 — Authoritative Simulation Persistence](../SPRINT/GEN27_AUTHORITATIVE_SIMULATION_PERSISTENCE_60MIN.md)
- [Gen28 — Simulation Correctness](../SPRINT/GEN28_SIMULATION_CORRECTNESS_60MIN.md)
- [Gen29 — Autonomous Navigation & Action Reliability](../SPRINT/GEN29_AUTONOMOUS_NAVIGATION_ACTION_RELIABILITY_60MIN.md)
- [Gen30 — Unified Cognition & Learning](../SPRINT/GEN30_UNIFIED_COGNITION_LEARNING_60MIN.md)
- [Gen31 — Android Runtime & Performance Assurance](../SPRINT/GEN31_ANDROID_RUNTIME_PERFORMANCE_ASSURANCE_60MIN.md)
- [Gen32 — Expandable Scientific World Foundation](../SPRINT/GEN32_EXPANDABLE_SCIENTIFIC_WORLD_FOUNDATION_60MIN.md)

## Upstream technical references

- Godot 4.8 saving games: https://docs.godotengine.org/en/4.8/tutorials/io/saving_games.html
- Godot 4.8 user data paths: https://docs.godotengine.org/en/4.8/tutorials/io/data_paths.html
- Godot 4.8 NavigationAgents: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationagents.html
- Godot 4.8 NavigationMaps: https://docs.godotengine.org/en/4.8/tutorials/navigation/navigation_using_navigationmaps.html
- Godot 4.8 profiler: https://docs.godotengine.org/en/4.8/tutorials/scripting/debug/the_profiler.html
- Godot 4.8 profiling overview: https://docs.godotengine.org/en/4.8/engine_details/development/profiling/index.html

These references inform implementation choices; they do not override repository standards or replace project-specific tests.
