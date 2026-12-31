# Gen 5 — Planet Perspective Scaling & Debugging

Status: PREPARED — planning only. Do not implement until the owner separately says Start/Go.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Parent: Gen 4 branch `feature/gen4-movement-interaction`.
- Preserve Gen 4 and all earlier generation branches and draft PRs unchanged.
- New work belongs on `feature/gen5-planet-perspective-scaling`, based on the current Gen 4 branch.
- Gen 4's current world is a radius-12 procedural planet centred at the origin; radial player alignment/gravity and terrain collision are already in place.
- The player camera is in `scenes/player.tscn`, with near clip 0.05 and no project-specific perspective/debug tuning currently visible.
- Main planet construction and procedural surface placement are in `scripts/main.gd`; player camera and radial controller are in `scripts/player.gd`.
- No merge, production signing, release, publication, deployment or installation.

## Goal
Make the small planet read with a more convincing, stable sense of scale and perspective from first-person view, while adding diagnostics that expose scale, camera and radial-world regressions. Preserve actual world dimensions and physics unless testing proves a narrowly scoped correction is necessary.

## Recommended technical approach
1. Keep the physical planet radius and collision geometry authoritative. Do not scale the planet node or mesh independently from its collision, props, player spawn, or radial gravity.
2. Inspect and tune camera perspective deliberately: explicit FOV, near/far clip range and any camera offset/height assumptions. Avoid extreme FOV or a fake zoom that changes gameplay feel.
3. Check the visual scale relationship among player capsule (1.8 high), props (0.65 units), terrain features, vegetation and planet radius. Prefer adjusting visual presentation or camera parameters over changing physics dimensions.
4. Add lightweight debug output/checks for planet radius/centre, player radial distance and up alignment, camera FOV/clip values, terrain/collision bounds, and representative prop scale.
5. Add regression assertions ensuring the planet remains centred, visual terrain and collision share the same generated surface, player stays aligned to the local radial normal, and camera settings remain within safe bounds.
6. If the diagnosis shows no clear perspective defect, retain conservative camera defaults and deliver the diagnostics/tests rather than introducing speculative scaling.

## Ten-minute implementation window
- **0–2 min — diagnose:** inspect current camera defaults, scene/world dimensions, terrain bounds, spawn height, collision and radial calculations; identify the strongest evidenced mismatch.
- **2–5 min — smallest correction:** implement one focused camera/perspective or visual-scale adjustment. Keep physics/world scale unchanged unless a verified bug requires a paired visual+collision change.
- **5–7 min — diagnostics:** add concise opt-in debug reporting or assertions for planet/player/camera scale and radial alignment; avoid noisy per-frame logging in normal play.
- **7–9 min — regression checks:** test planet centre/radius, mesh/collision consistency, player radial alignment, camera projection bounds and existing Gen 4 movement/touch/interactions.
- **9–10 min — delivery:** commit the focused changes, update/create a draft PR against Gen 4, and start the existing Godot validation and Android debug APK workflows once through the PR trigger. CI may finish after the coding window.

## Acceptance checks
- Planet, terrain and collision retain matching dimensions and a common centre.
- Player radial up remains aligned to the planet surface; movement, gravity, jump and interactions are unchanged.
- Camera perspective improves or is explicitly validated as already appropriate; no clipping, severe distortion or unintended zoom.
- Diagnostics make the key scale and camera assumptions inspectable without normal-play log spam.
- Godot headless validation and regression smoke tests pass.
- Android debug APK is exported and archived if CI completes; physical Xperia L3 / Android 8.1 testing remains owner acceptance.

## Fallbacks and scope controls
- If no reliable visual mismatch can be reproduced, do not alter camera feel; add targeted scale diagnostics and tests.
- If a camera change breaks touch look or framing, revert it and retain diagnostics.
- If a physics-scale issue is found, change the authoritative radius and every dependent spawn/terrain/collision/gravity reference together, with regression coverage; never apply an isolated node scale.
- If time is short, prioritise a reproducible diagnosis, one safe correction and regression checks over visual polish.
- No new dependencies, plugins, shaders, imported assets, complex LOD system, floating-origin rewrite or wholesale world redesign.

## Platform and delivery constraints
- Godot 4.8, Compatibility renderer, landscape, 60 FPS, ARMv7 + ARM64, Android 8.1 / Xperia L3 minimum.
- Keep PR/manual-only workflow triggers; do not add duplicate push triggers.
- Debug APK only. CI success is not physical-device acceptance.

## Approval checkpoint
The Gen 5 scope is prepared and saved as a planning checkpoint only. Wait for the owner to accept/revise the goal and then issue a separate Start/Go instruction before implementation.
