# 30-Minute First Playable Sprint

## Goal
Create the smallest genuinely playable Godot 4.8 3D prototype in this empty repository, using a lightweight renderer and no external asset dependencies. Keep the architecture compatible with the project's Xperia L3 / Android 8.1 target.

## Delivered foundation
- Godot project configuration and main scene.
- Procedurally generated lit test area and eight physics props.
- First-person controller with mouse look, WASD movement and jump.
- Touchscreen directional controls, touch-look, jump, grab and throw actions.
- Physics-object grab, carry, drop and throw.
- Modular player scene/script so movement and interaction can be replaced independently.
- GitHub Actions validation and structural smoke test.

## Acceptance checks
1. Project imports in Godot 4.8 without missing resources.
2. Main scene runs and shows the test area.
3. Desktop player can move, look and jump.
4. Touchscreen UI is created on devices reporting touchscreen availability.
5. E / GRAB grabs and drops an object; Q / THROW throws it.
6. Project remains free of imported third-party assets and heavy rendering dependencies.
7. Compatibility renderer remains selected for low-resource/mobile compatibility.

## Validation status
Godot 4.8 import, main-scene launch, and structural smoke tests pass in GitHub Actions. Manual interaction testing and Xperia L3 / Android 8.1 device validation remain outstanding.

## Boundaries
This is a prototype, not a completed engine. Reusable integrations for AI/autonomy, navigation, world generation, survival, resources/crafting, weather and broader simulation systems are later layers. Reuse established upstream systems after licence and compatibility checks. Do not merge, sign, release, publish, deploy or install without explicit owner approval.
