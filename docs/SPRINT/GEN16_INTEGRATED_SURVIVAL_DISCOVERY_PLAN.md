# Gen 16 — Integrated Survival & Natural Discovery

## Sprint
- Planned duration: 70 minutes.
- Status: Sprint implementation, automated validation and signed debug APK export complete.
- Branch: `feature/gen16-integrated-survival-discovery`.
- Base: Gen 15 autonomous-world-foundations.
- Base commit: `cfc698121d89454e9b8051ab3cb31ff769415761`.

## Objective
Make Frank's hunger, hydration, stamina and health respond to his actual physical activity and capabilities; add inspectable natural materials and a first material-transformation experiment; preserve earlier-generation behaviour and Android compatibility.

## Sprint work packages
1. Survival architecture assessment and redesign — 12 min.
2. Integrated hunger, hydration and stamina — 16 min.
3. Autonomous survival intelligence and condition awareness — 11 min.
4. Natural resources and material properties — 13 min.
5. Material experimentation and first tool discovery — 11 min.
6. Regression, documentation and Android APK export — 7 min plus build/CI execution time.

## Implementation recorded so far

### Integrated survival
- Added `scripts/survival_capability_model.gd`.
- Hunger and hydration drain faster during movement and carrying than when idle.
- Stamina is now tied to physical movement and carrying; resting restores stamina.
- Existing discrete sleep recovery remains intact.
- Added a health value and persisted health/model state in Frank's memory schema v4.
- Kept death as a separate policy decision; the model can be extended later for temporary immortality without disabling need simulation.
- Frank can answer questions such as “How do you feel?” using his actual hunger, hydration and stamina state.
- Updated autonomous need urgency calculations to reflect the new rates.

### Natural resources and experimentation
- Added `scripts/natural_resource.gd` and `scripts/natural_resource_field.gd`.
- The world now creates a small, low-cost patch of physical wood sticks and stones near camp.
- Resources expose stable IDs, material type, mass, hardness and durability, and join the existing manipulation/discovery groups.
- Added `scripts/material_experiment_system.gd` for range-checked stone-on-wood sharpening.
- Added sharpened stick as a tool item in actor inventory.
- Frank periodically checks whether suitable materials are within reach, attempts the experiment, records the discovery and saves his memory.
- Food, water and natural-material searches now require Frank to have observed the resource; this removes global hidden-resource knowledge from these survival choices.
- World-state persistence now includes material transformation metadata as well as position and rotation.

### Tests and delivery
- Added `tests/gen16_survival_test.gd` for capability-driven need rates, condition awareness, health persistence and stone/wood tool transformation.
- Extended `.github/workflows/godot-validation.yml` to run the Gen 16 test and include the Gen 16 branch.
- Updated Android export preset to version code 16 / version name 0.16.0, preserving ARMv7 and ARM64.
- Added `.github/workflows/gen16-android-apk.yml` to create a temporary debug-signed installable APK and upload it as a workflow artifact.

## Validation and completion gates
- [x] Godot 4.8 import/resource validation passes.
- [x] Main scene starts without script/runtime errors.
- [x] Full existing smoke/regression suite passes.
- [x] Gen 16 survival/material experiment test passes.
- [x] Android debug APK export succeeds.
- [x] APK signature verification succeeds.
- [x] APK artifact and SHA-256 are available.
- [ ] Final sprint report records tested behaviour and known limitations.

## Boundaries
- No merge, production signing, release, publication, deployment or installation.
- Android artifact is a debug-signed test APK, not a production release.
- No owner-device acceptance is claimed until the user installs and tests it on the Xperia L3.
- Preserve Gen 15 branch and PR #17.
- Do not implement the future temporary-immortality mode in Gen 16; only keep the survival/death architecture separable.

## Known limitations to review
- Material transformation currently provides a first explicit sharpening outcome; it is not yet a generalized physics-based crafting solver.
- Natural resource population is intentionally small and primitive.
- Frank's material experiment currently requires both materials to be within interaction range at the same time.
- Health is a foundation; the existing fatal hunger/hydration policy remains in place.

## Final build evidence
- Godot validation workflow: run `53001458736` — passed.
- Pull request validation: run `53001467098` — passed.
- Android APK workflow: run `53001458854` — passed, including APK signature verification.
- Artifact: `Gen16-Godot-Frankenstein-Engine-Android` (artifact ID `18343184864`).
- APK: `Gen16-Godot-Frankenstein-Engine.apk`, version `0.16.0`, version code `16`.
- APK SHA-256: `52015b755198e663c32815a4fa153501b875118a7089990162ae231bb598e8a5`.
- The APK is debug-signed for testing; it is not a production-signed release.
