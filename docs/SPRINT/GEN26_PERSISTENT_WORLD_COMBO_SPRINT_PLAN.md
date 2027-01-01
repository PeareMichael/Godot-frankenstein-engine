# Gen 26 — Persistent World & Offline Catch-Up Combo Sprint

**Status:** Prepared for implementation on `feature/gen26-persistent-world`, based on the Gen25 consolidated working candidate.  
**Sprint target:** 60 minutes / 100 evidence-backed work points.  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Engine:** Godot 4.8, GL Compatibility, Android-first.  
**Starting integration candidate:** `feature/gen25-consolidated-working-baseline`.  
**Protected accepted baseline:** Gen16 remains accepted until explicit owner promotion.

## Objective

Make Frank's world persist as a coherent, evolving simulation across app closure and reopening. The app does not need to run continuously or depend on a hosted simulation. On resume, it calculates elapsed real time and advances the authoritative simulation using the same rules as normal play, within bounded mobile-device work.

This is a simulation and persistence generation, not merely a save-menu feature.

## Required behaviour

1. Save a coherent snapshot of the authoritative world and simulation clock.
2. Record a UTC Unix timestamp for the last successfully committed snapshot.
3. On resume, validate and load the newest valid snapshot, calculate elapsed time, and run offline catch-up.
4. Apply world and Frank state changes through existing authoritative simulation systems; never fabricate arbitrary outcomes or bypass feasibility rules.
5. Persist the catch-up result before presenting the resumed world as safely restored.
6. Recover from interrupted/corrupt writes using a previous valid snapshot or safe recovery path, with clear diagnostics.
7. Keep the world playable if the device clock moves backwards, a save is invalid, or catch-up exceeds a per-frame budget.

## Persistent domain

Persist gameplay-relevant state using stable IDs and existing schemas wherever possible:

- Frank's identity, needs, condition, skills, learning, experiences, memories, decision/cognitive state and relevant activity state.
- World simulation time, deterministic random state/seeds and any state needed to reproduce future simulation.
- Individually addressable resources, quantities/depletion/regrowth, discovered/collected items and material experiments.
- Terrain edits, placed/removed/changed gameplay objects, structures and other durable world modifications.
- Other agents and their durable state when present; preserve relationships and activity state without inventing agents or actions.
- World/environment variables that affect simulation outcomes, such as weather or day/night state, where those systems exist.

Do **not** serialize presentation-only foliage, MultiMesh decoration instances, transient UI, caches or reconstructible visuals as gameplay state. Rebuild deterministic decoration from world seed and presentation configuration.

## Offline progression design

- Store a wall-clock UTC timestamp alongside the committed snapshot; do not use frame delta or process uptime as elapsed real time across app termination.
- Calculate elapsed time defensively. A backwards clock must not create negative simulation; record a diagnostic and use zero elapsed time until time is valid.
- Advance using the existing fixed-step/authoritative simulation path where practical, with deterministic seeds/state.
- Bound work per frame and process catch-up in resumable chunks so low-memory/older Android devices do not freeze on launch.
- Persist catch-up progress/checkpoints so force-close or process death during catch-up cannot duplicate elapsed time or apply the same effects twice.
- If a system cannot be safely stepped offline, define an explicit conservative policy for that system and document it. Do not silently approximate complex agent decisions with fabricated events.
- Avoid unbounded fast-forward loops. Preserve remaining catch-up debt across launches if a configured work budget is reached.
- Prevent duplicate progression by committing the new simulation timestamp and resulting state atomically as one logical transaction.

## Save integrity and compatibility

First inspect and extend the actual Gen25 persistence implementation; do not create a competing save system.

- Version the world-save schema independently and provide explicit migration from the currently shipped/known schema.
- Use a crash-safe write strategy supported by the existing Godot storage approach (temporary write, flush/validate, then promote; retain a previous valid copy where feasible).
- Validate schema, required fields, stable IDs, timestamps and integrity before replacing a known-good save.
- Keep identity/personality and cognitive continuity from Gen25.
- Missing optional fields receive documented defaults; invalid required state must not be silently accepted.
- Keep a recoverable backup and make load/save failures observable in diagnostics.
- Never erase the only valid save during migration or recovery.

## Lifecycle and mobile requirements

- Save at safe simulation checkpoints and on application pause/background/quit lifecycle notifications; do not rely on quit notification alone.
- Avoid writing the full world every frame. Use bounded periodic/checkpoint writes and dirty-state tracking if supported by the current architecture.
- Keep memory and catch-up CPU bounded for Android 8.1 / API 27 class hardware as well as current Android.
- Preserve package identity, min SDK 24, both ARM ABIs, Godot 4.8 and GL Compatibility.
- Bump Android package metadata to version `0.26.0`, version code `27` for the fresh Gen26 test APK.

## Sprint work allocation — 100 points

| Workstream | Points | Evidence |
|---|---:|---|
| Inspect current save/load, world model, simulation tick, RNG and lifecycle paths; map gaps | 10 | Architecture note and concrete source references |
| Extend authoritative world snapshot and versioned schema without duplicating persistence | 20 | Save/load round-trip tests across gameplay state |
| Crash-safe commit, backup/recovery, validation and migration | 15 | Corrupt/truncated/interrupted-save regression tests |
| UTC timestamp and offline elapsed-time accounting | 10 | Clock-forward/backward and duplicate-catch-up tests |
| Bounded deterministic catch-up integrated with real simulation systems | 25 | Equivalence, chunking, force-close/resume and no-fabricated-action tests |
| Lifecycle/autosave integration and diagnostics | 10 | Pause/resume/checkpoint tests |
| Full regression, Android metadata, fresh APK export and artifact verification | 10 | Exact-head CI + fresh APK artifact evidence |
| **Total** | **100** | |

## Acceptance tests

- Fresh world remains natural-resource-only; no starter house, shelter, camp, settlement or starter equipment is introduced.
- Save, terminate, reopen: Frank, resources, world edits, cognition and simulation clock are restored.
- Resource depletion/collection and durable world changes survive restart.
- Frank's identity, personality, memories and learned knowledge remain continuous.
- Offline elapsed time advances only systems that are genuinely implemented and safe to simulate; needs and environmental changes use authoritative rules.
- Same elapsed time and same initial deterministic state produce equivalent catch-up results within documented deterministic constraints.
- Catch-up in multiple bounded chunks matches one uninterrupted catch-up run.
- Reopening repeatedly does not apply the same offline interval twice.
- Force-close during save or catch-up recovers to a valid state without losing the only valid snapshot or duplicating progression.
- Backwards/invalid clock and corrupted save do not crash or corrupt the world.
- Large elapsed intervals remain bounded and resumable on mobile.
- Existing Gen16–Gen25 regression suites remain green.
- A fresh Gen26 Android APK is exported from the exact final branch head, signature/content checked, both ARM ABIs verified, and uploaded as an artifact. An older APK does not count.

## Explicit non-goals

- No always-on server or mandatory cloud service.
- No fabricated agent activities, resource changes or causal memories.
- No unbounded full-speed simulation loop at launch.
- No visual redesign, renderer replacement or unrelated intelligence rewrite.
- No claims of real-device performance without owner-device measurement.

## Verification and delivery gates

1. Inspect current Gen25 implementation before selecting concrete files/APIs.
2. Implement the smallest coherent architecture that satisfies the behaviours above.
3. Run the full inherited Godot 4.8 regression suite and dedicated Gen26 persistence/catch-up tests.
4. Build a fresh Gen26 Android debug APK from the exact final branch head.
5. Verify package/version, signature, embedded model integrity and both ARM ABIs; publish CI artifact only.
6. Keep the PR draft/open and unmerged. Owner installation and physical-device acceptance remain separate.

## Protected boundaries

- Gen16 remains the accepted baseline; Gen25 consolidation is a working candidate only.
- Preserve Gen23 natural-world presentation and Gen24 mobile optimisations.
- Preserve Gen25 cognition, conversation, identity/personality continuity and optional/offline provider boundaries.
- Preserve the resource-only fresh-world start and simulation authority.
- No merge, production signing, release, publication, deployment or owner-device installation without explicit owner approval.
