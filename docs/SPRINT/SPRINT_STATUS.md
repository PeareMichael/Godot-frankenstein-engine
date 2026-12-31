# First Playable Sprint Status

## Scope
Android-first Godot 4.8 3D prototype using the Compatibility renderer. Minimum device target is Sony Xperia L3 / Android 8.1 (API 27). Desktop gameplay is not an acceptance requirement.

## Evidence-weighted sprint completion
**90 / 100 acceptance points (90%).** This measures the completed prototype implementation and automated evidence, not a device-tested APK.

| Area | Points |
|---|---:|
| Core scene, player and physics interaction | 35 / 35 |
| Automated Godot and Android configuration checks | 30 / 30 |
| Touchscreen controls and mobile defaults | 15 / 15 |
| Development standard, build and milestone documentation | 10 / 10 |
| Debug APK exported and inspected | 0 / 5 |
| Xperia L3 installation and physical acceptance | 0 / 5 |
| **Total** | **90 / 100** |

## Implemented
- [x] Project and main scene bootstrap.
- [x] Runtime-generated floor, lighting and eight physics props.
- [x] First-person movement and jump logic.
- [x] Grab, carry, drop and throw physics interaction.
- [x] Touchscreen D-pad, touch-look, jump, grab and throw controls.
- [x] Centre reticle.
- [x] Reuse-first development standard and progressive Milestone 1 plan.
- [x] Upstream candidate register and Android adoption gates.
- [x] GitHub Actions Godot 4.8 import, launch and structural test workflow.
- [x] Tracked Android debug export preset for the API 27 Xperia L3 target with armeabi-v7a and arm64-v8a; uses Godot's default minimum SDK.
- [x] Explicit landscape orientation and 60 FPS cap for the mobile prototype.
- [x] GitHub Actions Android debug-APK export workflow and seven-day build artifact upload configured (first run pending).

## Automated verification
- [x] Godot 4.8 project import passed in GitHub Actions.
- [x] Headless main-scene launch passed in GitHub Actions.
- [x] Structural test passed for one player, camera, interaction ray, eight props and seven touch controls.
- [x] Interaction test passed for raycast grab, carry freeze, drop, re-grab and throw impulse.
- [x] CI validated Android export preset, package ID, default minimum SDK, both ARM ABIs, ETC2/ASTC import, Compatibility renderer, landscape orientation and 60 FPS cap (workflow run `52885894297`, successful).

## Android acceptance still outstanding
- [ ] Configure Godot 4.8 Android export templates and Android SDK/JDK on an export machine.
- [ ] Produce and inspect the debug APK.
- [ ] Install and manually test on Xperia L3 / Android 8.1.
- [ ] Verify touch layout, interaction feel, startup stability, memory use, frame pacing and thermal behaviour on device.

## Not included in this first playable slice
No AI agent, navigation graph, terrain generator, survival/needs, inventory/crafting, building or weather system has been integrated. Candidate research is recorded separately; no third-party source has been copied into the project.

## Approval boundary
Work remains on `feature/first-playable-prototype` and draft PR #1. No merge, production signing, release, publication, deployment or device installation has occurred.
