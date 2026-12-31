# Gen 6 — Third-Person Island World (30-Minute Sprint)

Status: IN PROGRESS — owner authorised implementation on 2026-12-31. This document remains the approved scope and acceptance checklist.

## Agreed goal
Deliver a playable Android debug increment that carries forward Gen 5's perspective, atmosphere, debugging, touch UI, physical interactions and stability work, while replacing the spherical planet with a normal island surrounded by ocean and changing the player to a visible third-person stick-man.

The stick-man is a scale/rig prototype, not final art. Build a reusable humanoid Skeleton3D rig with a separate visual layer so a later character skin can bind to the same skeleton without replacing the movement controller.

## Repository and baseline
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 5 source branch: `feature/gen5-planet-perspective-scaling`.
- Gen 5 source head at preparation: `129057843050b0db968e5cb180efbeb440904595`.
- Gen 5 PR #5 remains open, draft and unmerged; preserve it unchanged.
- Gen 6 feature branch: `feature/gen6-third-person-island`, created from the exact Gen 5 head above.
- Gen 6 draft PR target: Gen 5 branch, so the full Gen 5 change set remains in the ancestry and PR #5 is not rewritten.
- No merge, production signing, release, publication, deployment or installation.
- Android physical acceptance remains owner testing on Sony Xperia L3 / Android 8.1 (API 27).

## Important baseline finding / first task
The latest validation run on the Gen 5 head, run 52899926452, failed in its regression-test step. Inspection confirms `tests/smoke_test.gd` currently contains only the SceneTree declaration and no test body / PASS output. The main-scene smoke step and project import passed; the failure is the missing regression-test implementation/expected PASS marker. The Android workflow on the same head passed (run 52899926469). Repair and replace the stale Gen 5-only smoke coverage with complete Gen 6 regression coverage on the Gen 6 branch before feature integration. Do not assume Gen 5 is clean until the new validation passes.

## Preserve from Gen 5 (adapt where planet-specific)
- Realistic perspective projection; natural 70-degree camera lens unless testing justifies a small adjustment; explicit near/far clipping.
- Lightweight atmospheric depth/haze compatible with Godot 4.8 Compatibility renderer; no volumetrics or expensive post-processing.
- Lightweight opt-in debug diagnostics, updated from planet measurements to island/player/camera/grounding/scale diagnostics.
- Responsive movement, grounded acceleration/deceleration, air control, jump and robust floor contact.
- Always-visible D-pad as first-run touch movement, optional swipe movement, separate camera-look touch input, settings persistence and focus-loss input reset.
- Six grabbable physics props, dynamic spring/damping carry, physical drop with momentum, throw impulse, interaction reticle and feedback.
- Godot 4.8, Compatibility renderer, Android landscape, 60 FPS target, ARMv7 + ARM64, Android 8.1 minimum.
- Existing PR/manual-only CI trigger policy; no duplicate push + PR builds.
- Preserve the working project identity/package ID and all existing controls/settings behaviours.

Planet-specific systems that must be replaced, not copied blindly:
- Replace radial gravity and radial surface alignment with conventional world-down gravity and grounded CharacterBody3D movement.
- Replace spherical terrain mesh/collision and radial prop placement with island terrain mesh/collision and world-up placement.
- Replace first-person camera with third-person follow camera and camera-relative movement/look.
- Adapt diagnostics/tests from planet radius/radial alignment to island dimensions, ground contact, camera follow and scale consistency.

## World and scale design
- Normal island on a flat world plane, surrounded by a visible ocean; explicitly not a floating island.
- Use a deterministic, low-poly procedural island with a walkable central plateau, sloping hills, a beach/coast transition and a clean coastline.
- Generate visual terrain and collision from the same vertex/triangle data. No separately scaled visual mesh or mismatched collision.
- Use a simple static ocean surface extending beyond the island; prefer a low-cost opaque material and subtle colour/depth cue over expensive water simulation.
- Re-place the existing lightweight trees, bushes, rocks, grass and six physics props on valid island ground. Keep placement deterministic.
- Initial scale convention: 1 Godot unit = 1 metre; player collision height approximately 1.8 m; props/vegetation sized relative to the player. Island dimensions should be large enough to read as a natural island from the third-person camera but remain a compact low-cost scene. Treat dimensions as tunable data, not hard-coded art scale.
- Keep mesh density, material count, shadows, physics bodies and draw calls conservative for Xperia L3. No large textures, native extensions or imported asset packs.

## Character and camera design
- Player remains a CharacterBody3D with a separate collision capsule; visual body must not define or distort collision.
- Visible neutral stick-man with clear head, torso, arms and legs for scale and grounding inspection.
- Add a reusable Skeleton3D with named humanoid bones (root/pelvis, spine/chest, neck/head, upper/lower arms/hands and upper/lower legs/feet). Keep the skeleton independent of the visible primitive stick-man geometry.
- Establish rest transforms and a Skin-compatible skeleton structure so a future skinned character mesh can bind to the same bone names/hierarchy.
- Provide basic idle and locomotion/jump pose feedback if achievable within the sprint; prefer a small AnimationPlayer/AnimationLibrary or light procedural bone pose, not a large animation dependency. Do not sacrifice the working third-person movement/grounding slice for animation polish.
- Third-person follow camera behind/above the player with collision-aware boom (SpringArm3D or equivalent), sensible distance and no camera clipping through the ground. Camera yaw drives movement direction; pitch is clamped.
- Keep the interaction ray from the camera and reticle visible; grab/carry/drop/throw remains usable from the new camera position.
- Touch D-pad and action buttons remain visible. Right-side swipe controls camera look; left D-pad movement remains independent.

## Reuse-first research and dependencies
- No external asset or plugin is needed for this prototype. Use built-in Godot 4.8 nodes and primitives: CharacterBody3D, Camera3D, SpringArm3D, Skeleton3D, Skin, AnimationPlayer, MeshInstance3D, SurfaceTool and built-in collision shapes.
- Godot 4.8 Skeleton3D is the native bone-hierarchy system intended for skeletal animation; use the engine's own skin/rest-transform facilities rather than importing a third-party rig.
- Keep the prototype dependency-free. Do not add a model, texture, shader pack, native extension or asset-store dependency in this time-boxed sprint.
- Compatibility renderer remains mandatory for the older Android target; use only simple materials and lightweight geometry. No water shader, volumetrics or heavy real-time lighting.
- Sources checked:
  - Godot 4.8 Skeleton3D reference: https://docs.godotengine.org/en/4.8/classes/class_skeleton3d.html
  - Godot 4.8 renderer comparison: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
  - Godot 4.8 CharacterBody3D/player movement references: https://docs.godotengine.org/en/4.8/classes/class_characterbody3d.html and https://docs.godotengine.org/en/4.8/getting_started/first_3d_game/02.player_input.html
  - Godot 4.8 3D performance guidance: https://docs.godotengine.org/en/4.8/tutorials/performance/optimizing_3d_performance.html
- No third-party licence obligations are introduced.

## Expected implementation boundaries
- `scripts/main.gd`: deterministic island/ocean generation, world-up placement, environment, vegetation/props, spawn and adapted diagnostics.
- `scenes/main.tscn`: main world bootstrap remains small.
- `scenes/player.tscn` and `scripts/player.gd`: third-person controller, follow camera, grounded movement, camera-relative movement, interaction ray and retained physics interactions.
- Add a dedicated character visual/rig scene and script (for example `scenes/character_visual.tscn` and `scripts/character_visual.gd`) so skin/rig can be reused independently from the player controller.
- `scripts/touch_hud.gd`: preserve D-pad/action/settings UI; retarget camera look handling as needed without breaking independent touch IDs.
- `tests/smoke_test.gd`: replace the empty stub with real SceneTree assertions and a deterministic PASS marker.
- `.github/workflows/godot-validation.yml`: check main scene, no runtime script errors, island collision/grounding, skeleton structure, third-person camera, movement/touch/settings and physical interactions. Rename stale Gen 5 log markers to Gen 6.
- `.github/workflows/android-apk.yml` and export path: change all downloadable artifact names and copied APK filenames to start with `Gen6-`, e.g. `Gen6-Godot-Frankenstein-Engine.apk` and `Gen6-Godot-Frankenstein-Engine-Android`. Keep export, verification and upload paths consistent. Preserve PR/manual-only triggers and archive verification.
- Update architecture and sprint status documentation with actual outcomes and limitations.

## 30-minute dependency-ordered workload
1. **00:00–04:00 — Repair baseline tests and establish world-up controller assumptions.**
   - Implement a real SceneTree test harness; remove the empty test stub and stale Gen 5 success marker.
   - Record/assert the existing player/props/control/interaction contracts that must survive.
   - Confirm world-up physics and controller/camera separation design before replacing radial gravity.
   - If a test harness setup issue blocks, write the smallest reliable import + main-scene + structural assertions first and keep the full regression checks queued.

2. **04:00–10:00 — Replace spherical world with island and ocean.**
   - Build deterministic radial island terrain in XZ with centre plateau/hills, sloping coast/beach and sea-level transition.
   - Derive collision from the exact generated terrain faces.
   - Add a lightweight ocean plane, sky/haze and sun; retain perspective lens and debug output with island-specific measurements.
   - Reposition vegetation and props on sampled terrain.
   - Validate spawn raycast/ground point and no floating island geometry.
   - Fallback: lower mesh resolution and use a static ocean material; do not revert to a sphere.

3. **10:00–17:00 — Add visible character and skin-ready humanoid rig.**
   - Keep CharacterBody3D collision separate.
   - Add the stick-man visual and named Skeleton3D bone hierarchy/rest transforms.
   - Establish a Skin-compatible binding path and keep the visual replaceable.
   - Add minimal idle/walk/jump pose feedback if time permits.
   - Verify player feet align with terrain and the skeleton follows the controller.
   - Fallback: retain full visible stick-man and valid named skeleton/rest pose; defer animation polish, never omit the rig.

4. **17:00–22:00 — Third-person camera and movement integration.**
   - Add stable follow boom, collision handling and pitch clamp.
   - Adapt movement to camera-relative directions and conventional world-up gravity.
   - Keep jump, grounded acceleration/deceleration, air control and touch-look independent.
   - Re-aim interaction ray/reticle from third-person camera; preserve grab/carry/drop/throw.
   - Fallback: use a fixed, tested follow offset if SpringArm tuning consumes too much time; keep third-person view.

5. **22:00–26:00 — Restore and verify all retained Gen 5 gameplay.**
   - Ensure D-pad first-run default, swipe option, touch action buttons, settings persistence and focus-loss reset.
   - Check all six grabbable props, dynamic carry spring/damping, drop momentum, throw impulse and reticle feedback.
   - Confirm atmospheric depth, FOV/clipping and debug diagnostics are still present in island form.
   - Fallback: prioritize D-pad, camera-look, jump, grab/drop/throw; do not remove settings or the interaction system.

6. **26:00–30:00 — Regression, Android packaging and checkpoint.**
   - Run Godot 4.8 headless import, main-scene smoke, island/collision/grounding, rig/camera, touch/settings and interaction assertions.
   - Run Android debug export with ARMv7 + ARM64 and verify APK archive integrity.
   - Ensure every downloadable artifact starts with `Gen6-`.
   - Commit to the Gen 6 feature branch and open/update a draft PR against the Gen 5 branch only after validation evidence is available.
   - CI may complete after the 30-minute implementation window; report actual status and wait for completion evidence.

## Acceptance criteria
- A normal island sits on a world plane and is visibly surrounded by ocean; no spherical planet or floating island remains in the playable scene.
- Player is visible in third person as a stick-man, can move/jump on island terrain, and feet remain grounded without unintended floating/flying.
- Character has a named humanoid Skeleton3D with rest transforms and a skin-ready structure independent of the movement controller.
- Camera follows behind the player, stays stable and collision-aware, and movement is camera-relative.
- Gen 5 perspective, lens/clipping, lightweight haze, diagnostics and visual scale principles are retained/adapted.
- D-pad default, swipe option, touch camera look, action buttons, settings persistence and focus-loss reset work.
- Six grabbable props and dynamic carry/drop/throw plus reticle feedback remain functional.
- Godot 4.8 import/runtime/regression tests pass.
- Android debug APK exports for ARMv7 and ARM64, archive verifies, and artifact filename begins `Gen6-`.
- Physical Xperia L3 / Android 8.1 acceptance remains unverified until owner installation/testing.

## Fallbacks and hard exclusions
- If procedural terrain complexity threatens delivery, reduce rings/segments and keep mesh/collision generated from the same data.
- If ocean effects threaten Compatibility performance, use a simple opaque blue plane.
- If animation polish threatens the playable slice, ship the stick-man plus valid skin-ready skeleton/rest pose and defer richer animation.
- If camera boom collision causes instability, use a conservative fixed follow offset while retaining third-person perspective.
- If the complete regression suite fails, fix the failing contract before claiming success; do not hide or skip assertions.
- No imported asset packs, native extensions, large textures, volumetric effects, expensive water, ragdoll, LOD rewrite, multiplayer, new AI, or unrelated UI redesign.
- No merge, production signing, release, publication, deployment or installation.

## Start gate
This is a preparation checkpoint only. Wait for the owner to separately say **Start** or **Go** before implementing Gen 6.
