# Gen 28 Sprint Execution Checkpoint

**Status:** Started by explicit owner instruction.  
**Start time (UTC):** 2027-01-02T02:51:28.708Z  
**Planned timebox:** 70 minutes, with the final 10 minutes protected for deep review.  
**Branch:** `feature/gen28-autonomous-navigation-action-reliability`  
**PR:** [#35](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/35), draft/open/unmerged.  
**Predecessor:** Gen27 PR #34, draft/open/unmerged, head `aa890bd5f09c2ee7be40dcb6abc5a16c28944343`.  
**Plan:** `docs/SPRINT/GEN28_AUTONOMOUS_NAVIGATION_ACTION_RELIABILITY_PLAN.md`.

## Authority and boundary confirmation

The owner explicitly instructed: “Start.” This starts the prepared Gen28 70-minute sprint under its saved plan, evidence rules and protected boundaries. This starts implementation within the prepared scope. It does not authorise merge, production signing, release, publication, deployment or owner-device installation.

## Initial verified repository state

- PR #34 is open, draft and unmerged; its recorded head is `aa890bd5f09c2ee7be40dcb6abc5a16c28944343`.
- PR #35 is open, draft and unmerged; it is stacked on the exact PR #34 head above.
- Gen27's authoritative state map identifies existing owners for resident position/rotation, current activity/target/action clocks, inventory, manipulated objects, harvestable interactables, and persistence. It also notes that target restoration currently uses a scene-node name where available and that several retry/watchdog clocks are transient.
- The project operating context says Gen25 is the working forward baseline but Gen16 remains the last owner-accepted baseline; README has older conflicting baseline wording and is lower in the source-of-truth order. Preserve this distinction; do not silently promote a baseline.
- No implementation change has yet been made in this execution checkpoint.

## 00–05 orientation findings

- Preserve the existing `CharacterBody3D` movement/physics path and authoritative interaction mutation boundaries; do not introduce a second movement owner.
- Existing Gen27 state map records action state/target on the autonomous resident and persists activity record and target name in the Gen26 schema-3 snapshot.
- Existing target identity rebinding by node name is a risk to inspect: verify whether stable IDs exist on actual target/resource objects before designing any new identity field.
- Existing short retry delays and travel-watchdog sampling clocks are transient. Determine whether this can cause false resume/completion or only a harmless replan delay; add persistence only if correctness requires it.
- No new action categories, cognition redesign or navigation framework import is in scope.

## Sprint clock and evidence

The 70-minute window begins at the timestamp above. Acceptance points remain 0/100 until tests and artifact evidence pass. The final 10 minutes are reserved for complete-diff/deep review; Android packaging must not start before review and required validation pass. If work or CI extends beyond the window, continue in a labelled follow-on and do not claim completion based on elapsed time.

## Next work

1. Inspect current autonomous resident movement, target selection, arrival, interaction and retry code plus relevant scene/navigation configuration.
2. Trace one existing supported autonomous task from goal selection through authoritative effect and persistence.
3. Define and test the canonical action lifecycle around existing architecture before broad refactoring.
4. Implement the smallest coherent reliable vertical slice; retain fallback work if a dependency blocks progress.


## 17-minute implementation checkpoint (2027-01-02)

- Implemented a one-time native `NavigationRegion3D` bake from the island's static collision geometry in `scripts/main.gd`. The mesh is configured for the resident capsule/height, bounded climb/slope, 0.5 m cell size and monotone partitioning. Bake and navigation-map synchronisation are logged.
- Added a `NavigationAgent3D` child to Frank. Navigation goals update only when the target identity/position changes; `get_next_path_position()` is called from the resident's physics step only while a path is active. `CharacterBody3D.move_and_slide()` remains the sole movement and collision authority. Avoidance remains disabled pending evidence of a multi-agent need.
- Existing local ray steering is used only while the native map is not yet synchronised. It is not treated as global pathfinding.
- Cleared cached navigation goals at target arrival, invalid target, watchdog failure and unconscious transition to avoid stale path updates crossing action boundaries.
- Added `tests/gen28_navigation_agent_test.gd`, a native NavigationAgent3D obstacle-detour test using connected navmesh polygons and a CharacterBody3D obstacle traversal.
- Added the Gen28 navigation test to `.github/workflows/godot-validation.yml`.
- GitHub Actions run 1218 (`53239986332`) is in progress on the then-current PR event head `03d1df39d1d115d511b8f013a015c672c1b175ec`; import/resource validation and main-scene smoke test passed, inherited smoke test was running at last inspection. This run does not yet prove the later stale-goal cleanup commit `79a66440a161503b8c855d74c7901022e83113cf`; exact-head validation is still required.
- No acceptance points awarded yet. Code and scenario evidence are pending; current branch head must be independently validated before any points are credited.
- No APK has been built in Gen28 yet. No protected action has been taken.


## Continued execution checkpoint — 2027-01-02

- Confirmed latest main-scene smoke test passes: Godot 4.8 imports resources and starts the full world; explicit root-source parsing produces 29,864 source vertices and a non-empty navigation bake (4 polygons), with navigation map iteration synchronised.
- The first inherited smoke regression exposed stale Gen27 APK metadata assertions after intentionally bumping Gen28 to versionCode 29 / versionName 0.28.0. Updated the inherited smoke assertions to the Gen28 package identity and output path.
- Corrected the navigation mesh `cell_height` to match Godot's default navigation map (0.25 m), removing the prior map voxel-height mismatch. Earlier logs still contain precision warnings from the pre-correction mesh settings; latest-head CI must establish the final warning state.
- Native NavigationAgent3D now owns supported travel intents including resource collection, food approach, object approach and exploration. CharacterBody3D remains the movement/collision authority; path-follow calls occur once in the physics step.
- Travel watchdog now measures horizontal displacement and performs exactly one bounded re-path attempt while preserving the current target/action. If still stuck, it abandons the action safely and applies existing retry cooldowns. Recovery is bounded; no success is fabricated.
- CI history: run 1229 failed on an inherited Gen27 assertion that still expected versionCode 28 / 0.27.0; that assertion has been corrected. Run 1230 reached the main-scene smoke successfully and was superseded/cancelled after later commits. Run 1231 (head `f22d1bbc94d4ebb9ce123cc2b046c5a6795e8ea3`) was queued at checkpoint time; latest recovery commit `dad2930602661684c4efea016baeba91726322b4` requires its own full validation.
- Native obstacle traversal test is added to the full Godot validation workflow but has not yet been observed passing.
- Android workflow is present with temporary debug signing only, version 0.28.0 / versionCode 29 and ABI/model checks. Its path filters and branch trigger were corrected. It has only been observed as skipped on ordinary push because it intentionally requires manual dispatch or a commit carrying its explicit build marker; APK is not yet built.
- No weighted acceptance points are credited yet: the current implementation is not accepted until exact latest-head tests pass. Save/load action resumption and full end-to-end action outcomes remain outstanding.
- All protected boundaries remain intact: PR #35 is draft/unmerged, no production signing, merge, release, publication, deployment or owner-device installation.


## Exact-head validation and APK trigger checkpoint — 2027-01-02

- Current branch head before this checkpoint: `4d8bc99688ccf5e97ceeb4e357338962c06ecd1c`.
- Godot 4.8 validation run 1236 (`53240821647`) is queued/pending for that exact head; no jobs have started yet, so no test result is inferred.
- Earlier runs were repeatedly superseded by follow-up commits. Run 1231 remains in progress on an older head and is not accepted as latest-head evidence.
- The dedicated Gen28 APK workflow was skipped on ordinary pushes by design; this checkpoint commit includes its documented `[build-gen28-apk]` trigger marker so packaging starts from the new exact head.
- Acceptance-point accounting remains 0/100 until complete, current-head evidence is green. Implementation work is present but not credited as accepted solely on code inspection.


## Fruit-interaction regression diagnosis and correction — 2027-01-02

- Exact-head validation run 1238 (53241073248) failed the inherited fruit survival assertion. Logs show Frank entered seek_food, exhausted the native navigation path, then the watchdog performed a bounded re-path while Frank remained outside interaction range. The assertion failed because fruit was not collected and hunger was not restored.
- Diagnosis: a navigation path can finish at the nearest walkable navmesh endpoint while the interactable's pivot remains outside the baked walkable surface. Treating is_navigation_finished() as a zero-direction terminal condition stranded Frank before the interaction range.
- Corrective change committed as de44787ee4ed3d131b38a14cb4742df7e3d3f0ca: when a native path finishes but a live Node3D interaction target remains beyond the authoritative interaction distance, use the existing short-range collision-aware steering helper for the final approach. Native navmesh remains primary for global routing; the helper is limited to this endpoint/final-approach gap. It does not report arrival or commit interaction effects; existing range and interaction contracts still decide completion.
- Exact-head Godot 4.8 validation run 1239 (53241516421) is now in progress on de44787ee4ed3d131b38a14cb4742df7e3d3f0ca. The previous fruit assertion is not yet considered fixed until this run passes.
- Android APK workflow run 10 (53241512342) was skipped because the explicit APK build marker was not present on this corrective commit. Do not count APK delivery; retrigger only after final application-code head and complete validation pass.
- Acceptance points remain uncredited pending the new exact-head evidence. No protected action has been taken.


## Smart Continue — repeated fruit regression and diagnostics — 2027-01-02

- Owner approved all remaining safe, in-scope Gen28 work; Smart Continue was invoked under the same protected boundaries.
- The rerun of validation run 1239 (53241516421) completed with failure. Godot 4.8 import/resource validation and main-scene startup passed; the inherited Gen16 survival scenario failed again at the assertion requiring Frank to collect fruit and restore hunger.
- Logs show Frank enters `seek_food`, then the travel watchdog reports a bounded re-path; later the resident is in `explore`. The endpoint-steering correction alone did not resolve the regression.
- Added a focused diagnostic line to `tests/smoke_test.gd` (commit `656e98e6e8e18270ad945557259c0393c21f3088`) to capture state, hunger, fruit stock, resident/target positions, target validity/distance, velocity, navigation-goal state, agent-finished state and steering direction at the failure point.
- Next: run exact-head validation, inspect the diagnostic output, then make a targeted correction based on the observed failure mode. Do not award acceptance points until the inherited scenario and Gen28-specific scenarios pass.
- APK remains outstanding and must wait for full validation on the final application-code head. No protected action has been taken.


## Smart Continue — diagnostic root cause and perimeter-goal correction — 2027-01-02

- Diagnostic validation run 1242: `53242197664`, job `164879882976`, failed the inherited fruit-eating assertion.
- Exact diagnostic: Frank remained 2.74 m from a valid target, fruit stock remained 4/5, and native navigation was active but unfinished. Velocity showed movement toward the target. The previous final-approach fallback could not activate because the agent had not reported its path finished.
- Root cause assessment: action navigation was still being directed at the interactable's central pivot, inside/behind its collision footprint. The watchdog then exhausted its bounded retry and the survival intent was displaced before interaction range was reached.
- Corrective change: `scripts/autonomous_resident.gd` now chooses a stable approach point on the reachable perimeter, offset from the interactable pivot by a bounded fraction of the interaction distance. The chosen side is fixed for the active target to prevent goal-orbit/path-reset behaviour. Actual interaction still requires the existing authoritative range and interactability checks.
- Application change commit: `95a7b44e339e4156e00d12086db7555212e77435`.
- Validation on the corrected head is pending. Keep acceptance points unearned until inherited survival, navigation obstacle traversal, failure/recovery and persistence scenarios pass.
- Diagnostic logging remains in the test to capture any subsequent failure. Android APK remains outstanding and must be built from the final validated application-code head only.


## Smart Continue — navigation arrival-tolerance correction — 2027-01-02

- Validation run 1244 (53242454746), on the PR merge ref containing application commit `95a7b44e339e4156e00d12086db7555212e77435`, failed the inherited Gen16 fruit-survival assertion. Import/resource validation and main-scene smoke passed; the inherited smoke failed before later regression steps could run.
- Diagnostic: Frank was 3.64 m from a valid fruit target with fruit stock unchanged, while NavigationAgent3D remained active and moving toward its goal. This did not demonstrate a successful perimeter arrival.
- Code inspection found a concrete tolerance mismatch: interaction approach points were placed 1.6 m from the target, but NavigationAgent3D's `target_desired_distance` was 1.45 m. The agent could therefore accept a path endpoint with little remaining margin before the authoritative 2.1 m interaction radius, leaving local steering to close a potentially blocked final gap.
- Corrective change `ab5e07aceecdb32a7ba3b4d0d5c4a01f715883dd`: reduce `target_desired_distance` to 0.2 m while preserving the existing 0.45 m path-corner tolerance and authoritative interaction range.
- Regression guard `b0c1a62b315424b74823db6304d5ce9c2096ccc3`: assert the resident's native navigation arrival tolerance remains at or below 0.25 m.
- This is a targeted, evidence-motivated correction, not proof of resolution. New exact-head Godot 4.8 validation is required; inspect the fruit diagnostic and subsequent inherited/Gen28 tests before awarding points. APK remains blocked on complete validation and final application-code head.


## Smart Continue — preserve survival intent through bounded recovery — 2027-01-02

- Validation run 1247 (`53242725675`) failed the inherited fruit survival assertion after import/resource validation and main-scene startup passed. Diagnostic showed `seek_food` received one bounded re-path, then a second watchdog failure cleared the target, changed state to idle, and applied an eight-second food retry delay. The next goal-selection cycle consequently chose exploration; fruit remained uncollected.
- Root cause: the watchdog's second-failure branch treated a recoverable navigation problem as grounds to abandon an active survival action, and the goal selector did not preserve an active food intent during its retry cooldown.
- Corrective application commit `feb79f1a5371f24f6a85021fb343570b48718fa5`: when a valid food target remains after the bounded re-path, preserve `seek_food` and its target, stop movement briefly, and retry after a two-second backoff. The goal selector continues prioritising the active food action during that backoff. Actual collection remains subject to existing target validity, interaction range, and authoritative interactability checks.
- This correction addresses the demonstrated intent-loss cause; it does not yet prove the target is reachable or that fruit collection succeeds. Exact-head Godot 4.8 validation and subsequent obstacle, persistence, inherited-regression, and diagnostic checks remain required.
- APK remains outstanding and must be built and independently verified from the final validated application-code head. No merge, production signing, release, publication, deployment, or owner-device installation is authorised.
- Verified acceptance remains 0/100 pending test evidence.


## Smart Continue — fruit route progress investigation — 2027-01-02

- Godot 4.8 validation run 1248 (`53244423134`) completed with failure in the inherited FRANKENSTEIN/island/controls smoke scenario, before Gen16 and subsequent checks could run. Import/resource validation and main-scene smoke passed.
- Fruit diagnostic: Frank retained `state=seek_food` and a valid fruit target, but fruit stock remained 4/5 and target distance was 26.28 m at the 22-second scenario limit. Navigation remained active and the resident had nonzero movement velocity; two bounded re-path messages were recorded. Hunger remained 24.53, so the expected eating/recovery never occurred.
- This demonstrates the previous survival-intent correction prevented premature abandonment but did not establish successful route progress/arrival. Do not count the fruit scenario as passed.
- Follow-up diagnostic instrumentation commit `717c9d9f019dfdb5bed811ccd3d8f13d5b7df0a4` adds the native navigation target, next path point, path index and full path to the fruit failure diagnostic. This is test-only instrumentation to distinguish a bad/disconnected navmesh route from path-follow/movement failure; no speculative movement behavior change has been made.
- Next: run the instrumented fruit scenario, inspect actual route geometry and subsequent regressions, then make a narrowly evidenced correction. Re-run full Godot 4.8 validation against the exact final application-code head. APK remains blocked until the full suite passes.
- Acceptance remains 0/100. PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation.


## Smart Continue — navmesh source isolation correction — 2027-01-02

- Instrumented validation run 1250 (`53244640888`) reached the inherited fruit-survival scenario and failed again. Import/resources and main-scene smoke passed.
- New route diagnostic exposed the underlying navigation defect: the fruit goal was at `(-2.05, 1.13, -8.79)`, but the NavigationAgent3D path contained only two identical points at approximately `(-18.64, 3.5, 10.68)`, with path index 0 and no route toward the target. Frank's movement direction therefore followed a degenerate route despite a live target and active agent. The world bake reported only four polygons.
- Root cause is now narrowed to navigation source geometry selection: parsing all static colliders from the full procedural world admitted unrelated elevated/resource collider geometry and produced a tiny disconnected navmesh rather than the island's actual walkable surface.
- Corrective application commit `158f86bba0d724a5df3ef062cb93958e7208b523`: mark the island terrain/cliff node as the dedicated navigation source group and bake mesh-instance geometry from that group only. This excludes tree/resource props and their elevated collider tops from the walkable surface. It is an evidence-based source isolation change; successful bake topology, fruit collection and obstacle traversal remain unverified.
- Next validation must inspect polygon count and fruit route path at the new exact head. Continue inherited tests only if the fruit assertion passes; fix further demonstrated failures. No APK until full validation passes.
- Verified acceptance remains 0/100. PR #35 remains draft/open/unmerged. All protected boundaries remain unchanged.


## Smart Continue — isolated island mesh bake follow-up — 2027-01-02

- Validation run 1251 (`53244867067`) reached main-scene startup after import/resources passed, but failed the navigation-bake nonempty-polygon assertion. The isolated mesh-instance source produced 21,024 source vertices and zero polygons. This disproves mesh-instance-only parsing as a viable bake configuration for the current procedural terrain.
- Corrective follow-up application commit `034480c6d0059509f3c9c71e7c5bf1e4013f909b` changes the isolated island source parser to include both mesh instances and static colliders. The source remains restricted to the dedicated island terrain/cliff group, so unrelated resource/tree collider geometry stays excluded.
- Next exact-head run must establish a nonempty connected walkable navmesh, then inspect fruit route path points, actual collection, inherited tests and the standalone obstacle traversal test. No further code change until that evidence is available.
- Acceptance remains 0/100; APK remains outstanding. PR #35 remains draft/open/unmerged and all protected boundaries remain in force.


## Smart Continue — procedural terrain source correction — 2027-01-02

- Validation run 1252 (`53244956332`) passed import/resource validation but failed main-scene startup: the island-only mesh-plus-collider parser produced 42,048 source vertices and zero walkable polygons. This establishes that broad scene parsing is not producing usable walkable geometry for the current generated island.
- Corrective application commit `f3489f1e77d38e292103b09dddb72abbe7781e30` now supplies the navigation baker directly with the exact upward-wound procedural terrain triangles already used to create `IslandCollision`, via `NavigationMeshSourceGeometryData3D.add_faces()`. This removes runtime RenderingServer mesh parsing and excludes cliff/resource/elevated geometry from the navigation source.
- Next exact-head validation must confirm Godot 4.8 accepts the direct face source and produces a nonempty, connected navmesh; then inspect Frank's path and fruit collection. Do not award points or build the deliverable APK until the full inherited and Gen28 suite passes.
- Acceptance remains 0/100. PR #35 remains draft/open/unmerged. Protected approval boundaries remain unchanged.


## Smart Continue — procedural navigation winding correction — 2027-01-02

- Validation run 1253 (`53245102570`) passed project import but failed the main-scene navigation-bake assertion. The direct terrain-face source contained 20,448 vertices but still baked zero polygons. It also logged `!is_inside_tree()` because the source transform was read from `island.global_transform` before the island entered the tree.
- Consulted the official Godot 4.8 `NavigationMeshSourceGeometryData3D.add_faces()` API documentation. It explicitly requires clockwise input winding. The existing island collision faces are intentionally upward-wound; passing them unchanged caused the navigation source to be reversed by the API and rejected as non-walkable. This is the demonstrated reason for the zero-polygon bake.
- Corrective application commit `4d976e4955957f715d0818c8cfb790c552c00cc5`: reverse each triangle only for the navigation source, retaining the original upward-wound faces for terrain collision/rendering; use the island's local transform instead of querying a global transform before tree entry.
- Next exact-head validation must establish nonzero navigation polygons and inspect the fruit path/collection diagnostic. Then run all remaining inherited and Gen28 tests. No acceptance points credited and no APK accepted yet.
- PR #35 remains draft/open/unmerged; protected boundaries remain unchanged.


## Smart Continue — final approach interaction-range correction — 2027-01-02

- Validation run 1254 (`53245205422`) passed import/resource validation and main-scene startup. The procedural terrain source now bakes 331 navigation polygons.
- The inherited fruit scenario followed a real multi-waypoint route from the resident's start to the fruit tree. Diagnostic at failure: resident-to-target distance 2.14 m, authoritative interaction radius 2.10 m; nav path reached the final approach waypoint, but horizontal velocity was zero and cached navigation goal had been cleared.
- Root cause: `_navigation_direction_to_target()` cleared the route at `stop_distance + 0.05`, while `_move_to_food()` only entered collection at `distance <= INTERACTION_DISTANCE`. This left a 5 cm dead band in which the resident stopped before becoming eligible to interact.
- Corrective application commit `1445e4b15bddc82ae768e9f04fe86eb1a5b4bb7b`: tighten navigation arrival clearing to `stop_distance + 0.001`, allowing movement to continue until the same authoritative interaction boundary used by collection.
- Next: validate exact final application head; inspect fruit collection and hunger recovery; continue every inherited regression and Gen28-specific navigation, persistence and action test. APK remains outstanding until all validation passes.
- Verified acceptance remains 0/100 pending the complete evidence set. PR #35 remains draft/open/unmerged. No protected action taken.


## Smart Continue — fruit survival passed; watchdog regression timing aligned — 2027-01-02

- Validation run 1255 (`53245326444`) proves the fruit survival correction works: the diagnostic showed hunger restored to 59.10 (>42 warning threshold), fruit stock reduced from 5 to 3, and the resident had completed the food approach/collection. This is the first successful end-to-end fruit survival result on the native navigation bake.
- The same inherited smoke test then failed a later watchdog assertion. Test setup called the watchdog only three times: the first two calls correctly triggered one bounded re-path, and the third call had only accumulated two seconds toward the second four-second stuck threshold. The assertion expected abandonment before the bounded retry had actually been given its full observation window.
- Test-only correction `22efc4214fd3037a7d0f796fa576c3f5272c4f40`: explicitly assert that the first stuck detection preserves `seek_water` and records exactly one recovery attempt, then provide the additional observation interval before asserting safe abandonment and cooldown.
- This aligns the regression with the implemented two-stage watchdog lifecycle; it does not weaken the recovery requirement. Next exact-head run must pass this assertion and continue through all remaining inherited and Gen28 tests.
- Acceptance remains 0/100 pending full suite evidence. APK remains outstanding. PR #35 remains draft/open/unmerged; protected boundaries unchanged.


## Smart Continue — fruit, watchdog and native object-approach regression — 2027-01-02

- Validation run 1256 (`53245468993`) confirms the inherited fruit survival scenario now passes: hunger reached 59.10, fruit stock fell from 5 to 3, and Frank completed the food task. The revised watchdog regression also progressed past its prior assertion, confirming one bounded re-path is preserved before final abandonment.
- The next inherited smoke assertion failed in the Gen15 object-approach fixture. The test invoked `_move_to_manipulable_object()` immediately after assigning a new target and synchronously expected nonzero velocity. Under Gen28's event-driven NavigationAgent3D integration, that first call only submits the goal; the path direction is produced during the physics-step `_update_navigation_path()`. The test therefore asserted before the navigation system had one physics update to publish a route.
- Test-only correction `23d97d89f067c61114d794e6081f8195efb63c26`: allow two physics frames after submitting the object goal, invoke the movement update again, and print route/velocity diagnostics before asserting approach movement. This preserves the real asynchronous navigation lifecycle rather than weakening the movement requirement.
- Next exact-head validation must inspect the object diagnostic and continue through all inherited and Gen28 tests. Acceptance remains 0/100 until the full suite passes; APK remains outstanding.
- PR #35 remains draft/open/unmerged; protected boundaries remain unchanged.


## Smart Continue — inherited Gen20 empty-map fallback correction — 2027-01-02

- Validation run 1257 (`53245628408`) passed the full inherited FRANKENSTEIN/Gen7–14 smoke test, Gen16 survival/material tests, Gen17 cognitive tests, both Gen18 provider tests, and Gen19 resource-only world test. It then failed the Gen20 distant-water discovery scenario before later checks could run.
- Root cause: the isolated Gen20 fixture has no NavigationRegion3D. Godot's default navigation map can still be valid and have a positive iteration ID while containing no regions. Gen28 readiness logic incorrectly treated that empty map as usable, queued a native goal that could never produce a path, and returned zero velocity instead of using the intended local-steering fallback.
- Corrective application commit `19c3af5806657bdb8d3e9ce5f2fd9f9c2e3274b2`: `_navigation_map_is_ready()` now also requires at least one region in the map. A genuinely baked world uses NavigationAgent3D; an empty/unconfigured map uses the existing bounded local-steering fallback.
- Next exact-head validation must pass Gen20 freshwater discovery, then continue Gen20 survival, Gen21–27 inherited checks, Gen28 native obstacle traversal and persistence checks. Acceptance remains 0/100 pending complete evidence. APK remains outstanding.
- PR #35 remains draft/open/unmerged. Protected boundaries remain unchanged.


## Smart Continue — pond navigation assertion timing correction — 2027-01-02

- Inspected failed exact-head validation run 1266 (53245743889), PR merge checkout 30548781d3bb6f9ff4bea3b42c550c60ce4b34ae, and the complete failing job log. Project import, main-scene startup and the native navigation bake passed; the bake reported 20,448 source vertices and 331 polygons.
- The failure was the Gen20 independent survival fixture's immediate velocity assertion at line 44, directly after _move_to_resource_target() submitted a new NavigationAgent3D goal. The implementation deliberately publishes the path and direction in _physics_process() via _update_navigation_path(); the test asserted synchronously before that physics step. This is a test lifecycle/timing defect, not evidence that pond navigation failed after path publication. The run's later watchdog messages were from the still-running process after the assertion had already failed and do not establish a second pond-specific failure.
- Corrected tests/gen20_independent_survival_cycle_test.gd in commit 6a56b2ea2b69f3c3cbad8ea3b930ff8205b2dd2a: assert that the native goal is submitted, await up to four physics frames for Godot to publish the path, then assert positive velocity toward the pond. This preserves the real asynchronous navigation lifecycle and does not weaken the movement requirement.
- Exact-head validation on this test correction is pending. Do not infer success until the fresh run passes the pond assertion and the remaining Gen20 survival, inherited Gen21–27, Gen28 obstacle traversal and persistence checks.
- Acceptance remains 0/100 pending complete evidence. APK remains blocked on full exact-head validation and deep review. PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation.


## Smart Continue — Gen26 fixture parse correction — 2027-01-02

- Exact-head validation run 1268 (53246422850), branch head `87920c2822740e1420b2bce79bd40e77b22714d8`, completed with failure. Project import, main-scene startup, all checks through Gen25, Gen20 freshwater discovery and the previously failing Gen20 independent pond survival cycle passed. Native navigation bake remained non-empty at 331 polygons.
- The first downstream failure was a GDScript parse error in `tests/gen26_persistence_test.gd` at line 47: `_travel_recovery_attempts` and `_last_action_cancel_reason` were dedented to the script class body instead of remaining members of the nested `FakeResident` class. Godot therefore did not execute Gen26 persistence assertions; this run is not evidence of a persistence-runtime defect.
- Corrected only those two member indentations; no assertions or runtime persistence behaviour were changed. Fresh exact-head validation is required to establish the Gen26 test outcome and continue the skipped Gen26 mobile HUD, Gen27, Gen28 obstacle traversal, process-restart persistence and Gen23 graphics checks.
- Run 1268 produced no artifacts. Android validation APK remains outstanding. Acceptance remains 0/100 until all required evidence passes. PR #35 remains draft/open/unmerged; no production signing, merge, release, publication, deployment or owner-device installation.


## Smart Continue — Gen27 stale-food watchdog test timing — 2027-01-02

- Exact-head validation run 1269 (53246779384), PR merge checkout for head `303bc9e491f83ee3565d20a56d3e6c8b014b3243`, completed with failure at `tests/gen27_survival_status_test.gd:83`. Project import, main scene, inherited smoke, Gen16–25, Gen26 persistence, Gen26 portrait HUD, Gen27 simulation correctness and Gen27 resource transaction conservation all passed. Gen20 pond survival remained green.
- The log showed exactly one `GEN28 NAVIGATION: bounded_repath state=seek_food attempt=1`. Source inspection confirms the watchdog requires a full additional four-second no-progress observation after that first bounded re-path before it abandons a stale target and starts the eight-second retry cooldown. The test supplied only the first four-second interval (two 2-second calls), then asserted the post-second-interval state. This is an incomplete test observation window, not evidence of a broken watchdog implementation.
- Updated the test to assert that the first bounded re-path preserves `seek_food` and records one recovery attempt, then supply the second full four-second observation interval before asserting safe abandonment, null target and the eight-second food retry. No runtime code or acceptance condition was weakened.
- Fresh exact-head validation is required. Gen28 obstacle traversal, separate-process persistence and Gen23 graphics remain unexecuted in run 1269 because the earlier test failure stopped the workflow. APK remains outstanding; acceptance remains 0/100. PR #35 stays draft/open/unmerged; no production signing, merge, release, publication, deployment or owner-device installation.


## Smart Continue — Gen28 navigation fixture polygon winding correction — 2027-01-02

- Exact-head validation run 1270 (`53246948927`) passed project import, main-scene startup, the full inherited smoke, Gen16–27 checks (including Gen20 pond survival, Gen26 persistence/HUD and Gen27 simulation/resource/watchdog tests). It then failed `tests/gen28_navigation_agent_test.gd:95`: the synthetic obstacle-detour NavigationMesh did not return the expected multi-waypoint path. Separate-process Gen26 persistence and Gen23 graphics were skipped after the failure.
- The test fixture constructed each NavigationMesh polygon in upward-wound order, whereas Godot's navigation polygon convention is clockwise when viewed from above. The production procedural source already reverses upward-wound terrain triangles before feeding them to the navigation bake. This mismatch made the fixture's manually-added polygons invalid for the intended connected corridor.
- Corrected only the synthetic fixture's polygon vertex order in commit `7e65c3832844b052477f345edc3afa205753104c`, with a comment explaining the winding convention. No production navigation logic or acceptance assertions were relaxed.
- The new exact-head workflow must prove map synchronisation, connected multi-waypoint detour, physics-owned CharacterBody3D movement and target arrival, then continue through separate-process persistence and Gen23 graphics. Acceptance remains 0/100 pending complete validation. APK and deep review remain outstanding. PR #35 stays draft/open/unmerged; no production signing, merge, release, publication, deployment or owner-device installation.


## Smart Continue — Gen28 populated-region publication ordering — 2027-01-02

- Exact-head validation run 1279 (`53248209705`) passed project import, main-scene startup, the full inherited smoke, Gen16–27 tests, and Gen27 terminal survival. Gen28 navigation failed; separate-process Gen26 persistence and Gen23 graphics were skipped as a consequence.
- Published-map diagnostics showed one registered region and nine mesh polygons, but `map_get_closest_point()` returned `Vector3.ZERO` for both actor start and target, and the map path was empty. The fixture assigned `navigation_mesh` only after adding the empty `NavigationRegion3D` to the scene tree. Its readiness loop could therefore observe the iteration from the empty region and exit before the populated mesh was synchronised.
- Corrected the test to assign its complete mesh before scene-tree registration. Corrected production ordering the same way: bake first, assign the populated mesh, then register the region. Production now waits for positive map and region iteration IDs after registration, with a bounded timeout and an explicit error if synchronisation does not occur. No navigation, movement, detour, or arrival acceptance assertion was weakened.
- Commits: production ordering/readiness `a014e1d048b234ac6e93c8f34afb7e7a9fc53e72`; test fixture ordering `44fe39686e98c075154d7eee025dfc1a6021d7f7`. The latter is the current application-code head at checkpoint creation.
- Fresh exact-head validation must confirm that the populated mesh is visible to the map, the multi-waypoint route goes around the missing centre tile, physics-owned movement reaches the target, and then complete separate-process persistence and Gen23 graphics. Acceptance remains 0/100; deep review and Android debug APK remain gated on full validation. PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation.


## Exact-head validation and deep review — 2027-01-02

- Latest application-code head before the documentation-only APK trigger: `07f93431f1c38de413b2a6bae043f6ad335562b9`.
- Exact-head Godot 4.8 validation run 1309 (`53253829130`) completed successfully on that head. All 27 workflow steps passed: project import, main-scene startup, inherited FRANKENSTEIN/Gen7–14 smoke, Gen16–Gen27 regressions, Gen28 populated native navigation/obstacle detour/physics-owned movement/arrival, Gen28 local steering fallback and blocked-corridor safety, Gen26 persistence across separate Godot processes, and Gen23 graphics.
- Navigation diagnostics: production bake reports 20,448 source vertices, 331 polygons and synchronised map iteration 2. The synthetic Gen28 route test reports a 10-point route around the missing centre tile and confirms arrival without teleportation. The local steering test confirms a progress-making detour, direct movement on a clear corridor, a stop when all progress-making corridors are blocked, and no movement for an invalid target.
- Persistence diagnostics: separate writer and reader processes both emit their expected PASS messages. Gen28 restore tests prove valid stable-ID targets resume only after clearing stale route/velocity state; changed target identity cancels and stops movement. The stable-target lookup now recognises `stable_id`, `stable_object_id` and `stable_resource_id`.
- Deep-review fixes included: removing the duplicate `_build_pond()` startup call and asserting exactly one inland pond; clearing cached navigation goals and CharacterBody3D velocity on snapshot application; adding the missing Gen26 process-restart fixture fields and bounded CI invocation/error checks; registering the local steering regression in CI; adding 60-degree detour candidates and rejecting lateral routes that do not reduce distance to the target.
- Non-failing diagnostics retained for follow-up rather than hidden: Godot reports `agent_height` is ceiled and `agent_max_climb` is floored to the configured 0.25 m navigation cell-height units. The inherited Gen27 resource-transaction test reports two ObjectDB instances leaked at exit despite passing its assertions. Watchdog `bounded_repath` messages occur in the intended no-progress recovery scenarios. No SCRIPT ERROR or ERROR was emitted by the successful latest-head run.

### Deep-review acceptance gaps — Gen28 remains active

1. The runtime still uses the resident's state string and target as its operational action authority. The persisted `activity_record` is assembled from those fields at save time; it is not yet the complete canonical runtime action record required by the plan. Missing explicit fields include a unique stable action ID, goal, preconditions, start time, timeout/retry budget, and authoritative result.
2. Restore now validates stable target identity and clears stale movement, but it does not yet revalidate every action-specific target availability/state/precondition before resuming.
3. HUD activity remains state-derived; it does not yet expose the complete canonical target/phase/result/cancellation lifecycle.
4. The native obstacle-detour test uses a deterministic synthetic navigation topology. Production baking currently feeds the procedural island terrain faces; static interactable collision geometry is not yet represented as carved navigation obstacles. Validate representative production-world obstacle routing before awarding the full navigation acceptance area.
5. The inherited and focused tests are green, but the full plan's per-supported-action success/failure/interruption matrix is not yet complete. Do not claim 100-point Gen28 acceptance from the green inherited suite alone.

These are recorded as remaining Gen28 acceptance work, not silently deferred or marked passed. The APK is a required validation artifact and may be built from the exact latest source commit, but its existence will not imply full Gen28 acceptance. PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation is authorised.

## Exact-head Android debug APK request

- The dedicated APK workflow remains debug-only: it creates a temporary Android debug key in CI, verifies the package/version, model digest, both configured ARM ABIs, signature, APK checksum and source SHA, and uploads a 30-day validation artifact.
- The APK workflow path filter now includes this checkpoint document. This documentation-only commit carries the explicit `[build-gen28-apk]` marker so the workflow can be triggered from the latest verified source head.
- This request does not authorise production signing, release, publication, deployment, PR merge or owner-device installation. Independently verify the artifact and embedded source SHA before reporting it available.


## Gen28 Android debug APK — built and independently verified

- Dedicated Android workflow run 1312 (`53254064488`) completed successfully from source commit `4d26a34e4640ffb12f60935c3f76c941419f968c`. All 20 workflow steps passed, including plugin/AAR build, Godot 4.8 Android export, APK signature verification, package/version checks, ABI/native-library checks, model digest verification and artifact upload.
- The repository diff from the validated application-code head `07f93431f1c38de413b2a6bae043f6ad335562b9` to APK source commit `4d26a34e4640ffb12f60935c3f76c941419f968c` contains only the APK workflow path-filter addition and this checkpoint documentation; no application code changed after the 27/27 exact-head application validation.
- Exact latest repository-head Godot validation run 1313 (`53254068745`) also completed successfully on `4d26a34e4640ffb12f60935c3f76c941419f968c`: 27/27 steps passed.
- APK: `Gen28-Godot-Frankenstein-Engine.apk`; 301,873,995 bytes; package `com.pearemichael.godotfrankensteinengine`; versionCode 29 / versionName 0.28.0; minSdk 24 / targetSdk 35; ABIs `arm64-v8a` and `armeabi-v7a`.
- Signature: temporary CI-generated Android debug certificate, DN `CN=Android Debug, O=Android, C=US`; APK Signature Scheme v2 verified. This is not production signing and does not alter the production signing identity.
- Embedded LiteRT-LM model SHA-256: `ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37`. Required Android runtime/model entries for both configured ABIs are present; LiteRT-LM JNI inference is arm64-only and the 32-bit ABI uses the deterministic fallback.
- APK SHA-256: `d22fa7e23a34d89f6931902f5ff9b9e8eb68105621660a8b6c2c1b20d69ad604`.
- Uploaded artifact ID: `18446584934`, name `Gen28-Godot-Frankenstein-Engine-Android`, ZIP size 197,502,283 bytes, GitHub artifact ZIP digest `20ec44702db84450f3a36cdcdf0ae25f9f220ed2397db20de348521d19ed54af`, expires 2027-02-01.
- Independent artifact check: downloaded and extracted the artifact ZIP; verified its ZIP SHA-256 against GitHub's artifact digest, the APK SHA-256 against the packaged checksum file, the embedded source commit, APK package/version metadata, embedded model digest and all required native-library/model entries. The APK file is recognised as an Android package. The CI's `apksigner verify` independently reported the v2 signature valid and the debug certificate identity above.
- Non-blocking export diagnostics: Godot logged `ERROR: No project icon specified` and `ERROR: EditorSettings not instantiated yet when getting setting "export/android/shutdown_adb_on_exit"`, but also reported `Build complete.`; the resulting APK passed signature, metadata, model, ABI, checksum and upload verification. `WARNING: Scan thread aborted...` and one ObjectDB leak were also logged at shutdown. These do not invalidate the artifact; missing project icon and shutdown diagnostics remain cleanup items.
- CI action deprecation warnings were emitted for setup-java v4 and Node.js 20-based actions. They do not affect this build's verification result and can be addressed in a later workflow-maintenance pass.
- Artifact is a validation/debug deliverable only. No owner-device installation, production signing, release, publication, deployment or PR merge occurred. The deep-review acceptance gaps above remain open; Gen28 is not declared complete.


## Smart Continue — exact-head validation 2027-01-02

- Godot 4.8 validation run 1316 (`53255527993`) completed successfully on application commit `43200621bc38f2b080b694b4ab4b4c199ae5a926`: all 27/27 jobs/steps passed.
- This includes Gen28 native obstacle traversal, local steering fallback and blocked-corridor safety, action-specific restored-target revalidation, separate-process persistence, and all inherited Gen16–Gen27 checks.
- The dedicated APK workflow run 79 (`53255526549`) was created for the same commit but its build job was skipped because the push commit message did not contain the required `[build-gen28-apk]` marker. This is a trigger-condition outcome, not an APK build failure.
- This checkpoint-only commit carries the marker to trigger a fresh debug APK build from the current source tree. Re-run exact-head validation on the resulting commit and independently verify the APK artifact's source SHA, package/version, ABIs, signature, model digest and checksum.
- The deep-review gaps remain open: canonical runtime action record/lifecycle, complete per-action success/failure/interruption matrix, full HUD lifecycle integration, and representative production-world obstacle routing. A successful APK is a required validation artifact, not Gen28 acceptance closure.
- PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation.



## Canonical runtime action lifecycle — Smart Continue 2027-01-02

- Added a live resident-owned canonical action record with unique actor-scoped action IDs, goal family, current phase, active/terminal status, result state, start timestamps, elapsed time, timeout budget, retry budget/count, stable target identity/name, precondition snapshot and cancellation reason.
- Runtime lifecycle synchronises at the simulation boundary and is exposed through `get_action_record()`; snapshots now persist the canonical record rather than synthesising one solely from the resident state string. Restore retains the action ID/phase and sequence counter, while the existing target-identity and action-specific availability gate remains fail-closed.
- The portrait HUD now displays action phase, target, result and cancellation context separately from the activity heading. Persistence and HUD regression tests were extended to assert canonical record round-trip and visible lifecycle detail.
- Fresh Godot 4.8 exact-head validation is required for the new application/test commits. The APK workflow is path-filtered and requires the `[build-gen28-apk]` push marker (or workflow_dispatch); this checkpoint-only commit carries the marker to build a debug APK from the latest source head. Independently verify the uploaded artifact and embedded source SHA before calling it current.
- Remaining action-result semantics still require explicit per-action outcome instrumentation and a complete supported-action success/failure/interruption matrix; do not equate an automatically observed transition to idle with proven success. Production-world obstacle routing also remains an open acceptance item.
- PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation.



## Canonical action persistence regression follow-up — 2027-01-02

- Exact-head validation on `be10811c963a3a6a522e3c66cf49095fee638040` reached the Gen26 persistence regression and failed one new assertion because the test's fake resident used the legacy snapshot fallback instead of implementing the canonical action record contract. Earlier import, startup, Gen16–Gen25 checks passed.
- Updated the persistence fixture to model the resident-owned canonical record, then made restore preserve the action sequence and made all fail-closed restore cancellations write a terminal `cancelled` status/result, explicit reason and false target-availability precondition.
- Added regression assertions for terminal cancellation and action-sequence monotonicity. These changes require fresh full exact-head validation; the failed run is not being counted as accepted.
- Trigger the dedicated debug APK workflow from the latest code/test head using the required `[build-gen28-apk]` marker. Artifact must match the exact final commit and pass independent metadata, ABI, debug signature, model digest, source SHA and checksum verification.
- Remaining acceptance gaps: production-world obstacle geometry validation and full supported-action outcome matrix with explicit success/failure/interruption results. Do not infer success merely from a state transition to idle.
- PR #35 remains draft/open/unmerged. No production signing, merge, release, publication, deployment or owner-device installation.


- Follow-up exact-head smoke test found and isolated a duplicate local `saved_action_id` declaration in the restore-sequence update; removed the duplicate. The preceding parse/import had passed, but the main-scene smoke test failed on this declaration. Revalidate this correction at the new exact head before acceptance.
