# Gen 7 — Living Character & Responsive Animation (60-Minute Sprint)

Status: PREPARED — implementation has not started. Owner must separately say **Start** or **Go**.

## Agreed recommended goal
Turn Gen 6's visible third-person stick-man and reusable 18-bone Skeleton3D into a responsive, animated character. Deliver a playable Android debug increment with clear idle, walking, running, jumping/falling, landing and object-carrying pose feedback, smooth facing/turning and animation transitions. Keep the rig and animation layer independent from CharacterBody3D movement and collision so a future skinned character can replace the stick-man without rewriting gameplay.

This is the strongest 60-minute improvement because Gen 6 already established the visible character, third-person island, skin-ready skeleton, movement, camera, touch controls and physics interactions; animation adds an immediate visible improvement while extending the existing architecture rather than introducing a new risky subsystem.

## Repository and baseline
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 6 source branch: `feature/gen6-third-person-island`.
- Gen 6 source head: `4d869da2cd3902a898934e80f5f0883969662073`.
- Gen 6 draft PR #6 remains open, draft and unmerged; preserve it unchanged.
- Gen 7 branch: `feature/gen7-living-character-animation`, created from the exact Gen 6 head above.
- Gen 7 draft PR target: `feature/gen6-third-person-island`; keep the Gen 6 ancestry intact and do not rewrite PR #6.
- Gen 6 validation: Godot 4.8 validation run 52902017169 — SUCCESS; Android debug APK run 52902017232 — SUCCESS.
- Gen 6 artifact: `Gen6-Godot-Frankenstein-Engine-Android`, artifact ID 18303028714, 55,077,728 bytes, SHA-256 digest `be040ad81f2c5e03ad0e9d7c3dfb9339172e6b44554384a103741af4e6e9251d`.
- Gen 6 CI success does not establish physical Xperia L3 / Android 8.1 acceptance; that remains owner testing.
- No merge, production signing, release, publication, deployment or installation.

## Preserve from Gen 6
- Normal low-poly island on a flat world plane with surrounding ocean, deterministic terrain and matching visual/collision geometry.
- World-up CharacterBody3D movement, grounded contact, jump, camera-relative movement and third-person SpringArm follow camera.
- Visible stick-man and named 18-bone humanoid Skeleton3D/rest hierarchy; preserve skin-ready separation between visual and controller.
- Gen 6 camera perspective/FOV/clipping, light haze and opt-in diagnostics.
- D-pad first-run default, optional swipe movement, independent camera-look touch, visible action buttons, settings persistence and focus-loss reset.
- Six grabbable physics props, dynamic carry, drop/throw and interaction reticle.
- Godot 4.8, Compatibility renderer, landscape Android, 60 FPS target, ARMv7 + ARM64 and Android 8.1 minimum.
- PR/manual-only CI trigger policy, archive verification and generation-first artifact naming.
- Existing project identity/package ID and all existing controls/settings behaviour.

## Design and implementation
- Keep CharacterBody3D authoritative for movement, collision, jump and physics. Animation must observe movement state; it must never drive or overwrite the physics controller.
- Keep character visual/rig/animation in a reusable child scene or script with a narrow interface receiving movement velocity, grounded/falling state, jump/landing events and carry state.
- Prefer Godot 4.8 built-in AnimationPlayer/AnimationLibrary and/or lightweight procedural Skeleton3D bone posing. No external animation packs, imported models, native extensions or new dependencies.
- Create distinct, readable states: idle (subtle breathing/weight shift), walk, faster movement/run, jump ascent, falling, landing recovery and carrying. If animation clips are procedural, keep them deterministic and bounded.
- Blend transitions smoothly; avoid snapping between poses. Character yaw should turn toward the actual travel direction with bounded smoothing, without fighting camera-relative movement.
- Make limb motion readable at the existing stick-man scale. Keep the rig's bone names, hierarchy, rest transforms and future Skin binding compatibility unchanged.
- Avoid per-frame allocations and expensive skeleton work. Use a small number of bones, simple curves and low-frequency secondary motion suitable for Xperia L3.
- Add a clear animation-state diagnostic in opt-in debug mode if useful, without adding always-on HUD clutter.
- No unrelated world expansion, inventory, combat, AI, multiplayer, ragdoll, new menus or art redesign.

## 60-minute dependency-ordered workload
1. **00:00–08:00 — Inspect and lock Gen 6 animation interfaces**
   - Inspect current player controller, character visual scene, skeleton bone names/rest transforms and smoke tests.
   - Confirm the exact runtime signals/data needed: planar speed, vertical velocity, grounded, jump/land transition and carrying.
   - Add a small adapter/interface between controller and visual animation layer; do not couple animation code to touch HUD or world generation.
   - Backup: if scene ownership differs from expected, adapt the existing visual scene in place without restructuring the world.

2. **08:00–20:00 — Implement core locomotion animation**
   - Add idle, walk and run poses/clips with clear arm/leg opposition and subtle torso/head movement.
   - Blend based on grounded planar speed; use thresholds/hysteresis to avoid state flicker.
   - Smooth character facing toward travel direction while preserving camera-relative movement.
   - Verify stationary idle and movement at multiple speeds.
   - Fallback: prioritize idle + walk + run with smooth transitions; omit decorative secondary motion.

3. **20:00–32:00 — Add airborne, landing and carrying feedback**
   - Add jump ascent and falling poses based on vertical velocity.
   - Detect landing transition and provide a short, bounded recovery pose without altering physics.
   - Add a carrying pose when a prop is held; retain interaction ray/reticle and all grab/drop/throw behaviour.
   - Verify animation state follows actual physics, not input intent alone.
   - Fallback: preserve jump/fall distinction and carry pose; use a simple landing transition if a full landing clip is too costly.

4. **32:00–40:00 — Refine transitions and character readability**
   - Tune blend timing, foot/hand ranges, facing smoothing and pose scale for the existing camera distance.
   - Check no bone flips, twisting, clipping through body parts or animation while idle.
   - Ensure reset/focus loss and control-mode changes cannot leave the character stuck in a stale pose.
   - Add optional debug state label/diagnostics only if it stays out of the normal HUD.
   - Backup: improve the three core locomotion poses and transitions rather than adding extra animation states.

5. **40:00–50:00 — Regression and Android performance checks**
   - Extend headless tests for rig hierarchy/rest pose preservation, idle/walk/run state selection, airborne/landing/carry states, transition bounds and controller/animation separation.
   - Re-run existing island, collision/grounding, third-person camera, touch/settings, jump and six-prop interaction regression checks.
   - Check animation does not modify CharacterBody3D transform/velocity/collision and does not introduce runtime script errors.
   - Keep skeleton work bounded and avoid unbounded per-frame allocations.
   - Backup: if animation assertions expose an integration issue, fix state interface and protect physics contracts before polishing.

6. **50:00–60:00 — Android APK, evidence and checkpoint**
   - Run Godot 4.8 import/main-scene smoke/regression workflow.
   - Run Android debug export for ARMv7 + ARM64 and verify APK archive integrity.
   - Ensure every downloadable generation artifact begins with `Gen7-`, including APK, source ZIP and Android artifact name (e.g. `Gen7-Godot-Frankenstein-Engine.apk`, `Gen7-Godot-Frankenstein-Engine-Source.zip`, `Gen7-Godot-Frankenstein-Engine-Android`).
   - Commit only to `feature/gen7-living-character-animation`; open/update a draft PR against Gen 6 after evidence is available.
   - CI may finish after the 60-minute implementation window; report actual state and wait for evidence before claiming the APK is ready.
   - If APK export is blocked, preserve a validated source checkpoint, diagnose the exact blocker and keep the previous Gen 6 artifact untouched.

## Acceptance criteria
- Gen 6 island, ocean, third-person camera and all playable movement remain intact.
- Character has readable idle, walk and run animation with smooth transitions and responsive facing.
- Jump ascent, falling and landing feedback follow actual physics state.
- Carrying a prop changes the character pose while grab/drop/throw remain functional.
- Animation remains separate from movement/collision and does not change physics outcomes.
- Existing 18-bone humanoid skeleton hierarchy, names, rest transforms and Skin-ready structure are preserved.
- Godot 4.8 import, runtime smoke and new/old regression assertions pass.
- Android debug APK exports for ARMv7 + ARM64, archive verifies and artifact filename starts with `Gen7-`.
- Physical Xperia L3 / Android 8.1 compatibility remains unverified until owner installs and tests the APK.

## Fallbacks and hard exclusions
- If full procedural animation is too complex, implement a small deterministic state-driven pose set using built-in nodes/scripts; do not import assets.
- If the animation state machine is unstable, ship idle/walk/run plus safe jump/fall and defer secondary polish.
- If facing smoothing interferes with movement, retain stable camera-relative movement and use a simpler visual-only yaw interpolation.
- If performance is a concern, reduce bone updates/secondary motion and preserve the existing low-cost renderer and geometry.
- Do not replace the skeleton, controller, camera, touch UI, world, project identity or package ID.
- No new third-party dependencies, imported model/animation packs, native extensions, ragdoll, combat, AI, multiplayer, inventory or unrelated redesign.
- No merge, production signing, release, publication, deployment or installation.

## Start gate
This is a preparation checkpoint only. Wait for the owner to separately say **Start** or **Go** before implementing Gen 7.
