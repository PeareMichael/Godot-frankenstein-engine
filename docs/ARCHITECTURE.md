# Godot Frankenstein Engine — Architecture

The project uses small replaceable components and a deterministic, low-cost 3D island world.

## World and terrain

- `scenes/main.tscn` + `scripts/main.gd`: world bootstrap, metre-scaled island terrain, irregular coastline, surrounding ocean, vegetation, central base camp, survival interactables and physics props.
- World scale convention: 1 Godot unit = 1 metre. The player capsule height (1.8 m) is the reference for environment and prop proportions.
- The island is generated deterministically from a fixed seed. Terrain height sampling, visual mesh vertices and concave collision faces share the same generated surface.
- The island is approximately 120 m across, with broad deterministic coastline variation, central rolling high ground, low coastal beaches and a large surrounding ocean plane.
- The terrain uses low-poly SurfaceTool geometry, vertex-colour material zones and the mobile Compatibility renderer. Keep material response bright and readable; avoid expensive post-processing and water simulation.
- The central base camp is the world landmark: shelter, lit/cookable fire ring, bedroll, log seats, storage crate, supply wood and simple outward trails.

## Actors and interactions

- `scenes/player.tscn` + `scripts/player.gd`: third-person CharacterBody3D controller, touch/mouse camera input, movement, jumping, carrying, throwing and camera-ray interaction.
- `scripts/character_visual.gd`: reusable 18-bone humanoid visual and procedural animation states.
- `scripts/touch_hud.gd`: Android action buttons and persistent control-mode settings.
- `scripts/actor_resources.gd`: actor-owned session resource ledger.
- `scripts/survival_interactable.gd`: shared actor-oriented methods for fishing, harvestable trees and campfire cooking. Player UI and future AI actors use the same interaction contract; interactions are not driven by screen coordinates.
- Grabbable physics props are ordinary `RigidBody3D` nodes tagged with the `grabbable` group.
- A screen-space reticle marks the centre of the interaction ray.

## Constraints

- Android-first: Godot 4.8, Compatibility renderer, landscape, ARMv7 + ARM64, Android 8.1 minimum and Xperia L3 physical acceptance.
- Keep terrain, vegetation, camp props and physics lightweight and deterministic.
- Preserve the existing player controller and survival interaction contract when changing world geometry.
- Keep visual dimensions, collision, spawn positions, camera clipping and interaction distances coherent; do not resize meshes independently of gameplay.
- Future AI perception/navigation, weather, day/night, saves and larger crafting systems remain behind replaceable boundaries and are not part of the current generation.
- For third-party systems, verify licence, provenance, Godot version, Android support and performance before importing source.
