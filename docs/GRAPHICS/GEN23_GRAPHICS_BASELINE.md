# Gen 23 Graphics Baseline — Natural World Foundation

**Status:** Implemented and CI-verified; owner-device visual/performance acceptance remains pending.  
**Renderer:** Godot 4.8 GL Compatibility (mobile path retained).  
**World model:** Existing deterministic resource-only island; gameplay and collision authority remain in the simulation/world scripts.

## Architecture

### Simulation/presentation boundary
- Interactive and persistent resources remain individually addressable world objects with their existing stable IDs, scripts and collision.
- Decorative foliage is presentation-only. It does not create physics bodies, interactable affordances, inventory entries or persistent world state.
- Gen23 graphics are attached after the playable core is created so the player and controls can become available before optional decoration is populated.

### Surface treatment
- The island retains its deterministic terrain mesh and collision geometry.
- Terrain vertex colours continue to express broad biome/elevation bands.
- A seeded FastNoiseLite / NoiseTexture2D surface layer adds subtle spatial variation using world-space terrain UVs. No external texture download or runtime network access is required.
- Material roughness remains high for the natural ground surface.

### Batched ground cover
- scripts/gen23_graphics_foundation.gd owns deterministic decorative ground-cover placement.
- One MultiMeshInstance3D batches up to 520 repeated ground-cover meshes.
- Decorative tree trunks remain individually addressable while all repeated canopy crowns are batched into one additional MultiMeshInstance3D; this preserves the tree population while reducing repeated canopy draw submissions.
- Seeded placement samples the island interior and rejects coastal/water/low-ground locations.
- Decorative shadows are disabled for this small repeated detail to avoid unnecessary shadow-map work.
- The system logs accepted instance count and exposes a group for diagnostics.
- A dedicated headless test verifies deterministic acceptance, allocation/visible counts, batching and absence of per-instance physics nodes.
- The inherited world smoke test verifies the procedural terrain texture, visible ground-cover population, shadow policy and canopy-batch/tree-count consistency.

## Performance strategy

- Keep the existing GL Compatibility renderer for the current mobile target.
- Use MultiMesh for repeated decorative detail rather than hundreds of independent scene nodes.
- Keep interactive resources separate from presentation batching.
- Defer optional decoration until after the playable core has entered the scene tree.
- Emit scene-node, decorative-tree and batched-instance counts in debug diagnostics.
- Treat desktop CI timings as regression signals only. They do not establish FPS, thermals or memory use on the owner's phone.

## Preserved invariants

- No starter house, shelter, camp, fire, bedroll, storage, settlement or starter equipment is introduced.
- Existing terrain collision, water recovery, player interaction, resource identity and world persistence remain authoritative.
- Frank's survival, cognition, memory, learning, communication and autonomous simulation systems are not replaced by rendering code.
- Gen16 remains the accepted baseline until the owner explicitly promotes a later generation.

## Current limitations / next extensions

- Existing tree, bush and rock silhouettes are still primitive procedural meshes; a more substantial asset/foliage treatment remains a follow-on visual pass.
- Ground cover is static; wind animation and distance-based density/LOD are not yet implemented.
- No owner-device frame-rate, thermal or memory measurement has been performed.
- Visual acceptance requires inspecting the newly built APK on the target device.

## Verification record

The Gen23 test and complete inherited Godot regression suite are wired into .github/workflows/godot-validation.yml. The Android debug export is wired to run only from an explicit [build-gen23-apk] marker push to the Gen23 branch (or manual workflow dispatch). Record actual run IDs, artifact metadata, checksum and test outcomes in the Gen23 closeout after those runs finish.
