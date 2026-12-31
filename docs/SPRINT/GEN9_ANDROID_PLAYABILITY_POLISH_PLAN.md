# Gen 9 — Android Playability & World Polish (20-minute sprint)

## Status
Implementation and CI delivery completed on 2026-12-31. Work remains isolated on the Gen 9 branch and draft PR #10. Godot 4.8 validation and Android debug export, APK archive verification and artifact upload all passed. Physical-device acceptance remains outstanding.

## Goal
Make the largest safe, immediately noticeable improvement to the Gen 8 playable island on Android, directly addressing the owner's latest test feedback:
- install and in-game loading feel too slow;
- the stick-person character is malformed;
- there is no proper on-screen joystick movement;
- the world still feels too simple.

This is a focused polish/refinement generation, not a new gameplay-system generation.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`
- Baseline branch: `feature/gen8-world-scale-island-reconstruction`
- Baseline commit: `4493a6931e127c02b6ded64955ff0f7fb52aae53`
- New isolated branch: `feature/gen9-android-playability-polish`
- Preserve Gen 7 and Gen 8 branches and their playable behaviour. No destructive history changes.
- Gen 8 owner feedback: APK installed successfully on retry; installation/loading are slow; character malformed; joystick missing; world too simple.
- Target: Godot 4.8 Compatibility renderer; Android-first; Xperia L3 / Android 8.1 API 27; landscape; both ARM ABIs.
- Existing Gen 8 code currently has a visible D-pad and swipe mode, but no virtual joystick. The touch HUD defaults to D-pad. The player controller already has separate movement/look touch tracking.
- Character visual is built procedurally with Skeleton3D and BoneAttachment3D. The limb meshes are capsules whose default long axis is vertical even where arm bones extend sideways; inspect and correct segment alignment/attachment transforms rather than blindly replacing the rig.
- World startup synchronously builds terrain, 82 decorative placements (with repeated separate mesh instances), props and campsite. Profile the actual cost; do not claim improvement without evidence.
- Existing Android workflow exports a generation-named APK, but its current workflow only verifies ZIP integrity. Keep Android packaging checks honest and do not expand scope into unrelated signing/release work.

## Sprint workload — 20 minutes total

### 0:00–1:00 — Confirm integration points
- Recheck player movement input, touch HUD, character rig and Android export preset on the new branch.
- Keep the existing D-pad and swipe modes available as fallbacks.
- Add/extend automated tests before changing behaviour where practical.

### 1:00–7:00 — Real virtual joystick (critical path)
- Add a visible, touch-sized floating/anchored virtual joystick on the lower-left.
- Support centre dead-zone, clamped radial travel, normalized 8-direction input, touch-ID ownership, release-to-zero and focus-loss reset.
- Make joystick the default Android movement mode; retain D-pad and swipe as selectable alternatives.
- Preserve right-side independent camera-look touch and the existing jump/grab/throw/context actions.
- Feed the joystick vector into the existing camera/player-relative movement path; do not create a second movement implementation.
- Acceptance: automated test proves joystick input changes player horizontal velocity/position in at least forward and lateral directions; release returns input to zero; camera look and action controls remain usable.

### 7:00–11:00 — Repair malformed character proportions
- Correct the capsule/segment orientation so each limb mesh follows its actual bone-to-bone direction.
- Check left/right symmetry, shoulder/hip attachment, head/torso placement, joint continuity and 1.8 m overall scale.
- Preserve the existing procedural animation states (idle, walk/run, jump/fall, landing and carrying).
- Prefer a small geometry/transform correction over a wholesale rig rewrite.
- Acceptance: structural/runtime checks confirm all expected limb attachments exist, are correctly aligned, and animation updates without script errors. Visual confirmation remains owner testing.

### 11:00–14:00 — Loading and install-size pass
- Measure or instrument startup stages (terrain, surface life, props, survival camp, HUD) and record timings.
- Apply the safest high-value change supported by evidence: e.g. consolidate repeated decorative meshes with MultiMesh, reduce redundant nodes/material instances, or defer nonessential decoration until after the playable world appears.
- Do not reduce gameplay-critical terrain/collision, remove survival interactions, or trade away Android compatibility.
- Compare APK size and startup timing against the Gen 8 baseline where CI evidence permits. Do not promise a faster installation unless package-size evidence supports it.

### 14:00–16:00 — Small, visible world richness pass
- Add a restrained set of coherent environmental details using built-in meshes/materials: e.g. varied shoreline rocks/grass clusters, a clearer path/landmark treatment, and a more legible camp focal point.
- Keep additions deterministic, low-poly, low-material-count and proportionate to the 1.8 m actor.
- Avoid unverified external assets, expensive shaders, high-resolution textures or large new systems.
- Preserve island silhouette, terrain collision, base camp, fishing, harvesting and cooking.

### 16:00–20:00 — Regression, export and delivery
- Run Godot 4.8 import/headless startup and targeted Gen 9 checks.
- Re-run Gen 8 regression checks: island/coast collision and recovery, camera/raycast, props, fishing, harvesting, cooking, resources, camp collision, touch-look, jump, D-pad/swipe fallbacks.
- Validate Android preset: API 27 minimum, ARMv7 + ARM64, package ID and generation-first APK filename.
- Start the Android debug APK workflow and verify the uploaded artifact. CI may finish after the 20-minute implementation window; report its actual state.
- Physical Xperia L3 installation, launch, joystick feel, visuals, load times and thermal/performance acceptance remain owner testing.

## Prioritisation and fallback
1. Working virtual joystick integrated with existing movement is mandatory.
2. Character geometry correction is next.
3. Loading optimisation only where a measured, low-risk change fits.
4. World detail is a small bonus after the playable controls/character work.
5. If blocked or time runs short, drop world decoration first, then optional loading refactors; never drop regression checks or break the prior playable baseline.
6. If the full rig cannot be safely corrected in time, fix the most visible alignment defects and document remaining issues rather than replacing the character system wholesale.

## Delivery and acceptance
- Expected deliverables: Gen 9 source branch, automated test evidence, and target artifact named `Gen9-Godot-Frankenstein-Engine.apk` (plus any source ZIP also prefixed `Gen9-`).
- Report actual weighted completion, commits, test/workflow evidence, artifact link and remaining owner tests.
- A successful CI build is not physical-device acceptance.
- Draft PR only. No merge, production signing, release, publication, deployment or installation without explicit owner approval.
- Gen 8 remains unaccepted until the owner accepts it; Gen 9 does not silently promote any baseline.
