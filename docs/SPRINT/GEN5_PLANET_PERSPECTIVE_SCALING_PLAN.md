# Gen 5 — Realistic Planet Perspective & Debugging

Status: PREPARED — planning only. Implementation must not begin until the owner separately says Start/Go.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Parent: Gen 4 branch `feature/gen4-movement-interaction`.
- Feature branch: `feature/gen5-planet-perspective-scaling`, based on Gen 4.
- Preserve Gen 4 and earlier branches and draft PRs unchanged.
- Current planet radius is 12 units, centred at the origin. Planet-relative gravity, radial player alignment and terrain collision are established.
- Camera is in `scenes/player.tscn`; player controller in `scripts/player.gd`; procedural planet and surface life in `scripts/main.gd`.
- No merge, production signing, release, publication, deployment or installation.

## Agreed goal
Create a convincing, realistic planetary perspective from the player's viewpoint. The player should feel physically present on a small spherical world, not as though looking at a scaled model. Preserve the existing playable world and physics.

## Visual direction
1. **Natural curved horizon:** the spherical surface should visibly fall away with distance, with curvature consistent with the actual radius and camera height.
2. **Physically coherent perspective scaling:** nearby vegetation, props and terrain occupy more of the view; distant objects diminish naturally through perspective. Do not manually scale objects by distance as a substitute for perspective.
3. **Atmospheric depth:** use restrained distance haze/sky blending if supported cleanly by Godot 4.8 Compatibility renderer. Keep the horizon readable; avoid heavy post-processing or expensive shaders.
4. **Natural camera lens:** choose a measured field of view and appropriate near/far clipping. Avoid fisheye distortion, exaggerated zoom and camera clipping.
5. **Consistent real-world proportions:** check player capsule height, prop size, vegetation, terrain detail and planet radius together. Preserve the existing 12-unit physical radius unless evidence proves the whole world scale must change.
6. **Stable movement perspective:** camera view must remain comfortable while walking, looking around, jumping and using touch controls; no popping or sudden scale changes.

## Debugging and technical approach
- Establish the actual visual mismatch first using the current scene dimensions and camera settings.
- Keep planet mesh, collision, surface placements, player spawn and radial gravity in one consistent coordinate/scale system. Never scale visuals separately from collision.
- Add lightweight, opt-in diagnostics for planet radius/centre, player radial distance and up alignment, camera FOV/clip range, and representative object dimensions.
- Add regression assertions for common planet centre, terrain/collision agreement, radial alignment, and safe camera projection settings.
- Prefer built-in Godot features and existing project code. Do not add third-party dependencies or imported assets for this short sprint.
- Atmosphere should use a simple Compatibility-renderer-friendly solution; if a convincing effect requires expensive rendering features, use a subtle fallback.

## Ten-minute implementation window
- **0–2 min — diagnose:** inspect camera defaults, planet curvature at player height, scene dimensions, terrain/collision, prop/vegetation scale and current rendering capabilities. Identify the strongest reproducible visual issue.
- **2–5 min — perspective correction:** apply the smallest coherent improvement to camera lens/framing, visual scale or lightweight atmospheric depth. Keep physical world dimensions unchanged unless a verified systemic scale error demands a coordinated correction.
- **5–7 min — diagnostics:** add concise opt-in camera/planet/player scale diagnostics and assertions; no per-frame log spam.
- **7–9 min — regression validation:** verify curvature/perspective assumptions, collision and mesh consistency, player radial alignment, camera bounds, and existing Gen 4 movement, touch and interactions.
- **9–10 min — delivery:** commit the changes, update/create a draft PR against Gen 4, and let the existing PR-only Godot validation and Android debug APK workflows run once. CI may finish after the coding window.

## Acceptance checks
- Planet horizon and object perspective look more natural, without fake distance scaling or fisheye distortion.
- Atmospheric depth is subtle and compatible with the mobile Compatibility renderer, or is omitted if not safely achievable.
- Planet mesh, collision, props and player remain in a coherent scale and coordinate system.
- Radial gravity, movement, jump, touch look, grab/carry/drop/throw and reticle remain functional.
- Diagnostics expose key camera and scale assumptions without cluttering normal play.
- Godot 4.8 validation and regression smoke tests pass.
- Android debug APK artifact is produced and verified if CI completes; physical Xperia L3 / Android 8.1 acceptance remains with the owner.

## Fallbacks and scope limits
- If no reproducible defect is found, preserve camera feel and deliver diagnostics plus regression tests rather than inventing a change.
- If atmosphere is too costly or unsupported in the target renderer, retain the current sky and use only a lightweight distance cue if available.
- If camera tuning harms touch gameplay or causes clipping, revert the tuning and keep diagnostics.
- If physical scale is genuinely wrong, update all dependent dimensions and collision together with tests; never resize only the visible planet.
- No LOD system, floating-origin rewrite, large biome/world redesign, heavy post-processing, new physics systems or wholesale controller rewrite.

## Platform and delivery
- Godot 4.8, Compatibility renderer, landscape, 60 FPS, ARMv7 + ARM64, Android 8.1 / Xperia L3 minimum.
- Preserve PR/manual-only workflow triggers and avoid duplicate builds.
- Debug APK only. CI is not physical-device acceptance.

## Approval checkpoint
This revised realistic-perspective plan is saved for review only. Wait for owner acceptance and a separate Start/Go instruction before implementation.
