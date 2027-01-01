# Gen 24 — Mobile Performance, Natural World Quality & Engine Hardening

**Branch:** `feature/gen24-mobile-world-quality`  
**Parent:** Gen23 head `d0aa55aa90dbc6af31fee765aecf27a73c382b36`  
**Accepted baseline:** Gen16 (unchanged)  
**Sprint budget:** 30 minutes / 50 weighted evidence points  
**Status:** In progress

## Mission

Improve the Gen23 natural-world presentation foundation while reducing avoidable mobile rendering work, protecting simulation correctness and preparing a fresh Android build. Prefer verified defects and measurable optimisations over adding new gameplay systems.

## Work completed so far

- Created an isolated Gen24 branch from the latest Gen23 PR head; Gen23 remains draft and unmerged.
- Confirmed the latest Gen23 Godot validation run passed (PR run 53207211508). An earlier run failed on an obsolete Gen22 package-metadata assertion; the later Gen23 revision already updates that assertion and passes.
- Added a mobile decorative-geometry policy: non-interactive tree trunks, bushes, rocks and ground plants do not cast individual real-time shadows and are tagged `gen24_mobile_decorations` for diagnostics and testing.
- Extended the inherited world smoke test to require the decoration policy and verify the new package metadata.
- Advanced Android package metadata to version `0.24.0`, version code `25`, preserving both ARM ABIs and the existing package identity.
- Added a Gen24-specific Android APK workflow and enabled Godot regression validation on the Gen24 branch.

## Technical rationale

The current world contains many small decorative meshes. Individual shadow casting adds shadow-map work without being essential to those non-interactive details. Gen24 disables their individual shadows while preserving the terrain, interactive resource geometry, gameplay collision, tree population and batched canopy/ground-cover systems. This is a targeted mobile rendering-cost reduction; actual FPS and thermal improvement still require owner-device measurement.

## Invariants

- Preserve Frank's cognition, survival, memory, learning, communication, autonomy and persistence.
- Preserve the natural-resource-only starting world.
- Do not convert interactive resources into presentation-only batches.
- Keep Godot 4.8 and GL Compatibility unless evidence justifies a change.
- Gen16 remains the accepted baseline.
- No merge, production signing, release, publication, deployment or owner-device installation without explicit approval.

## Verification and delivery

- Run the complete inherited Godot 4.8 regression workflow and Gen23 graphics tests.
- Build a fresh Gen24 Android APK (version code 25 / version 0.24.0) with signature, package, ABI and embedded-model integrity checks.
- Record artifact ID, APK size and SHA-256 only after the workflow succeeds.
- CI cannot establish owner-device FPS, thermal behaviour or visual acceptance.

## Remaining sprint priorities

1. Validate the mobile decoration policy and all inherited gameplay/simulation tests.
2. Review memory, scene-node and startup diagnostics; make only low-risk, evidence-backed improvements.
3. Verify deterministic resource/world behaviour and persistence regressions.
4. Complete the fresh Android APK build and closeout with honest remaining limitations.
