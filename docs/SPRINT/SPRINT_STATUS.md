# Godot Frankenstein Engine — Sprint Status

## Latest completed generation: Gen 31 — Expandable Scientific World Foundation

Status: **engineering sprint complete; exact-head validation and temporary-debug-key Android APK build/independent verification passed; owner-device acceptance remains separate**.

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Branch: `feature/gen31-expandable-scientific-world-foundation`.
- PR #39: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/39 — **open, draft, unmerged**.
- Current PR head: `c58415dc3e3058b8579477bd0898c88a16ef83fa`.
- Validated application/test source: `8f9b81eb56f569d04a058901c60401756055714e`.
- The seven commits after the validated source are documentation/gate-only; GitHub comparison confirms no project, script, test, add-on, Android source, asset or export-preset changes after the validated source.
- Plan and review: [Gen31 70-minute implementation plan](GEN31_70_MINUTE_IMPLEMENTATION_PLAN.md).
- Implementation and delivery evidence: [Gen31 implementation log](GEN31_IMPLEMENTATION_LOG.md).
- Exact-head Godot 4.8 validation: [push run 53317427638](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317427638) and [PR run 53317431449](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317431449) — **both SUCCESS**, all 30 steps.
- Android debug APK build and independent verification: [run 53317665960](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317665960) — **SUCCESS**, all 22 primary steps.
- Artifact: [Gen31 Android validation APK](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317665960/artifacts/18473587099), artifact ID `18473587099`, expires 2027-02-01.
- APK SHA-256: `40cfbe72f0c1bcaf6d6cf049cf7ee906dd002d689e874fe185e7844d073ee091`; artifact ZIP SHA-256: `5d21ae486246d93f7cb5dc5e3c4395a0e3bf4d507de0b8a594be80353505c`.
- Android contract: Godot 4.8 GL Compatibility, package `com.pearemichael.godotfrankensteinengine`, version `0.31.0` / code `32`, min SDK 24, target SDK 35, ARMv7 + ARM64. Temporary CI Android debug key only; **not production-signed**.
- Delivered: typed finite-stock fruit lifecycle, timer-bounded registered-resource coordinator, Gen26 authoritative simulation-time deadlines, deterministic regrowth, stable-ID persistence, rollback on failed harvest/regrowth save, legacy save compatibility and offline catch-up freeze.
- Review: 18 changed files; no third-party runtime dependency, paid service, network runtime dependency, renderer change, Android minimum-version change or project identity change.
- Not yet owner-accepted: physical installation, Xperia L3 visual/gameplay/performance/memory/thermal validation. CI does not establish those outcomes.
- No merge, production signing, release, publication, deployment, distribution or owner-device installation has occurred or is authorised.

## Current preparation: Gen32 — Consolidation and Deferred-Work Closure

Status: **prepared for owner review; implementation not started**. Gen32 will preserve Gen31 and use a separate branch. The fruit-producing plant taxonomy correction is a priority: fruit bushes are low-growing plants on the ground; wood trees are a separate harvestable resource. Gen32 must migrate the old `fruit_tree` stable identity and saved state without losing stock or deadlines, while retaining the separate `harvest_tree` wood-harvest interaction.

- Preparation plan: [Gen32 consolidation preparation](GEN32_CONSOLIDATION_PREPARATION.md).
- Deferred-work register: [Gen32 deferred-work register](GEN32_DEFERRED_WORK_REGISTER.md).
- Start remains a separate owner instruction after review of the prepared scope.

## Prior generation records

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

Status: **implementation and CI delivery complete; owner physical-device acceptance pending**. The owner authorised the 70-minute sprint at 2026-12-31 13:01 UTC.

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Branch: `feature/gen10-first-ai-survival-resources`.
- Latest implementation source commit: `78d48a32eaf88ed41984f4799f797e8100621616`.
- Preparation base: Gen 9 source head `31936ddf252226f007b1a078fb066d25e7f5eeda`.
- Plan: [Gen 10 — First AI, Survival Resources & Compact Island](GEN10_FIRST_AI_SURVIVAL_RESOURCES_PLAN.md).
- Owner-authorised duration: 70 minutes, including the sprint-only final 10-minute optimisation and extended-check block.
- Weighted implementation/CI completion: **100%**. Physical-device owner acceptance is a separate pending gate and is not claimed complete.
- Delivered: approximately 84 m irregular island bounds (39 m base radius; measured mesh AABB approximately 84.3 m × 80.8 m), while retaining 1 m/unit and existing object dimensions; data-defined shared inventory for wood, fruit, raw fish, cooked fish and fishing rod; exactly one starting player rod; visible/depleting fruit tree; inland pond with six visible fish and finite stock; rod-gated fishing; and one autonomous hungry resident using idle/seek/collect/eat states and the same interaction contract as the player.
- Preserved: Gen 9 joystick default, D-pad/swipe fallbacks, humanoid rig, camp/shelter, campfire cooking, shore fishing, wood harvesting, physics props, camera and touch controls.
- Optimisations: AI food scans are timer-bounded (1.25 s), resident nameplate refresh is throttled to 2 Hz, pond fish and fruit share mesh resources, interaction availability is computed once per observation, and the world caches its player reference for recovery checks. Campfire completion now holds a weak reference to the current actor so an actor removed during cooking is handled safely.
- Godot 4.8 validation run [`52971925191`](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52971925191) — **SUCCESS**. Import, main-scene startup and the full Gen 10 smoke test passed, including autonomous fruit collection/eating and hunger restoration, fruit/pond stock depletion and visual removal, missing-rod rejection, inventory underflow protection, cooking overlap prevention, actor removal during a cooking timer, and retained Gen 7/8/9 regressions.
- CI headless startup sample: playable core 50 ms; deferred decoration 19 ms; total 73 ms. This is a headless CI measurement, not Xperia L3 runtime performance.
- Android debug export run [`52971925163`](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52971925163) — **SUCCESS**. APK archive integrity verification and artifact upload passed.
- APK: `Gen10-Godot-Frankenstein-Engine.apk`, 55,564,680 bytes. Artifact: `Gen10-Godot-Frankenstein-Engine-Android`, ID `18332354219`, ZIP size 55,121,579 bytes, SHA-256 `20abad6405ef6079738cb1220b5648a8fc211856eccfa4ede7de022d0f29aa0f`; expires 2027-01-07.
- Android package version code 10 (`0.10.0`); ARMv7 and ARM64 enabled; Godot 4.8 Compatibility renderer retained.
- Draft PR #11: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/11 (open, unmerged; based on the Gen 9 playability branch).
- The CI APK uses a temporary debug signing key. If its signature differs from an already-installed build, uninstall the older app before installing this APK.
- Outstanding owner checks: install and test on the Xperia L3 / Android 8.1; verify visuals, touch controls, AI movement/food cycle, frame rate, memory and thermals. CI export does not prove physical-device compatibility.
- No merge, production signing, release, publication, deployment or installation has been performed.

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
