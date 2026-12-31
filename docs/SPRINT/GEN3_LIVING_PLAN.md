# Gen 3 — Living Planet: 30-minute sprint preparation

Status: IN PROGRESS — owner accepted the recommended goal and issued Start on 2026-12-31.
Prepared against Gen 2 head: `fa91e081ee9b087a334a3acc33012a6691346e30`.
Preparation branch: `feature/gen3-living-planet`, created from the exact Gen 2 head. No gameplay code or assets have been changed or imported.

## Repository and baseline inspection
- Gen 2 PR #2 is open, draft and unmerged. Base: `feature/first-playable-prototype`; head: `feature/gen2-small-planet`.
- Gen 2 currently has a spherical static body with a SphereMesh and matching SphereShape3D, radial gravity, planet-aligned player, swipe-first movement, always-visible D-pad and action buttons, settings, and grab/carry/drop/throw.
- Relevant files inspected: `scripts/main.gd`, `scripts/player.gd`, `scripts/touch_hud.gd`, `tests/smoke_test.gd`, `project.godot`, `docs/MILESTONE_2.md`, `.github/workflows/android-apk.yml`, and `docs/UPSTREAM_CANDIDATES.md`.
- Existing automated checks for the current PR head report Godot 4.8 validation: success; Android debug APK: success. This is CI evidence, not physical Xperia L3 acceptance.
- The Android workflow currently runs on pull requests/manual dispatch only (not push), with concurrency cancellation. Preserve this to avoid duplicate builds. Its artifact/APK names still say Gen2 and must be updated for Gen3 if this sprint changes scripts.
- Preserve the Gen 2 branch and open PR unchanged. Do not merge PR #2.

## Recommended goal for a 30-minute sprint
**Turn the plain sphere into a visibly living, lightly uneven miniature planet while retaining all Gen 2 gameplay and touch controls.**

Aim for one cohesive, low-cost vertical slice:
1. Replace the plain sphere visual with a deterministic, gently varied low-poly spherical surface. Generate visual mesh and static collision from the same displaced geometry so the player and physics props do not float or sink. Keep the variation shallow and retain the existing planet radius and radial movement model.
2. Add sparse, deterministic surface dressing: a small number of stylised trees/bushes, rocks and grass clusters. Prefer built-in low-poly primitives as the guaranteed fallback; use MultiMesh for repeated instances where it is straightforward.
3. Add one small decorative pond as a static visual surface (no fluid simulation).
4. Keep lighting simple and reuse the existing environment. Avoid expensive wind animation, real-time water, high-detail shaders, dynamic LOD or a full terrain framework.
5. Retain swipe movement as default, right-side camera look, visible D-pad and action buttons in both modes, settings, jump and grab/carry/drop/throw.

Why this is the strongest 30-minute target: it creates an obvious visual improvement and establishes reusable, deterministic environment-generation code without introducing native extensions, a large terrain editor, complex physics, or a risky replacement planet framework.

## Reuse and licence research
- KayKit Forest Nature Pack: the creator's official page describes a free tier with 100+ tree, bush, grass and rock models, GLTF/FBX/OBJ formats, mobile-oriented low-poly models and CC0 licensing. Official page: https://kaylousberg.com/game-assets/forest-nature-pack . It is a promising reusable asset source. The sprint should use it only if the exact downloaded archive and its licence/readme are verified and a small subset imports cleanly into Godot 4.8 within the time budget. Otherwise use built-in primitives; do not block the sprint on importing it.
- Quaternius Stylized Nature MegaKit: 116 models, CC0, Godot 4.2.2+ listing; the free Godot Store package is listed as 104.09 MB and marked unstable/experimental. Useful alternative, but not preferred for this small low-resource sprint. Sources: https://store.godotengine.org/asset/quaternius/stylized-nature-megakit/ and https://quaternius.itch.io/stylized-nature-megakit .
- Cuberact Procedural Planet - Chunked LOD: MIT, pure GDScript + GLSL, Godot 4.6+, no GDExtensions. It demonstrates cube-to-sphere projection, procedural shader terrain and atmosphere, but its large-planet chunked LOD and shader-heavy rendering are unnecessary for a radius-12 miniature planet and introduce Compatibility/mobile validation risk. Reuse concepts only; do not import the full system for this sprint. Source: https://github.com/cuberact/godot-cuberact-planet-chunked-lod .
- Mossridge Terrain: Godot 4.8, GDScript/shaders, Compatibility renderer, MIT according to the Godot Store listing, with vegetation, water, collision and MultiMesh features. However, the listing marks v1.5.0 unstable/experimental and it is an editor terrain tool for 256×256 metre terrain, not a ready-made spherical runtime system. Do not import it into this sprint. Source: https://store.godotengine.org/asset/skuarex/mossridge-terrain/ .
- Procedural Terrain Generator for Godot by EmberNoGlow: CC0, pure Godot 4 GDScript, tested on Godot 4.4; it is a heightmap terrain generator for MeshInstance3D, not a spherical terrain solution. It may inform mesh generation, but direct integration is not recommended. Source: https://github.com/EmberNoGlow/Procedural-Terrain-Generator-for-Godot .
- Licence rule: verify the exact archive's licence and bundled notices independently from the creator's page before copying any files. No third-party asset or code has been imported during preparation.

## Planned implementation order (30-minute coding window)
1. 0–3 min: create/confirm implementation files and constants; keep `player.gd` and `touch_hud.gd` untouched unless a verified integration issue requires a minimal change.
2. 3–11 min: build deterministic spherical mesh displacement with bounded amplitude; derive static collision from the same mesh; keep a safe sphere-collider fallback if exact collision cannot be validated.
3. 11–20 min: add reusable seeded surface placement for a small set of low-poly vegetation/rocks; use instancing for repeated meshes and a guaranteed primitive fallback.
4. 20–23 min: add a small static pond and modest visual polish.
5. 23–27 min: run Godot import/headless smoke tests and verify surface collision, player radial alignment, existing controls and interactions.
6. 27–30 min: update Gen3 APK artifact naming if needed, commit the prepared implementation, and start the Android PR workflow. CI may finish after the 30-minute coding window; report its real state.

## Performance and safety budgets (initial targets, not measured results)
- No native extensions or new runtime plugins.
- Keep the generated planet mesh modest (target no more than roughly 2,000 vertices for the first pass).
- Keep vegetation sparse (initial target around 20–40 total visible instances) and prefer MultiMesh for repeated identical meshes.
- Keep one directional light, simple materials, no real-time shadows on every plant, no animated water and no per-frame terrain regeneration.
- Use one deterministic seed so tests and screenshots are reproducible.
- Use a single static collision surface derived from the generated planet mesh if stable; otherwise revert to the known-good sphere collider and reduce terrain displacement to a safe visual overlay.

## Acceptance and regression checks
- Godot 4.8 project imports and main scene starts without script errors.
- Planet visibly differs from a plain sphere and is repeatable for a fixed seed.
- Collision matches the displaced surface, or the documented safe fallback is active.
- Player remains grounded/aligned; radial gravity and prop behaviour remain intact.
- Swipe remains the default; right-side look works; D-pad and JUMP/GRAB/THROW remain visible; settings still switch modes.
- Grab/carry/drop/throw and jump remain functional.
- Android debug APK export succeeds and archive is verified.
- Physical Xperia L3 / Android 8.1 test remains an owner acceptance step and must not be claimed complete by CI.

## Backup tasks
- Terrain/collision generation takes too long or is unstable: retain the sphere collider and add only shallow visual patches/low-poly surface details that cannot create unsafe foot-height gaps.
- Asset archive/import/licence cannot be verified quickly: use built-in primitive trees, rocks and grass; do not copy unverified assets.
- MultiMesh integration costs too much time: use a small fixed number of MeshInstance3D nodes.
- Pond material/rendering fails: use a flat, simple blue mesh.
- Performance risk: halve instance count, remove shadows and reduce mesh subdivisions.
- APK workflow is slow: keep it running after the coding window and report the exact pending/success/failure state.

## Sprint execution log
- Owner accepted the recommended Gen 3 goal and issued Start on 2026-12-31.
- Implemented deterministic low-poly spherical terrain (16 rings × 32 segments) with shallow procedural displacement and a static concave collision mesh generated from the same triangle data.
- Added 28 seeded surface placements using built-in low-poly tree, bush, rock and grass meshes, plus a small static decorative pond.
- Improved procedural sky colours and directional lighting; retained the existing player and touch HUD scripts unchanged.
- Extended smoke tests to assert generated terrain, matching collision, pond, existing radial alignment, swipe default, always-visible D-pad, settings and physics interactions.
- Updated Android artifact naming to Gen 3 while preserving PR/manual-only triggers and concurrency cancellation.
- No third-party assets were copied; all new visuals use Godot built-in primitive meshes.
- Godot 4.8 validation workflow run `52894727413`: SUCCESS (project import, main scene, expanded smoke tests).
- Android debug APK workflow run `52894727398`: SUCCESS; APK archive verified and uploaded.
- Artifact: `Godot-Frankenstein-Engine-Gen3-Android-debug`, artifact ID `18301630759`, 55,072,505 bytes; SHA-256 `b945a3060dc9623a09489bbc9aff1d27d9ce63e57236cb21b0e56ea0e2a4647a`; expires 2027-01-07.
- Build commit tested: `3b8afc7a1236dc0a4590b4f745053d33f2a499e5`.
- Physical Xperia L3 / Android 8.1 testing remains outstanding; CI success does not prove device compatibility.

## Approval and delivery boundaries
- Implementation is authorised only on `feature/gen3-living-planet`; do not modify or merge the Gen 2 branch/PR.
- Keep all implementation on `feature/gen3-living-planet`; do not modify or merge the Gen 2 branch/PR.
- No merge, production signing, release, publication, deployment or installation without explicit owner approval.
