# Prototype Architecture

The first playable build deliberately uses small replaceable components:

- `scenes/main.tscn` + `scripts/main.gd`: bootstrap and construct the test environment.
- `scenes/player.tscn` + `scripts/player.gd`: isolated first-person movement and basic physics-object interaction.
- `scripts/touch_hud.gd`: touchscreen input adapter that drives the same movement actions and player interaction methods without duplicating gameplay logic.
- Grabbable physics props are ordinary `RigidBody3D` nodes tagged with the `grabbable` group.
- A small screen-space reticle marks the centre of the interaction ray.

Future integrations should sit behind narrow interfaces or scene/script boundaries. Avoid coupling AI, navigation, world generation, survival, crafting, or weather systems directly to the player controller. Prefer reusable upstream projects with compatible licences, pinned revisions, and documented local adaptations. Do not copy third-party source into the project until its licence and provenance have been checked.
