# Gen 4 — Responsive Movement & Physical Interaction

Status: PREPARED — implementation has not started. Awaiting owner approval and a separate Start/Go instruction.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 3 PR #3 remains open, draft and unmerged: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/3
- Gen 3 branch: `feature/gen3-living-planet`.
- Exact starting commit: `dde1afe5067043dc2e91d2d9f45300172535ae4e`.
- Preparation branch: `feature/gen4-movement-interaction`, created from that exact Gen 3 head.
- This preparation commit contains planning only. No gameplay code, tests, workflows or project settings have been changed.
- Keep Gen 3 and Gen 2 branches/PRs unchanged. Do not merge, production-sign, release, publish, deploy or install.

## Recommended goal
Deliver a noticeable improvement to first-person movement and physical object interaction while retaining the Gen 3 Living Planet, planet-relative gravity, Android-first controls and all existing gameplay.

## Repository findings
- `scripts/player.gd`: tangent movement currently sets full target speed immediately and applies linear deceleration only when input stops. Planet-relative up alignment and gravity are implemented in the controller.
- Touch input already tracks separate movement and look touch IDs; swipe movement is default. Preserve the split-touch model and test simultaneous movement/look.
- `scripts/player.gd` currently freezes grabbed RigidBody3D objects, zeros their velocity and teleports them to a fixed camera-relative point every physics frame. Drop simply unfreezes; throw applies a camera-forward impulse.
- `scripts/main.gd` creates six grabbable rigid bodies and a static reticle label. The reticle is not currently driven by interaction-ray state.
- `scripts/touch_hud.gd` creates always-visible D-pad, JUMP/GRAB/THROW and SETTINGS controls; movement mode preference is saved in `user://settings.cfg`.
- Existing smoke tests cover planet/collision, radial alignment, control mode, visible controls and grab/drop/throw basics.
- Godot 4.8 and Android workflows both passed on current Gen 3 head `dde1afe5067043dc2e91d2d9f45300172535ae4e`: validation run `52894927950`; Android APK run `52894927932`.
- Latest Gen 3 APK artifact: `Godot-Frankenstein-Engine-Gen3-Android-debug`, artifact ID `18300234063`, 55,072,502 bytes, SHA-256 `19049ca96b55846a90f91b52ab64ebe59a360af84e4d53a247aca9d55cf39308`, expires 2027-01-07. Download page: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52894927932
- Physical Xperia L3 / Android 8.1 acceptance remains outstanding.

## Reuse and technical research
- KarolBautrel's `godot-classic-fpp-controller` is a dependency-free Godot 4 controller under MIT. Its README documents configurable acceleration/deceleration, gravity, floor snap, slope handling and camera limits. It is a useful reference for movement tuning, but not a drop-in replacement: this project needs radial gravity, surface-relative orientation and mobile touch input. Source: https://github.com/KarolBautrel/godot-classic-fpp-controller
- FreeFlyFall's `RigidBodyController` is MIT-licensed and demonstrates acceleration/inertia and physics-driven movement. Its full rigid-body player architecture is too invasive for this 30-minute sprint; use concepts only, not the controller or its dependencies. Source: https://github.com/FreeFlyFall/RigidBodyController
- Godot Recipes documents pushing rigid bodies from CharacterBody movement with mass-aware impulses and warns that overly strong impulses can cause clipping. This informs a small, bounded object-push enhancement only if core work is complete. Source: https://kamera25.github.io/godot_recipes/4.x/physics/character_vs_rigid/
- No third-party code, assets, plugins, native extensions or dependencies are planned for import. Reuse is limited to techniques; implement directly in existing GDScript to avoid dependency, licensing and Android ABI risk.

## Implementation scope and order (30-minute coding window)
1. **0–7 min — responsive movement:** add separate acceleration/deceleration tuning for grounded and airborne tangent movement; preserve radial gravity, surface alignment, jump speed and existing movement speed as the baseline. Ensure direction reversals remain responsive and input remains frame-rate independent.
2. **7–11 min — touch/look polish:** retain independent movement/look touch tracking; make touch release, interrupted gestures and control-mode switching reset state safely; add a configurable look sensitivity setting only if it fits without UI regression.
3. **11–19 min — natural object carrying:** replace hard freeze/teleport with a bounded spring/velocity-follow approach for the held RigidBody3D, keeping it dynamic and respecting collision as far as practical. Preserve its motion on release; apply a predictable throw impulse. If stable collision-aware carry cannot be completed quickly, use a damped target-follow fallback and retain a safe drop path.
4. **19–22 min — interaction feedback:** make the reticle reflect valid grabbable targets and held-object state. Avoid expensive outlines, shaders or extra physics queries.
5. **22–26 min — regression tests:** expand headless tests for acceleration/deceleration bounds, radial movement alignment, simultaneous touch ownership/reset, target detection, carry/drop/throw and all existing Gen 3 scene/control checks.
6. **26–30 min — integration and delivery:** run Godot 4.8 import, scene and smoke tests; update APK artifact names to Gen4; create/update a draft PR from the Gen4 branch against Gen3; let PR-only workflows run once per commit and verify the artifact. CI may finish after the 30-minute coding window.

## Optional additions (only after minimum playable result)
- Subtle camera bob or landing feedback, with low amplitude and no nausea-inducing motion.
- Persist look sensitivity in settings.
- A small bounded push impulse when the player physically collides with grabbable props.
- Minor HUD/reticle polish.

Do not add sprinting, crouching, complex animation, a full state machine, new physics plugins, inventory, audio systems or a wholesale player rewrite in this sprint.

## Performance and safety budgets
- No new runtime dependencies, native extensions, shaders or imported assets.
- Keep the current CharacterBody3D player and Compatibility renderer.
- Use existing six props for tests; do not add more physics bodies.
- Keep carry spring forces and throw/push impulses bounded and mass-aware.
- Avoid per-frame allocations and repeated expensive physics queries.
- Keep the 60 FPS cap, ARMv7 + ARM64 export and Android 8.1 target.
- These are design constraints, not measured performance claims.

## Acceptance criteria
- Existing planet-relative orientation, gravity and ground contact remain intact.
- Ground movement visibly accelerates and decelerates smoothly; airborne movement remains controllable.
- Swipe remains the default; simultaneous left-side movement and right-side camera look work; D-pad remains available and visible.
- Touch interruption/release and switching control modes cannot leave movement stuck.
- Grabbing does not immediately freeze and teleport the object; carrying is smoother and collision-aware to the extent verified.
- Dropping releases the object safely; throwing produces a consistent impulse; no held-body reference errors.
- Reticle feedback matches whether a grabbable object is targeted or held.
- Existing jump, six props, Living Planet terrain, collision, pond, settings and action buttons remain functional.
- Godot 4.8 validation succeeds and a Gen4 Android debug APK archive is verified.
- Physical Xperia L3 / Android 8.1 testing remains owner acceptance and is not inferred from CI.

## Fallbacks
- If spring carrying destabilises props: use damped velocity-follow with conservative speed limits; if still unsafe, preserve the old freeze/carry behaviour but improve release momentum and reticle feedback.
- If touch-look changes regress gestures: retain existing touch-ID routing and only add reset/edge-case handling.
- If camera bob causes visual discomfort or consumes time: omit it.
- If a new setting risks HUD layout: keep sensitivity as an exported constant for this generation.
- If push impulses cause clipping or instability: omit pushing.
- If full acceptance testing cannot fit: prioritise movement, stable carry/drop/throw, existing controls, smoke tests and APK; report optional items as deferred.
- If CI is still running at minute 30: leave it running and report actual pending status. Do not claim an APK is ready until the artifact is verified.

## Workflow and delivery
- Preserve PR/manual-only workflow triggers; do not add a push trigger alongside pull_request.
- Run the Godot validation and Android APK workflows from one draft PR update, avoiding duplicate manual dispatches.
- Update artifact name and APK filename to Gen4.
- Build a debug APK only. No production signing, release, publication, deployment, merge or installation.
- The owner installs and tests the APK on the Xperia L3; report that separately from CI.

## Approval checkpoint
The expanded recommendation is prepared. This branch currently contains only this plan. Wait for the owner to accept the Gen4 scope and then issue a separate Start/Go instruction before implementation.
