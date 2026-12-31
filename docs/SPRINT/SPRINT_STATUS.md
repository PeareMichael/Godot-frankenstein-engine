# Godot Frankenstein Engine — Sprint Status

## Active generation: Gen 8 — World Scale & Island Reconstruction

Status: IMPLEMENTATION IN PROGRESS — owner authorised Start on 2026-12-31.

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Branch: `feature/gen8-world-scale-island-reconstruction`.
- Exact Gen 7 base: `008ac49c847bb8a5ae3ac2ec9893ccef682e0c55`.
- Planning commit: `1da4fb4a03bce0835474acd5f727f6efaf0406f6`.
- Plan: [Gen 8 — World Scale & Island Reconstruction](GEN8_WORLD_SCALE_ISLAND_RECONSTRUCTION_PLAN.md).
- Planned draft PR target: `feature/gen7-living-character-animation`.
- Default sprint duration: 30 minutes.
- Gen 7 PR #7 remains open, draft and unmerged. Gen 6 PR #6 remains open, draft and unchanged.

## Gen 8 agreed scope

- Reconstruct the 36 m circular Gen 7 terrain disc into a substantially larger, irregular, recognisable island with clear beaches, varied hills/ridges, coastal transitions and surrounding ocean.
- Correct rendering/material/lighting/normals so the land no longer reads as a dark circle.
- Establish coherent 1 unit = 1 metre scale using the 1.8 m player as reference; correct trees, rocks, bushes, props, collision, camera clipping and interaction distances together.
- Build a proper central base camp with a shelter, lit/cookable campfire and fire ring, bedroll, seating, storage/supplies and clear approaches.
- Preserve every Gen 7 feature: character animation, touch controls, physics props, fishing, wood gathering, cooking, resources and shared actor interaction interfaces.
- Android-first, Godot 4.8 Compatibility renderer, ARMv7 + ARM64, Xperia L3 / Android 8.1 minimum.

## Gen 7 completed checkpoint (preserve)

- Branch: `feature/gen7-living-character-animation`.
- Base: Gen 6 commit `4d869da2cd3902a898934e80f5f0883969662073`.
- Draft PR #7: [Gen 7 — Living Island Survival](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/7).
- Implementation commit used for CI: `b96fbe48dea22781551141ad788d9e8089912d19`.
- Latest Gen 7 branch head before Gen 8 preparation: `008ac49c847bb8a5ae3ac2ec9893ccef682e0c55`.
- Godot validation run `52905058123` — SUCCESS.
- Android debug APK run `52905058115` — SUCCESS.
- Artifact: `Gen7-Godot-Frankenstein-Engine-Android`, ID `18305256232`.
- Physical Xperia L3 / Android 8.1 owner acceptance remains pending.

## Gen 8 preparation checkpoint

- [x] Current repository and Gen 7 PR/branch inspected.
- [x] Root world dimensions and current scale mismatches recorded.
- [x] Reuse-first approach selected: extend the existing deterministic Godot mesh generator; no third-party terrain dependency or imported assets.
- [x] Gen 8 feature branch created from the exact Gen 7 head.
- [x] Dependency-ordered 30-minute plan saved.
- [x] Owner authorised implementation; Gen 8 world reconstruction is underway.\n- [ ] Automated validation, Android CI and physical Xperia L3 acceptance — pending.

## Approval boundaries

- Preparation does not authorise implementation.
- No merge, production signing, release, publication, deployment or installation without separate explicit approval.
- CI evidence does not establish physical-device acceptance.
