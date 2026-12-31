# First Playable Sprint Status

## Scope
A small Godot 4.8 3D prototype, using the Compatibility renderer, with a replaceable first-person controller and physics interaction. The design target is Xperia L3 / Android 8.1, while keeping desktop controls available.

## Implemented
- [x] Project and main scene bootstrap.
- [x] Runtime-generated floor, lighting and eight physics props.
- [x] First-person movement, mouse look and jump.
- [x] Grab, carry, drop and throw.
- [x] Touchscreen D-pad, touch-look, jump, grab and throw controls.
- [x] Centre reticle.
- [x] Reuse-first development standard and Milestone 1 plan.
- [x] Upstream candidate register and Android adoption gates.
- [x] GitHub Actions import, launch and structural test workflow.

## Verification
- [x] Godot 4.8 project import passed in GitHub Actions.
- [x] Headless main-scene launch passed in GitHub Actions.
- [x] Structural test passed for one player, camera, interaction ray, eight props and seven touch controls.
- [x] Interaction test passed for raycast grab, frozen carry state, drop, re-grab and throw impulse.
- [x] Final CI run for the extended touch-input assertion passed.
- [ ] Manual desktop gameplay testing.
- [ ] Manual touchscreen testing.
- [ ] Physical Xperia L3 / Android 8.1 testing.
- [ ] Android APK export setup.

## Not included in this first playable slice
No AI agent, navigation graph, terrain generator, survival/needs, inventory/crafting, building or weather system has been integrated yet. Candidate research is recorded separately; no third-party source has been copied into the project.

## Approval boundary
The work is on feature/first-playable-prototype and draft PR #1. No merge, signing, release, publication, deployment or device installation has occurred.
