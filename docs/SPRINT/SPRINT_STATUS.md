# Godot Frankenstein Engine — Sprint Status

## Active generation: Gen 8 — World Scale & Island Reconstruction

Status: POST-SPRINT REVIEW REMEDIATION IMPLEMENTED — corrected source and expanded acceptance tests are awaiting fresh Godot 4.8 and Android CI validation; owner-device acceptance remains pending.

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Branch: `feature/gen8-world-scale-island-reconstruction`.
- Exact Gen 7 base: `008ac49c847bb8a5ae3ac2ec9893ccef682e0c55`.
- Draft PR #8: https://github.com/PeareMichael/Godot-frankenstein-engine/pull/8
- Plan: [Gen 8 — World Scale & Island Reconstruction](GEN8_WORLD_SCALE_ISLAND_RECONSTRUCTION_PLAN.md).
- Sprint duration authorised by owner: 60 minutes.
- Gen 7 PR #7 remains open, draft and unmerged. Gen 6 PR #6 remains open, draft and unchanged.

## Agreed scope

- Reconstruct the small Gen 7 disc into a roughly 120 m irregular island with beaches, hills, coastal transitions and surrounding ocean.
- Correct rendering, material response, normals, terrain collision and object proportions.
- Maintain 1 unit = 1 metre with the 1.8 m player capsule as scale reference.
- Build a central base camp with shelter, lit/cookable fire ring, bedroll, seating, storage, supplies and outward paths.
- Preserve Gen 7 character animation, touch controls, physics props, fishing, wood gathering, cooking, resource ledger and shared actor interaction interfaces.
- Android-first, Godot 4.8 Compatibility renderer, ARMv7 + ARM64, Xperia L3 / Android 8.1 minimum.

## Original implementation evidence

- Island radius: 60 m, with deterministic irregular coastline.
- Terrain: 36 rings × 96 segments; visual terrain and collision share generated surface data.
- Central camp: shelter, lit fire ring, bedroll, log seats, storage, wood supply and four outward trail paths.
- Runtime diagnostic reported 51 decorative trees.
- Original extended Gen 8 validation run `52908948571` and Android artifact run `52908948560` passed for source head `b3fd98aa5deebe40bfb842249d13eec73e37ff50`.
- Original APK artifact ID `18306184516` is superseded by the post-review build once the new validation completes.

## Post-sprint detailed review — implemented, validation pending

- [x] Add a visible coastal side wall and matching concave collision, closing the exposed terrain edge.
- [x] Add a deep-water recovery volume and a last-resort fall recovery path to the saved player spawn.
- [x] Move the fishing interaction point onto above-water beach terrain and place its ripple at sea level just offshore.
- [x] Improve first camera framing and orient the starting player toward the central camp.
- [x] Extend the interaction ray by the camera boom distance plus usable reach; explicitly exclude the player body from its own ray.
- [x] Move carried-object positioning to a point in front of the player instead of in front of the offset camera.
- [x] Make trail segments follow sampled terrain heights and extend them toward the coast.
- [x] Add collision to shelter roof panels, back wall, bedroll and log seating as well as the shelter posts and storage.
- [x] Add regression checks for coastal wall, water recovery, shore/ripple placement, camera framing, interaction ray targeting, physical prop grabbing/throwing, terrain-following paths and camp collision.
- [ ] Fresh Godot 4.8 import, main-scene and full regression validation on the latest source head.
- [ ] Fresh Android debug APK export and archive verification from the latest source head.
- [ ] Owner physical-device acceptance on Xperia L3 / Android 8.1.

### Validation history and current source

- A first post-review CI attempt on `95207becfd939fe439a322a29ec1c869b3fb2a15` failed at script parsing because inferred Vector2 trail variables needed explicit types.
- That issue was corrected in `eb32b76634e967d95fcdecd2c4a1aade7737a1a8`; the prop-ray test was then tightened in `94d2c363ac8154a551f4aaf3da5ceb06b2a31fcf`.
- The latest code commit above is the candidate for fresh validation. Do not describe the earlier failed run as a failure of the corrected source, and do not describe the corrected source as passing until a fresh run reports success.

## Approval boundaries

- Owner authorised implementation and remediation within Gen 8.
- No merge, production signing, release, publication, deployment or installation without separate explicit approval.
- CI evidence does not establish physical-device acceptance.
