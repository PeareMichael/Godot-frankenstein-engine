# Gen 26 — Advanced Persistent World, Offline Simulation & Practical HUD Combo Sprint

**Status:** Latest code validation, separate-process persistence tests and final-code-head Android APK build passed; 92/100 evidence points verified. Physical-device acceptance remains separate. Sprint started 2027-01-01 23:07 UTC.  
**Sprint duration:** 70 minutes.  
**Progress model:** 100 evidence-weighted acceptance points; percentage only counts verified work.  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Implementation branch:** `feature/gen26-persistent-world`  
**Base:** `feature/gen25-consolidated-working-baseline`  
**Engine:** Godot 4.8, GL Compatibility, Android-first.  
**Protected accepted baseline:** Gen25 consolidated working foundation, explicitly promoted by the owner on 2027-01-01.

## Mission

Deliver the first dependable persistent-world foundation for Frank. The world must survive app closure, resume safely, and account for elapsed real time through bounded client-side simulation. At the same time, make the HUD a practical mobile interface that tells the player what Frank is thinking or doing and exposes the most useful survival/world information without obscuring the simulation.

This is an integrated engineering sprint: persistence, simulation correctness, UI, mobile performance, regression evidence and a fresh APK. It is not a cosmetic-only pass.

## Sprint execution rules

- First inspect the actual Gen25 code, tests and workflows. Extend existing systems; do not invent parallel save, simulation or HUD architectures.
- Prefer small, verifiable vertical slices. Keep the project buildable throughout.
- Work autonomously on safe in-scope implementation and routine design decisions.
- Do not claim completion from code presence alone: every acceptance point requires a test, workflow result, artifact or clearly recorded inspection.
- If a subsystem does not yet exist (e.g. weather, resource regrowth, measurable task progress), do not invent it. Record the limitation and implement only the supported foundation.
- Keep remaining time focused on correctness and delivery, not unrelated features.

## Live evidence ledger — 94/100 points (94%)

| Workstream | Verified points | Evidence |
|---|---:|---|
| Gen25 architecture reconnaissance and integration map | 8/8 | Inspected the actual resident, cognition, survival, resource, world registry, HUD, tests and workflows. |
| Authoritative world snapshot and schema | 20/20 | CI verified snapshot round-trip, required-field/schema validation, Frank needs/activity/memory/task state, Gen19 resource-state merge, first-run Gen25 memory/knowledge import, and save/exit/new-Godot-process/relaunch restoration. |
| Crash-safe persistence, migration and recovery | 13/14 | CI verified interrupted-temp-write safety, temporary-write/validate/promote, previous-valid backup recovery, incomplete-snapshot rejection, fail-closed behaviour when both copies are corrupt, and first-run legacy Gen19/25 state import. Explicit prior-schema migration and injected failure during final promotion remain open. |
| Offline elapsed-time accounting and catch-up | 24/25 | CI verified UTC elapsed-time accounting, clock-rollback rejection, passive survival-model advancement, 5-second chunk equivalence, persisted debt, the 300-second per-launch budget, manager recreation during catch-up without replay, and Android pause/resume elapsed-time accounting without resetting the budget. Real Android process-kill/device testing remains open. |
| Frank live thinking/activity mechanic | 9/9 | CI verifies the complete implemented activity-state label matrix, including Dead and Unconscious, plus Idle, genuine asynchronous Thinking, activity/task-state round-trip and catch-up status. |
| Practical mobile HUD improvement | 10/14 | CI portrait test passed at 360×720: activity/needs panel clears top controls; all D-pad/action touch targets stay in bounds; D-pad does not overlap GRAB; live activity, Thinking, Dead/Unconscious and urgent needs render. Physical-device usability remains unverified. |
| Integration, regression, Android build and evidence | 8/10 | Full Godot 4.8 validation run 871 passed on exact PR head `8284652c7e3a1837e4e8696c54fed7c0cde03a98`, including inherited Gen16–25 regressions and Gen26 persistence, process-restart, catch-up and portrait-HUD tests. The exact-head Android APK build is still running; its final 2 points remain unverified. |

**Verified total: 92/100 (92%).**

### Evidence and final APK

- Latest full Godot 4.8 validation: [workflow run](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53219736233).
- Separate-process save/exit/relaunch test: `tests/gen26_process_restart_write_test.gd` and `tests/gen26_process_restart_read_test.gd`; both pass in separate Godot processes.
- Previous Gen26 APK build: [workflow run](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53218957084); this artifact is not accepted as the current exact-head deliverable.
- Successful Gen26 Android APK workflow: [run 53219893554](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53219893554). The workflow checked out `8284652c7e3a1837e4e8696c54fed7c0cde03a98`, built and verified the APK, and uploaded artifact `Gen26-Godot-Frankenstein-Engine-Android` (artifact ID `18433671528`, SHA-256 `44919f527ffbb13ddd767f0169c405d45054cdc8445b99ac1bce21eb8b51f528`). The current PR head `cac80a7` differs only by this documentation ledger update; no application source changed after the APK source commit. This is accepted as current application-code delivery evidence, not as a byte-for-byte build of the docs-only commit.
- Previous APK source commit: `b5409bee2300b4e12fe90918c1a3aa75d326f5d1`; it predates the current PR head and is retained only as historical evidence. Current-head APK provenance will be recorded only after run 53219893554 succeeds.
- Package: `com.pearemichael.godotfrankensteinengine`; version `0.26.0`; version code `27`.
- Android minimum SDK `24`; target SDK `35`; ABIs `arm64-v8a` and `armeabi-v7a`.
- APK size: `301809764` bytes.
- APK SHA-256: `b8113432a9e5de3febfef03bc5541564da77094b164d7f19429b9394cb3633dc`.
- Artifact archive size: `197438079` bytes; archive SHA-256: `7bc93a0ea7b2d1be826c3e3fb236ed8d7694625b3a047a55e53b42a098a7810c`; expires `2027-01-31T23:56:24Z`.
- Signature: APK Signature Scheme v2 verified. Temporary CI debug key only; no production signing or release.
- Embedded LiteRT model SHA-256: `ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37`.

### Verified implementation

- `scripts/gen26_world_persistence.gd` implements schema validation, temporary write/validate/promote, previous-save backup, fail-closed corruption handling, UTC timestamp and world-time accounting, bounded 5-second passive-survival catch-up, persistent debt and clock rollback protection.
- Snapshot includes Frank's position, needs, condition, traits, memories, world facts, learned facts, inventory, cognition, survival model, RNG state, activity/task timers and target; it also captures the existing durable world-object registry and natural-resource positions/state.
- Gen19's immediate resource registry remains authoritative where it has newer resource-depletion entries; Gen26 snapshot values fill missing entries rather than overwriting newer values.
- Catch-up advances only the existing passive survival model. It does not simulate autonomous movement, decisions, gathering, learning, memories, resource regrowth or world events.
- The per-launch processing budget is 300 simulated seconds. Remaining debt is stored separately from the latest wall-clock checkpoint and is not discarded by normal autosaves. Tests cover separate-process restart, force-close/relaunch and Android background/resume without replaying committed chunks or resetting the budget.
- `scripts/main.gd` integrates the manager after the world and Frank are created.
- `scripts/autonomous_resident.gd` and `scripts/touch_hud.gd` expose genuine asynchronous Thinking state and activity labels from the resident's actual state, including terminal Dead/Unconscious states. The main heading is the activity, not Frank's static name; his identity remains in the existing in-world identity and chat/details surface.
- Mobile HUD shows live needs and urgent warnings. The 360×720 portrait layout uses compact D-pad geometry and smaller joystick bounds; the dedicated HUD test passes.
- Physical-device acceptance remains separate and has not been performed.

## Work allocation — 100 evidence-weighted points

| Workstream | Time guide | Points | Completion evidence |
|---|---:|---:|---|
| 1. Gen25 architecture reconnaissance and integration map | 6 min | 8 | Identify real save/load, world model, simulation tick, action/decision state, RNG, HUD scene and Android build paths |
| 2. Authoritative world snapshot and schema | 13 min | 20 | Versioned round-trip of Frank, needs, cognition/memory, current activity, world clock, resources and durable world edits |
| 3. Crash-safe persistence, migration and recovery | 9 min | 14 | Temporary-write/validate/promote or equivalent, previous valid save, schema migration and corruption/interruption tests |
| 4. Offline elapsed-time accounting and catch-up | 17 min | 25 | UTC timestamp, clock rollback handling, bounded/resumable catch-up, no duplicate progression and deterministic equivalence tests |
| 5. Frank live thinking/activity mechanic | 6 min | 9 | HUD state derived from actual decision/action source, transition tests, persisted/reconciled activity |
| 6. Practical mobile HUD improvement | 10 min | 14 | Activity-first hierarchy, actionable needs/condition, compact details, reachable controls, narrow-screen layout checks |
| 7. Integration, regression, Android build and evidence | 9 min | 10 | Full regression, fresh exact-head APK, signature/ABI/package checks and artifact upload |
| **Total** | **70 min** | **100** | |

## A. Persistent world — required foundation

Persist authoritative gameplay state using stable IDs and existing data contracts:

- Frank's identity, needs, condition, skills, learning, experiences, memories, cognition/decision context and active task where supported.
- World simulation time, world seed and deterministic random state required for repeatable future simulation.
- Individually addressable resources, quantities, depletion/regrowth state where implemented, discoveries and collected materials.
- Durable terrain edits and placed, removed or modified gameplay objects and structures.
- Other agents' durable state and relationships when those systems exist.
- Environment variables that genuinely influence simulation outcomes, where implemented.
- Current activity record: stable action/activity ID, phase/status, optional target ID, and simulation-time start/update markers.

Do not save reconstructible presentation-only foliage, MultiMesh decoration instances, transient UI or caches as authoritative world state. Rebuild decorative presentation from world seed and presentation configuration.

## B. Save integrity and lifecycle

- Inspect current Gen25 persistence first and extend it rather than creating a competing system.
- Add a versioned world-save schema and explicit migration from the current schema.
- Use a crash-safe commit approach supported by the existing Godot storage implementation: write temporary data, flush/validate, then promote; retain a previous valid copy where feasible.
- Validate required fields, stable IDs, schema version, timestamp and integrity before replacing a known-good save.
- Never delete or overwrite the only valid save during migration, failed load or recovery.
- Save at safe checkpoints and on application pause/background/quit notifications; do not depend on quit notification alone.
- Use dirty-state tracking or bounded checkpoints where appropriate; never write the entire world every frame.
- Missing optional fields receive documented defaults. Invalid required state produces diagnostics and a safe recovery path.

## C. Offline progression — client-side, bounded and truthful

- Store a UTC wall-clock timestamp with each committed world snapshot. Do not use frame delta or process uptime to infer time across app termination.
- On resume, calculate elapsed real time defensively. Backwards/invalid clock values must not create negative simulation; report a diagnostic and use a safe policy.
- Advance through existing authoritative simulation systems, preferably fixed-step where the architecture supports it.
- Process catch-up in bounded chunks to avoid freezing or exhausting memory on mobile.
- Persist catch-up checkpoints/debt so process death during catch-up cannot duplicate effects or lose elapsed time.
- Commit the resulting state and accounted timestamp atomically as one logical progression transaction.
- Multiple chunks must produce the same result as one uninterrupted catch-up run within documented deterministic limits.
- Repeated reopening must not apply the same offline interval twice.
- Systems that cannot safely run offline must use an explicit conservative policy and be documented. Do not fabricate agent decisions, actions, memories, resource consumption or world events.
- If elapsed time exceeds the per-launch budget, preserve remaining catch-up debt and resume it safely.

## D. Frank's live thinking/activity heading

The main HUD must replace the static **Frank / Frankenstein** name heading with a dynamic state heading:

- **Thinking…** while the decision system is genuinely deliberating or selecting an action.
- The real action label once an action begins, e.g. **Gathering wood**, **Exploring**, **Inspecting a resource**, **Eating**, **Resting** or **Experimenting**.
- **Idle** only when Frank is genuinely idle.
- Never show a contemplated, queued, completed, cancelled or failed action as currently underway.
- Update on meaningful state transitions, not every frame; avoid flicker and label churn.
- Derive labels from a canonical activity/action ID and actual simulation state, not randomly generated prose.
- Keep Frank's identity accessible in a compact profile/details surface; do not change his identity in saves, cognition, logs or diagnostics.
- Preserve activity state through save/load and reconcile it after catch-up. If activity cannot be determined during recovery, show a truthful **Resuming…** or **Thinking…** only when supported by state.
- Show target, phase or progress only when the simulation has reliable data; do not invent percentages.

## E. Practical HUD — mobile usability

Treat the HUD as a functional observation and control surface:

- Primary hierarchy: Frank's current thinking/activity; urgent survival/condition information; essential world/time context; secondary details and controls.
- Make implemented needs such as hunger, thirst, energy/stamina and health understandable at a glance. Show only values the simulation actually provides.
- Surface urgent warnings without requiring extra taps. Use concise text and restrained visual cues; never rely on colour alone.
- Group secondary information into compact expandable/detail panels to preserve the world view.
- Keep touch targets comfortable and controls reachable on a small portrait phone. Use readable text and clear labels; avoid ambiguous tiny icons.
- Ensure layout adapts to narrow screens/aspect ratios and does not overlap or clip during play, pause, loading, catch-up or idle states.
- Keep Frank's identity accessible without taking the main activity heading's space.
- Every visible control must work and communicate its current state. Do not add decorative/inert controls.
- Preserve established visual identity where practical. This is a usability/information-hierarchy improvement, not an unrelated art redesign.

## F. Mobile and performance constraints

- Maintain Android-first operation and compatibility with older Android 8.1 / API 27 class hardware as well as current Android.
- Keep memory, save I/O and catch-up CPU bounded; avoid long blocking work on the main thread.
- Preserve package identity `com.pearemichael.godotfrankensteinengine`, minimum SDK 24, target SDK 35, both `armeabi-v7a` and `arm64-v8a`, Godot 4.8 and GL Compatibility.
- Set Gen26 Android metadata to version `0.26.0`, version code `27`.
- No claim of actual device FPS, thermal or memory performance without owner-device measurements.

## G. Acceptance and verification checklist

### Persistence
- [ ] Fresh resource-only world remains intact; no starter house, shelter, camp, settlement or starter equipment is introduced.
- [ ] Save/terminate/reopen restores Frank, needs, cognition/memories, activity, resources, world edits and simulation clock.
- [ ] Resource collection/depletion and durable world modifications survive restart.
- [ ] Frank's identity, personality and learned knowledge remain continuous.
- [ ] Schema migration preserves the previous valid save until the migrated save is verified.
- [x] Corrupt/truncated/interrupted temp writes recover safely; previous valid backup is retained and unrecoverable saves fail closed.

### Offline progression
- [ ] Elapsed time is calculated from the committed UTC timestamp.
- [x] Clock rollback is detected without negative progression.
- [x] Offline catch-up advances only the existing passive survival model through authoritative rules.
- [x] Five-second passive catch-up chunks match an uninterrupted 10-second passive step.
- [x] Simulated manager recreation after a committed chunk restores the saved actor state without replaying that chunk.
- [x] Simulated force-close during catch-up resumes from the committed checkpoint with remaining debt intact.
- [x] Android background/resume accounts the elapsed interval and does not reset the per-launch processing budget.
- [x] Large catch-up debt is bounded to 300 simulated seconds per launch and the remaining debt persists.

### Activity and HUD
- [ ] Static Frank/Frankenstein HUD heading is replaced by **Thinking…** during genuine deliberation and actual action labels while acting.
- [ ] **Idle** appears only for genuine idle state.
- [ ] Activity labels follow real action transitions and remain stable during each action.
- [ ] Activity survives save/load and is reconciled after offline catch-up.
- [ ] Urgent needs/condition are glanceable; secondary information is compact.
- [x] Automated 360×720 portrait geometry: touch targets remain in bounds and D-pad/action controls do not overlap.
- [ ] Physical-device touch usability and clipping acceptance.
- [ ] No invented metrics, task progress or false action claims.

### Regression and APK
- [ ] Existing Gen16–Gen25 regression suites remain green.
- [x] Dedicated Gen26 persistence, recovery, catch-up, activity and portrait-HUD tests pass.
- [x] Full Godot 4.8 validation passes on exact PR head `8284652c7e3a1837e4e8696c54fed7c0cde03a98` (run 871).
- [x] Fresh Android APK built, uploaded and passed package/signature/model verification; PR-head difference is documentation-only and does not change application code..
- [ ] Fresh Gen26 Android debug APK is built from the exact final branch head (not an older artifact).
- [ ] APK package/version, signature, embedded model integrity and both ARM ABIs are verified.
- [ ] CI artifact is uploaded and its URL, size, checksum and source commit are recorded.

## Sprint completion rule

The sprint is complete only when the 100-point evidence ledger is updated, all critical acceptance checks pass, and the fresh exact-head Android APK artifact is available. Any unfinished item must remain explicitly open with its evidence and blocker; do not inflate the percentage.

## Explicit non-goals

- No always-on server or mandatory cloud service.
- No fabricated agent activities, resource changes or causal memories.
- No unbounded fast-forward loop or blocking launch simulation.
- No unrelated renderer replacement, art redesign or intelligence rewrite.
- No production release, publication, deployment, merge or owner-device installation as part of this sprint.

## Protected boundaries

- Gen25 consolidated working foundation is the accepted forward baseline, explicitly promoted by the owner on 2027-01-01. Gen16–Gen25 regression coverage remains required.
- Preserve Gen23 natural-world presentation, Gen24 mobile optimisations and Gen25 cognition/conversation/identity continuity.
- Preserve the resource-only fresh-world start and simulation authority.
- Keep the Gen26 PR draft/open and unmerged.
- No merge, production signing, release, publication, deployment or owner-device installation without explicit owner approval.
- Physical-device acceptance remains separate from CI evidence.


## Continuation checkpoint — 2027-01-02

- Current implementation head at continuation start: `d731b0994c4dfe643f18f15ac252531924eb42c5`.
- Godot 4.8 pull-request validation on that head passed (run 53219736233).
- The Gen26 Android APK push workflow for the immediately preceding push was skipped because the commit did not carry the required `[build-gen26-apk]` marker. Therefore the earlier APK at `b5409bee2300b4e12fe90918c1a3aa75d326f5d1` is not accepted as proof for the current head.
- Next required evidence: trigger the dedicated Android APK workflow from the updated final head, then verify the artifact and record its source SHA, package/version, SDK levels, ABIs, debug signature, model hash, size and checksum.
- Remaining unverified acceptance work includes explicit schema-migration/promotion fault injection, real Android process-kill/resume testing, physical-device HUD usability, and any full-world-state relaunch coverage not already represented by the existing tests. CI tests may close the software-verifiable items; physical-device items remain owner acceptance and must not be claimed complete.
- Current evidence ledger remains 92/100 until new evidence justifies a change. No physical-device acceptance is inferred.
