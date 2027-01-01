# Gen 26 — Persistent World & Offline Catch-Up Combo Sprint

**Status:** Prepared for implementation on `feature/gen26-persistent-world`, based on the Gen25 consolidated working candidate.  
**Sprint target:** 60 minutes / 100 evidence-backed work points.  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Engine:** Godot 4.8, GL Compatibility, Android-first.  
**Starting integration candidate:** `feature/gen25-consolidated-working-baseline`.  
**Protected accepted baseline:** Gen16 remains accepted until explicit owner promotion.

## Objective

Make Frank's world persist as a coherent, evolving simulation across app closure and reopening. The app does not need to run continuously or depend on a hosted simulation. On resume, it calculates elapsed real time and advances the authoritative simulation using the same rules as normal play, within bounded mobile-device work.

Add a truthful, live activity mechanic so the player can readily see what Frank is currently doing. Replace the prominent static `Frank` / `Frankenstein` name heading in the main HUD with a dynamic activity/thinking heading. Show `Thinking…` while Frank is genuinely considering or selecting an action; once an action starts, replace it with that action (for example, `Gathering wood`, `Exploring` or `Resting`). When genuinely idle, show `Idle`. His identity remains available in a secondary profile/details view; this display must not rename or alter his identity.

This is a simulation and persistence generation, not merely a save-menu feature or cosmetic status-text update.

## Required behaviour

1. Save a coherent snapshot of the authoritative world and simulation clock.
2. Record a UTC Unix timestamp for the last successfully committed snapshot.
3. On resume, validate and load the newest valid snapshot, calculate elapsed time, and run offline catch-up.
4. Apply world and Frank state changes through existing authoritative simulation systems; never fabricate arbitrary outcomes or bypass feasibility rules.
5. Persist the catch-up result before presenting the resumed world as safely restored.
6. Recover from interrupted/corrupt writes using a previous valid snapshot or safe recovery path, with clear diagnostics.
7. Keep the world playable if the device clock moves backwards, a save is invalid, or catch-up exceeds a per-frame budget.
8. Expose Frank's current activity from the actual decision/action/simulation state, update it when that state changes, and render it in the main HUD in place of the static name label.
9. Retain a clear identity/profile access point, while keeping the activity indicator compact and readable on mobile.

## Persistent domain

Persist gameplay-relevant state using stable IDs and existing schemas wherever possible:

- Frank's identity, needs, condition, skills, learning, experiences, memories, decision/cognitive state and relevant activity state.
- Frank's current activity record: activity/action identifier, human-readable activity label, activity phase/status, target reference when applicable, and start/update simulation time. Store only fields supported by actual simulation state; derive display text from canonical activity IDs where practical.
- World simulation time, deterministic random state/seeds and any state needed to reproduce future simulation.
- Individually addressable resources, quantities/depletion/regrowth, discovered/collected items and material experiments.
- Terrain edits, placed/removed/changed gameplay objects, structures and other durable world modifications.
- Other agents and their durable state when present; preserve relationships and activity state without inventing agents or actions.
- World/environment variables that affect simulation outcomes, such as weather or day/night state, where those systems exist.

Do **not** serialize presentation-only foliage, MultiMesh decoration instances, transient UI, caches or reconstructible visuals as gameplay state. Rebuild deterministic decoration from world seed and presentation configuration.

## Live activity mechanic

- Identify the authoritative source of truth for what Frank is doing (current action, behaviour/task, decision state or equivalent) before implementing the HUD.
- Provide a compact activity state contract, preferably structured rather than free-form: stable activity ID, display label, phase/status, optional target ID, and simulation-time update marker.
- Derive labels from actual state, e.g. `Thinking…` while deliberating, `Gathering wood`, `Exploring`, `Inspecting a resource`, `Eating`, `Resting`, `Experimenting`, or `Idle`. `Thinking…` is the visible fallback only when the decision system is genuinely thinking/selecting; do not use it to disguise unknown or failed state. These are examples, not permission to claim an action that is not underway.
- Replace the static main-HUD name text with the dynamic activity/thinking heading. Show `Thinking…` during genuine deliberation, the active task label once an action begins, and `Idle` only when genuinely idle.
- Update the label on meaningful activity transitions, not every frame. Avoid flicker and rapid status churn; retain a stable label while the underlying action remains the same.
- If useful and feasible within the existing UI, allow tapping the activity label to open a small detail view showing what he is doing, target, and current phase/progress. Do not invent progress percentages if the simulation cannot measure them.
- Keep Frank's name and identity accessible in a profile/details area, and use the identity consistently in saved data, logs and diagnostics.
- Activity changes and their timestamps must survive save/load and be reconciled correctly after offline catch-up. If catch-up cannot determine an activity, display a truthful `Resuming` / `Thinking` state until the simulation selects the next action.
- Add tests proving the HUD label follows real action transitions and never reports a completed, cancelled or merely considered action as currently active.

## Practical HUD improvement

Treat the HUD as a functional control and observation surface, not decoration. Improve the existing layout based on the actual gameplay systems and available screen space:

- Establish a clear hierarchy: Frank's current activity first; immediately relevant survival/condition information next; essential world/time context and controls kept accessible without crowding the play area.
- Replace the static name heading with the live activity label described above. Keep Frank's identity reachable through a compact profile/details affordance rather than spending the main heading on his name.
- Surface only actionable, meaningful information that the simulation currently knows (for example needs/condition warnings, current target or task phase, world time/day state if implemented). Do not add placeholder meters, invented values or decorative statistics.
- Make important states glanceable with concise labels and restrained visual cues; use text/accessibility cues as well as colour so meaning is not colour-only.
- Keep touch targets comfortable, controls reachable on a small portrait phone, text legible, and the play view unobstructed. Avoid tiny icons without labels/tooltips or controls placed where they are easy to hit accidentally.
- Group secondary information into compact expandable/detail surfaces so the default HUD stays uncluttered. Do not hide urgent survival warnings behind extra taps.
- Ensure the HUD adapts to narrow screens and different aspect ratios, and remains usable during pause, catch-up/resume, active play and idle states.
- Make controls clearly communicate their action and current state; avoid adding controls that do not yet have working behaviour.
- Preserve the established visual identity where practical; this is a usability and information-hierarchy improvement, not an unrelated art-style redesign.
- Add UI tests or automated scene/layout checks where feasible, plus a documented manual small-screen review. Verify that the activity display and critical information do not overlap or clip.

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
| Inspect current save/load, world model, simulation tick, RNG, activity state and lifecycle paths; map gaps | 10 | Architecture note and concrete source references |
| Extend authoritative world snapshot and versioned schema without duplicating persistence | 18 | Save/load round-trip tests across gameplay and activity state |
| Crash-safe commit, backup/recovery, validation and migration | 14 | Corrupt/truncated/interrupted-save regression tests |
| UTC timestamp and offline elapsed-time accounting | 10 | Clock-forward/backward and duplicate-catch-up tests |
| Bounded deterministic catch-up integrated with real simulation systems | 23 | Equivalence, chunking, force-close/resume and no-fabricated-action tests |
| Live activity state, practical HUD hierarchy/layout, identity access and transition tests | 15 | HUD reflects real action state; critical information remains readable/reachable; persistence and no-false-status tests |
| Lifecycle/autosave, diagnostics, full regression, Android metadata and fresh APK | 10 | Lifecycle tests, exact-head CI and verified fresh APK artifact |
| **Total** | **100** | |

## Acceptance tests

- Fresh world remains natural-resource-only; no starter house, shelter, camp, settlement or starter equipment is introduced.
- Save, terminate, reopen: Frank, resources, world edits, cognition, current activity and simulation clock are restored.
- Resource depletion/collection and durable world changes survive restart.
- Frank's identity, personality, memories and learned knowledge remain continuous.
- Main HUD replaces the static Frank/Frankenstein name heading with `Thinking…` during genuine deliberation and the actual task label during action; `Idle` is used only for genuine idleness, while identity remains accessible elsewhere.
- Practical HUD hierarchy makes current activity and urgent needs/condition clear at a glance, with secondary information grouped compactly.
- HUD controls are usable on a small portrait phone, adapt to narrow layouts, do not overlap/clip, and have no inert or misleading controls.
- Activity label changes on genuine action transitions, remains stable during an action, and never claims a merely considered or completed action is underway.
- Activity target/phase are shown only where the simulation provides reliable data; no fabricated progress bars or percentages.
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
- No unrelated art-style redesign, renderer replacement or unrelated intelligence rewrite; the explicitly requested practical HUD usability improvement is in scope.
- No claims of real-device performance without owner-device measurement.

## Verification and delivery gates

1. Inspect current Gen25 implementation before selecting concrete files/APIs.
2. Implement the smallest coherent architecture that satisfies the behaviours above.
3. Run the full inherited Godot 4.8 regression suite and dedicated Gen26 persistence/catch-up/activity tests.
4. Build a fresh Gen26 Android debug APK from the exact final branch head.
5. Verify package/version, signature, embedded model integrity and both ARM ABIs; publish CI artifact only.
6. Keep the PR draft/open and unmerged. Owner installation and physical-device acceptance remain separate.

## Protected boundaries

- Gen16 remains the accepted baseline; Gen25 consolidation is a working candidate only.
- Preserve Gen23 natural-world presentation and Gen24 mobile optimisations.
- Preserve Gen25 cognition, conversation, identity/personality continuity and optional/offline provider boundaries.
- Preserve the resource-only fresh-world start and simulation authority.
- No merge, production signing, release, publication, deployment or owner-device installation without explicit owner approval.
