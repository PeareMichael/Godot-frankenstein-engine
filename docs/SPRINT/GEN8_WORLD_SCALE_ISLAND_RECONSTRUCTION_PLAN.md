# Gen 8 — World Scale & Island Reconstruction (60-Minute Sprint)

Status: IMPLEMENTATION COMPLETE — extended 60-minute sprint, regression hardening and fresh Android artifact all passed; owner-device acceptance pending.

## Agreed goal

Rebuild the existing small circular terrain disc into a recognisable, properly proportioned island with a substantial central base camp. Correct the relationship between the player, terrain, vegetation, props, camp structures, camera visibility and interaction distances.

The first view should clearly communicate: **a sizeable island surrounded by ocean, with varied landforms and a visible base camp in the middle**. This is a world-foundation generation, not an AI generation.

## Repository, baseline and branch

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 7 source branch: `feature/gen7-living-character-animation`.
- Exact Gen 7 source head at preparation: `008ac49c847bb8a5ae3ac2ec9893ccef682e0c55`.
- Gen 7 PR #7 remains open, draft and unmerged; preserve it unchanged.
- Gen 8 branch: `feature/gen8-world-scale-island-reconstruction`, created directly from the exact Gen 7 head above.
- Planned Gen 8 draft PR target: `feature/gen7-living-character-animation`, preserving the complete Gen 7 ancestry.
- Gen 6 PR #6 remains open, draft and unchanged.
- The former Gen 8 survival/AI-ready plan is already absorbed into Gen 7. This new Gen 8 scope supersedes that old generation label; it does not remove or redo Gen 7 survival features.
- No merge, production signing, release, publication, deployment or installation.

## Evidence-based starting diagnosis

The Gen 7 world generator currently has:
- `ISLAND_RADIUS = 18.0`, giving only a 36-metre nominal diameter at the project's existing 1 unit = 1 metre convention.
- A near-perfect radial disc with 18 terrain rings and 48 angular segments.
- A single simple height profile and broad green vertex-colour region, with a narrow sand band near the edge.
- A flat 180-metre ocean plane with a dark, slightly metallic material.
- Sparse, small primitive vegetation; ordinary trees are roughly 1.5 metres high, close to or below the 1.8-metre player height.
- A tiny campsite: campfire, log seat and bedroll, without a shelter, storage, camp clearing or readable base layout.
- A third-person camera with an 80-metre far clip, which is too short to show a much larger island in one coherent view.

These are concrete starting values, not a claim that any one value alone explains every visual symptom. The implementation must inspect the rendered result and diagnose geometry, normals, materials, lighting, sea-level intersection and camera clipping together. Do not merely enlarge the mesh or adjust the camera and call the world fixed.

## World scale convention and design targets

Use one consistent world scale: **1 Godot unit = 1 metre**. Keep the existing player collision capsule at approximately 1.8 metres tall as the primary scale reference.

Provisional targets for implementation and tuning:
- Island horizontal diameter: approximately 110–140 metres (initial radius target around 60 metres), with an irregular coastline rather than a perfect circle.
- Camera far clip and fog range: sufficient to show the island and surrounding ocean without clipping or washing out the land; start by testing roughly 200–250 metres, then tune in-scene.
- Ocean: extend well beyond the visible island and camera horizon; no visible square plane edge.
- Terrain: central elevated/rolling land, several readable hills or ridges, lower coastal ground, sandy beaches and selected rocky headlands/coves.
- Coastline: deterministic angular variation and broad coves/headlands; avoid noisy jagged edges or a uniform circular outline.
- Surface: readable grass, sand, rock and shallow coastal transition. The land must visibly meet the water at sea level; avoid a floating flat disc, dark silhouette or submerged landmass.
- Geometry and collision: derive the walkable visual terrain and static collision from the same generated surface data. Any visible coastal skirt/cliff must not create an invisible collision mismatch.
- Performance: conservative low-poly geometry, simple materials, deterministic placement, bounded physics and no expensive water simulation or post-processing.

The radius and far-clip values are starting targets, not rigid values if camera framing, visibility or Android measurements show a better coherent scale.

## Relative object scale targets

Keep all gameplay dimensions tied to the 1.8-metre player reference. Starting ranges:
- Player collision height: 1.8 m (preserve).
- Mature decorative trees: roughly 5–8 m high; harvestable trees should be comparable, not miniature props.
- Rocks: roughly 0.3–1.5 m across, varied by role.
- Bushes: roughly 0.6–1.2 m high; ground plants remain lower.
- Physics crates/props: generally 0.4–0.8 m across, with collision matching visible mesh.
- Base shelter: roughly 4–6 m footprint and 2.5–3.5 m ridge height.
- Fire ring: roughly 1.0–1.4 m across; seating logs approximately 1.5–2 m long.
- Interaction: retain a believable close-range interaction distance (roughly 3–4 m from the actor, adjusted for the camera ray origin) and ensure collision targets match visible object size.
- Movement, jump, carry distance, throw strength, camera boom and ray length must be reviewed together. Do not scale only meshes while leaving collision, spawn positions or interaction distances behind.

Treat these as coherent art/gameplay targets to tune, not a request to scale every object by one global multiplier.

## Central base camp

Replace the current tiny campsite arrangement with a recognisable, walkable camp in the island's central area:
- A flattened, readable clearing integrated into the terrain.
- A simple but clearly visible shelter (lean-to or compact tent-like structure) with a proper frame and roof silhouette.
- A central, already-lit campfire with a visible stone/fire ring; preserve Gen 7's cooking interaction and resource rules.
- Bedroll and log seating arranged around the fire.
- At least one visible storage/supply crate and a small wood/supply stack.
- A clear open approach and simple paths leading from the camp toward the island interior and coast.
- Player spawn near the camp without starting inside props or blocking the fire interaction.
- Camp structures and props must have consistent visual and collision dimensions where collision is needed.

The camp is the world anchor and first visual landmark. It should look like a small established base, not a collection of tiny floating primitives.

## Reuse-first technical approach

- Extend the existing deterministic generator in `scripts/main.gd`; do not replace it with a heavyweight terrain framework.
- Keep built-in Godot 4.8 nodes, SurfaceTool/ArrayMesh geometry, StandardMaterial3D and primitive meshes unless a measured requirement proves otherwise.
- No third-party runtime dependencies, native extensions, paid assets or unverified asset packs.
- Keep procedural generation, terrain sampling, collision generation, placement/scattering and camp construction in small functions with tunable constants.
- Use a fixed seed for reproducible terrain and object placement.
- Separate terrain visual construction from gameplay interaction rules; preserve the actor-oriented interaction contract and resource ledger from Gen 7.
- Prefer shared scale constants/helpers for object dimensions and ground placement so new objects do not silently drift out of proportion.
- Keep vegetation and decorative props cheap. Use simple geometry and bounded counts; consider MultiMesh only if the current implementation's draw-call cost warrants it.
- Use explicit terrain material choices and stable upward normals. Diagnose the current dark appearance across vertex colours, material response, lighting, fog and ocean material; do not hide geometry errors with post-processing.
- Keep the Compatibility renderer and Xperia L3 / Android 8.1 as the minimum physical target.

No external asset is required for this scope. Existing Godot primitives and procedural mesh code are the smallest compatible solution; avoid importing a new terrain package simply to change the island silhouette.

## Expected implementation areas

- `scripts/main.gd`: island dimensions and shape, deterministic height/coast function, terrain mesh and matching collision, sea-level/coastal transition, ocean size/material, lighting/fog, vegetation/rock placement, scale helpers, central camp layout, spawn and diagnostics.
- `scenes/player.tscn`: camera far clip and any measured camera framing changes; preserve the third-person SpringArm and 70-degree lens unless testing proves a small adjustment is needed.
- `scripts/player.gd`: only measured corrections to movement/carry/interaction distances; preserve the existing controller and interaction contracts.
- `scripts/survival_interactable.gd`: adjust collision/interaction geometry only where required by new world scale; preserve stable IDs and actor-facing methods.
- `tests/smoke_test.gd`: add deterministic assertions for island dimensions/coast variation, ground/collision consistency, material/terrain zones, object-to-player scale, central camp contents, spawn safety and Gen 7 regressions.
- `.github/workflows/godot-validation.yml`: update generation-specific log markers and run all new world-scale and camp checks.
- `.github/workflows/android-apk.yml` and `export_presets.cfg`: consistently rename export, verification and uploaded artifact to `Gen8-Godot-Frankenstein-Engine.apk` / `Gen8-Godot-Frankenstein-Engine-Android`.
- `docs/ARCHITECTURE.md` and `docs/SPRINT/SPRINT_STATUS.md`: record the actual implemented architecture and evidence after work is complete.

Do not change the package identity, Android ABI targets, landscape mode, touch-first UI, or workflow trigger policy.

## Dependency-ordered 60-minute workload

1. **00:00–04:00 — Baseline and scale instrumentation**
   - Confirm the Gen 7 scene and regression tests on the new branch.
   - Introduce shared world-scale constants and diagnostic measurements (player height, island bounds, camera range, representative tree/prop sizes).
   - Record the existing spawn, terrain sampling, physics and interaction invariants.
   - Fallback: keep the current controller untouched and add the minimum measurements needed to guide the world changes.

2. **04:00–13:00 — Reconstruct island silhouette, terrain and ocean**
   - Expand the land to the provisional 110–140 m diameter range.
   - Replace the perfect circle with deterministic broad coastline variation, coves/headlands and a recognisable land profile.
   - Add readable central high ground, rolling hills/ridges, lower coast and a proper sand/grass/rock transition.
   - Ensure top-surface normals, vertex colours/materials and lighting read as bright natural land; make the ocean visibly blue and extend it beyond the island.
   - Generate visual terrain and collision from the same sampled surface/triangle data.
   - Fallback: prioritize irregular coastline, clear land/sea separation, stable top normals and matching collision; defer decorative coastal cliffs.

3. **13:00–18:00 — Correct relative world scale**
   - Re-size decorative and harvestable trees, rocks, bushes, ground plants and physics props against the 1.8 m player.
   - Re-scatter objects deterministically across valid land while leaving the central camp clearing and paths open.
   - Review camera far clip/fog and player movement, carry and interaction ranges against the expanded world.
   - Ensure visible meshes and collision shapes remain aligned and proportional.
   - Fallback: scale and place the main landmarks (trees, rocks, props and fishing spot) correctly before adding more vegetation.

4. **18:00–25:00 — Build the central base camp**
   - Create the central clearing and a clearly readable shelter silhouette.
   - Arrange the existing lit/cookable fire, fire ring, bedroll, log seats, storage/supply crate and wood stack.
   - Add simple paths or ground cues toward the island interior/coast.
   - Keep the player spawn safe and make the fire immediately usable.
   - Preserve all Gen 7 fishing, tree harvesting, cooking and resource behaviours.
   - Fallback: shelter + fire ring + bedroll + storage + seating are the minimum recognizable camp; decorative details can wait.

5. **25:00–30:00 — Regression, Android delivery and checkpoint**
   - Run Godot 4.8 import/resource validation, main-scene smoke and full Gen 7 + Gen 8 regression assertions.
   - Check island bounds, coastline variation, sampled heights, collision agreement, spawn grounding, camera clipping, representative object scale, camp structure and touch interactions.
   - Start the Android debug APK workflow with ARMv7 + ARM64 and verify the generation-first APK archive.
   - Preserve all existing Gen 7 gameplay; if any regression appears, fix it or reduce the new visual scope rather than hiding the test.
   - CI may finish after the 30-minute implementation window; report actual workflow/artifact evidence.

## Acceptance criteria

- From the initial third-person view, the land clearly reads as a substantial island surrounded by ocean, not a dark circular disc.
- Coastline is visibly irregular and natural, with beaches, varied terrain and selected rocky features.
- Terrain is fully rendered with stable lighting/material response; land-to-water transition is clear.
- Island size is substantially larger than Gen 7's 36 m diameter and the whole scene uses coherent metre-scale dimensions.
- Player, trees, harvestable trees, rocks, bushes, crates, shelter, fire ring and seating have believable relative proportions.
- Camera far clip and atmospheric settings allow the island to be seen without clipping or obscuring it.
- A proper central base camp is immediately visible and includes shelter, lit campfire, fire ring, bedroll, seating and storage/supplies.
- Player spawns safely near camp; terrain collision matches the visible walkable surface.
- Gen 7 character animation, touch controls, physics props, fishing, wood harvesting, cooking, resource ledger and shared actor interaction contract all remain functional.
- Godot 4.8 automated validation passes and a Gen8-named Android debug APK is exported and archive-verified if CI completes.
- Physical Xperia L3 / Android 8.1 acceptance remains owner testing; CI is not device acceptance.

## Risks, fallbacks and exclusions

- **Terrain/collision mismatch:** derive both from the same geometry data and assert sampled ground contact; never resize only the visible mesh.
- **Dark or invisible island persists:** inspect normals, winding, material albedo/vertex colours, light direction, fog and water surface separately; use a simple bright opaque material fallback before adding effects.
- **Mobile performance:** reduce terrain rings/segments, vegetation counts, shadow cost and material variety before compromising world scale or camp readability.
- **Camera cannot show the island:** tune far clip and fog coherently; do not fake scale by scaling distant objects.
- **Sprint time pressure:** finish the recognisable island, correct scale, central shelter/camp and playable Gen 7 regressions before optional decoration.
- No autonomous AI, navigation, new survival mechanics, crafting/building system, inventory redesign, weather, day/night, wildlife simulation, multiplayer, LOD framework, floating origin, volumetric fog, realistic water simulation, imported asset packs or unrelated UI redesign.
- No merge, production signing, release, publication, deployment or installation.

## Implementation checkpoint and acceptance status

This plan is saved on `feature/gen8-world-scale-island-reconstruction`, based on Gen 7 head `008ac49c847bb8a5ae3ac2ec9893ccef682e0c55`. The owner authorised Gen 8 implementation on 2026-12-31. The extended 60-minute implementation and regression-hardening checkpoint is complete. Physical Xperia L3 / Android 8.1 visual and gameplay acceptance remains with the owner.

### Implementation evidence

- Draft PR #8: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/8
- Implementation head at the time of the CI pass: `b55e2b753820bc0c1648fda5c5ac17e6a454e758`.
- Godot 4.8 validation run `52908529480` — SUCCESS (import/resource validation, main scene and full regression suite).
- Android debug APK run `52908529520` — SUCCESS (export, archive verification and upload).
- APK: `Gen8-Godot-Frankenstein-Engine.apk`, 55,539,764 bytes.
- Artifact ID `18306736686`; artifact ZIP size 55,097,649 bytes; SHA-256 `4ec6f14c138ae796e6db15b3870093f1d8ca08eeb76c031bf860ac6a4766e82c`.
- Download: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52908529520/artifacts/18306736686
- Physical installation and visual inspection have not been performed by the owner; do not mark device acceptance complete until the owner reports results.


## Extended 60-minute sprint — second-half work

The first implementation phase delivered the island, coastline, terrain collision, vegetation, camp, preserved Gen 7 interactions and an initial Android debug APK. The owner then authorised a 60-minute sprint, extending the work with a dedicated scale/framing and regression-hardening phase.

### 30:00–40:00 — Player framing and scale coherence
- Tune the third-person spring arm for the larger 120 m world without abandoning a readable player-follow view.
- Keep the 1.8 m capsule and 1 m = 1 unit convention unchanged.
- Verify the camera far clip, interaction ray and carry distance remain independently appropriate.
- Avoid changing movement speed, jump height or the Gen 7 touch-control contract without evidence.

### 40:00–50:00 — Terrain, camp and collision hardening
- Assert the concave collision contains the generated island surface triangles.
- Verify the camp clearing is level and walkable around the spawn and fire.
- Verify shelter posts have physical collision while decorative camp details remain lightweight.
- Confirm terrain visuals and collision are generated from the same face data.

### 50:00–60:00 — Full regression, Android artifact and evidence
- Re-run Godot 4.8 import, main-scene startup and full Gen 7/Gen 8 smoke tests.
- Re-export and archive-verify the generation-first Android debug APK.
- Record the exact commit, workflow run IDs, artifact ID, byte size and digest.
- Keep physical Xperia L3 / Android 8.1 testing as owner acceptance.
- Update sprint status and the draft PR description with evidence; do not merge or release.

### Extended sprint acceptance
- Third-person follow framing is widened moderately for the larger island.
- Terrain collision is structurally checked, not merely checked for node existence.
- Central camp clearing and shelter collision are covered by automated regression assertions.
- All earlier Gen 8 and Gen 7 requirements remain passing.
- A fresh Gen8-named Android debug artifact is produced and verified.
- No merge, production signing, release, publication, deployment or installation.


## Final 60-minute sprint evidence

- Final implementation head at CI: `b3fd98aa5deebe40bfb842249d13eec73e37ff50`.
- Godot 4.8 validation run `52908948571` — SUCCESS; import, main-scene startup and extended Gen 8 + Gen 7 smoke tests passed.
- Android debug APK run `52908948560` — SUCCESS; Godot Android export, APK archive integrity check and artifact upload passed.
- Final APK: `Gen8-Godot-Frankenstein-Engine.apk`, 55,539,764 bytes.
- Final artifact: `Gen8-Godot-Frankenstein-Engine-Android`, ID `18306184516`, ZIP size 55,098,385 bytes, SHA-256 `dbd311ee1b9e8032a76487107628ad01337ec273d3b7d1f39200c2982ac7c9eb`.
- Final artifact URL: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52908948560/artifacts/18306184516
- The extended checks verified 20,448+ terrain collision vertices, 5.8 m spring-arm framing, a level central clearing, shelter post collision and the preserved Gen 7 interaction/gameplay suite.
- Xperia L3 / Android 8.1 physical acceptance remains with the owner. CI does not claim a physical install or visual acceptance.


### Final extended-phase evidence

- Final validated head: `b3fd98aa5deebe40bfb842249d13eec73e37ff50`.
- Godot 4.8 validation run `52908948571` — SUCCESS (import, main-scene smoke, structural world/collision/camp checks and Gen 7 gameplay regressions).
- Android debug APK run `52908948560` — SUCCESS (export, archive integrity verification and upload).
- APK: `Gen8-Godot-Frankenstein-Engine.apk`, 55,539,764 bytes.
- Artifact ID `18306184516`; ZIP size 55,098,385 bytes; SHA-256 `dbd311ee1b9e8032a76487107628ad01337ec273d3b7d1f39200c2982ac7c9eb`.
- Download: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52908948560/artifacts/18306184516
- Owner installation and visual/gameplay testing remain outstanding; CI is not physical-device acceptance.


## Post-sprint detailed review and remediation

A source-level review after the original sprint found several gaps not covered by the original structural smoke test. The following remediations have been committed; they remain subject to fresh CI and owner-device verification.

- **Coastal edge:** generated a visible low-poly coastal side wall from the outer terrain ring down to the underwater boundary, with matching concave collision.
- **Water escape/recovery:** added a deep-water Area3D recovery volume plus a last-resort below-world check. The player returns to the saved safe spawn and drops any held object.
- **Fishing placement:** moved the interaction marker to accessible beach terrain above sea level; its visible ripple is offset to the actual sea surface just beyond the coastline.
- **Camera and reach:** the initial character faces the central camp and the camera begins with a deliberate downward angle. The interaction ray now starts at the player camera pivot, follows the same line as the camera view without the boom offset, has 3.7 m of forward reach, and excludes the player body. Carried objects are positioned relative to the player, not the offset camera.
- **Camp physicality:** shelter roof panels and back wall now have collision; bedroll and log seats also have matching simple collision. Storage and posts retain their existing collision.
- **Trail placement:** path segments sample both ends of each segment, use a matching slope and extend toward the shoreline rather than stopping short.
- **Scale configuration:** shared constants now cover shore placement, coastal depth, trail spacing/width and shelter-post height alongside the existing metre/player/island constants.
- **Acceptance tests:** added spatial assertions for shore height and ripple sea level; coastal wall and water recovery checks; opening camera and ray reach checks; actual ray targeting for fishing and a grabbable prop; grab/throw verification; and camp/path collision checks.

### Review validation rule

The first remediation CI attempt exposed a GDScript inference issue in trail coordinate variables. It was fixed by explicitly typing the Vector2 values. The corrected source has now passed fresh Godot 4.8 and Android export workflows (runs `52911051787` and `52911051824`). Earlier CI results for the original Gen 8 implementation do not validate these post-review changes.

Physical Xperia L3 / Android 8.1 visual, performance and gameplay acceptance remains outstanding. No merge, production signing, release, publication, deployment or installation is authorised by this review.


### Post-review validation completed

- Validated source head: `5c86635ef31bf2c3b6802d2ed675ff6541775be7`.
- Godot 4.8 run `52911051787` — SUCCESS; import, main-scene startup and expanded Gen 8 + Gen 7 regression checks passed.
- Android debug export run `52911051824` — SUCCESS; export, APK archive integrity verification and artifact upload passed.
- APK: `Gen8-Godot-Frankenstein-Engine.apk`, 55,547,956 bytes.
- Artifact ID `18306758548`; ZIP size 55,105,069 bytes; SHA-256 `f1aa949c93386edaf7a5212501aa7e733713d3e037f173a0ef557f1a7640b66d`.
- Artifact URL: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52911051824/artifacts/18306758548
- Physical Xperia L3 / Android 8.1 visual, gameplay and performance acceptance remains outstanding.
