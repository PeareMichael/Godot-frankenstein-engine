# 30-Minute First Playable Sprint

## Goal
Create the smallest genuinely playable Godot 4.8 Android prototype, using the Compatibility renderer and no external asset dependencies. Minimum device target: Sony Xperia L3 / Android 8.1 (API 27).

## Delivered foundation
- Godot project configuration and main scene.
- Procedurally generated lit test area and eight physics props.
- First-person movement and jump logic.
- Android touchscreen D-pad, touch-look, jump, grab and throw actions.
- Physics-object grab, carry, drop and throw.
- Modular player scene/script so movement and interaction can be replaced independently.
- Landscape orientation and 60 FPS cap.
- Android debug export preset for the Xperia L3 / API 27 target with 32-bit and 64-bit ARM ABIs, using Godot's default minimum SDK.
- GitHub Actions validation for project import, launch, Android preset, touch controls and physics interaction.

## Acceptance checks
1. Project imports in Godot 4.8 without missing resources.
2. Main scene runs and shows the test area.
3. Android export preset loads with stable package ID, API 27 minimum and ARM ABIs.
4. Touchscreen UI creates four movement controls and three action buttons.
5. Touch D-pad actions press and release correctly.
6. Grab/carry/drop/throw physics interaction passes automated behaviour tests.
7. Compatibility renderer, landscape orientation and 60 FPS cap remain selected.
8. Debug APK exports, installs and completes the touch interaction loop on Xperia L3 / Android 8.1.

## Validation status
Godot 4.8 project import, headless scene launch and automated structural/interaction tests have passed in GitHub Actions on the earlier prototype. The Android export preset and mobile configuration are now covered by the updated CI smoke test; its latest run is pending. APK export and physical Xperia L3 validation remain outstanding.

## Boundaries
This is a first prototype, not a completed engine. Reusable integrations for AI/autonomy, navigation, world generation, survival, resources/crafting, weather and broader simulation systems are later layers. Reuse established upstream systems after licence and compatibility checks. Desktop gameplay is not an acceptance gate. Do not merge, production-sign, release, publish, deploy or install without explicit owner approval.
