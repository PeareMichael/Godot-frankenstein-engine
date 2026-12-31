# Godot Frankenstein Engine — Sprint Status

## Latest implemented generation: Gen 9 — Android Playability & World Polish

Status: implementation and CI delivery complete; physical-device acceptance pending.

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Branch: `feature/gen9-android-playability-polish`.
- Base: Gen 8 commit `4493a6931e127c02b6ded64955ff0f7fb52aae53`.
- Draft PR #10: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/10
- Plan: [Gen 9 — Android Playability & World Polish](GEN9_ANDROID_PLAYABILITY_POLISH_PLAN.md).
- Owner-authorised sprint duration: 20 minutes.
- Completed: default virtual joystick with D-pad/swipe alternatives; player movement integration; arm capsule alignment; deferred nonessential decoration; shared material cache; startup timing; generation-first APK naming.
- Godot 4.8 validation run `52963383696` — SUCCESS, including forward/lateral joystick movement and preserved Gen 8/Gen 7 regressions.
- Android debug export run `52963383628` — SUCCESS. APK archive verification and artifact upload passed.
- Artifact: `Gen9-Godot-Frankenstein-Engine-Android`, ID `18328483725`, ZIP size 55,110,143 bytes; expires 2027-01-07.
- APK source code matches current Gen 9 branch; two commits after the workflow SHA changed documentation only.
- Gen 9 draft PR #10 remains open and unmerged. No production signing, release, publication, deployment or installation.

## Current generation: Gen 10 — First AI, Survival Resources & Compact Island

Status: **implementation delivered; final acceptance validation pending**; owner started the 70-minute sprint at 2026-12-31 13:01 UTC.

- Branch: `feature/gen10-first-ai-survival-resources`.
- Preparation base: Gen 9 source head `31936ddf252226f007b1a078fb066d25e7f5eeda`.
- Preparation checkpoint: `01baf0dbf45a76c22e62dfa90ec3ba3453794c93`; owner-authorised 70-minute plan update: `fb96fdccd2e43162320295277dde88f4544512db`.
- Plan: [Gen 10 — First AI, Survival Resources & Compact Island](GEN10_FIRST_AI_SURVIVAL_RESOURCES_PLAN.md).
- Owner-authorised duration: 70 minutes (supersedes the earlier 60-minute preparation).
- Scope: compact the island to about 84 m diameter while preserving metre-scale objects; add data-defined resources and actor inventory; give the player a fishing rod; make a fruit-bearing tree and inland pond functional resources; implement one hungry AI that finds, collects and eats fruit through the shared interaction contract; preserve all Gen 9 gameplay and verify Android export.
- Implemented: approximately 84 m irregular island bounds (39 m base radius), data-defined shared inventory, one player fishing rod, visible/depleting fruit and pond fish stock, rod-gated inland fishing, and one autonomous hungry resident with idle/seek/collect/eat states. The AI now uses timed world scans and the same shared interactable contract as the player.
- Draft PR #11: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/11 (open, unmerged).
- Android export run `52970384789` — SUCCESS; APK archive verification and artifact upload passed. Artifact `Gen10-Godot-Frankenstein-Engine-Android`, ID `18332386215`, size 55,120,504 bytes, SHA-256 `ec4ad892ff1c6887be4029665d82c0d50bf94d230f11a915e390975af23b877a`; expires 2027-01-07.
- Final strengthened Godot validation run `52970384634` is still queued; earlier run `52970044168` passed import, main-scene startup and Gen 7/8/9 regression suite before the final autonomous eat-behaviour assertion and Android version-code increment.
- Android package version code is now 10 (`0.10.0`), retaining both ARMv7 and ARM64 ABIs. Gen 11 remains dependent on these real shared interfaces.

## Previous generation: Gen 8 — World Scale & Island Reconstruction

Status: post-review code and Android build validated; physical-device acceptance pending.

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Branch: `feature/gen8-world-scale-island-reconstruction`.
- Current validated source head: `5c86635ef31bf2c3b6802d2ed675ff6541775be7`.
- Exact Gen 7 base: `008ac49c847bb8a5ae3ac2ec9893ccef682e0c55`.
- Draft PR #8: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/8
- Plan: [Gen 8 — World Scale & Island Reconstruction](GEN8_WORLD_SCALE_ISLAND_RECONSTRUCTION_PLAN.md).
- Sprint duration authorised by owner: 60 minutes.
- Gen 7 PR #7 remains open, draft and unmerged. Gen 6 PR #6 remains open, draft and unchanged.

## Original Gen 8 scope

- Reconstruct the small Gen 7 disc into a roughly 120 m irregular island with beaches, hills, coastal transitions and surrounding ocean.
- Correct rendering, material response, normals, terrain collision and object proportions.
- Maintain 1 unit = 1 metre with the 1.8 m player capsule as scale reference.
- Build a central base camp with shelter, lit/cookable fire ring, bedroll, seating, storage, supplies and outward paths.
- Preserve Gen 7 character animation, touch controls, physics props, fishing, wood gathering, cooking, resource ledger and shared actor interaction interfaces.
- Android-first, Godot 4.8 Compatibility renderer, ARMv7 + ARM64, Xperia L3 / Android 8.1 minimum.

## Detailed post-sprint review — remediation completed

- [x] Added a visible coastal side wall from the outer terrain ring to the underwater boundary, with matching concave collision.
- [x] Added a deep-water recovery volume and a player-side fall-height fallback; both return the player to the saved safe spawn.
- [x] Moved fishing interaction to accessible beach terrain above sea level; placed the ripple at sea level just offshore.
- [x] Corrected opening camera framing and pitch, and oriented the player toward the central camp.
- [x] Moved the interaction ray to the player camera pivot. It remains collinear with the camera view but no longer loses useful reach to the camera boom offset; it excludes the player body.
- [x] Moved carried-object positioning in front of the player instead of relative to the offset camera.
- [x] Made trail segments follow sampled terrain heights and extended them toward the coast.
- [x] Added collision to shelter roof panels, back wall, bedroll and log seating, in addition to the existing posts and storage.
- [x] Added regression checks for coastal wall, water recovery, shore/ripple placement, camera framing, actual camera-ray targeting, physical prop grabbing/throwing, terrain-following paths and camp collision.
- [x] Corrected the GDScript trail-coordinate type inference and applied camera setup after the player enters the scene tree.
- [x] Updated the validation workflow's success marker to match the expanded smoke-test output.
- [ ] Owner physical-device visual, gameplay and performance acceptance on Xperia L3 / Android 8.1.

## Fresh post-review validation evidence

- Godot 4.8 validation run `52911051787` — SUCCESS. Import, main-scene startup, expanded island/camp/interaction smoke tests and preserved Gen 7 regressions passed.
- Android debug APK run `52911051824` — SUCCESS. Godot Android export, APK archive integrity verification and artifact upload passed.
- Validated source head: `5c86635ef31bf2c3b6802d2ed675ff6541775be7`.
- APK: `Gen8-Godot-Frankenstein-Engine.apk`, 55,547,956 bytes.
- Artifact: `Gen8-Godot-Frankenstein-Engine-Android`, ID `18306758548`, ZIP size 55,105,069 bytes.
- Artifact SHA-256: `f1aa949c93386edaf7a5212501aa7e733713d3e037f173a0ef557f1a7640b66d`.
- [Download post-review Gen 8 Android artifact](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52911051824/artifacts/18306758548).
- Artifact expiry: 2027-01-07.

## Remaining acceptance

- CI proves the project imports, starts, passes the automated spatial/gameplay regressions and exports a valid APK. It does not prove how the island looks or performs on the Xperia L3.
- Owner installation and physical visual/gameplay/performance testing remain outstanding.
- The earlier APK artifact `18306184516` is superseded by post-review artifact `18306758548`.

## Approval boundaries

- Owner authorised implementation and remediation within Gen 8.
- No merge, production signing, release, publication, deployment or installation without separate explicit approval.
- The APK is a CI-produced debug build, not a production-signed release.
