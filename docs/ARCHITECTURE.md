# Prototype Architecture

The project uses small replaceable components:

- `scenes/main.tscn` + `scripts/main.gd`: bootstrap, low-cost procedural planet and physics props.
- `scenes/player.tscn` + `scripts/player.gd`: first-person controller, planet-relative gravity, surface alignment and object interaction.
- `scripts/touch_hud.gd`: Android action buttons and persistent control-mode settings.
- Swipe movement is handled by the player input adapter; right-side screen drags control camera look.
- Grabbable physics props are ordinary `RigidBody3D` nodes tagged with the `grabbable` group.
- A screen-space reticle marks the centre of the interaction ray.

The planet is currently a simple sphere with lightweight decorative surface patches. Keep future terrain, weather, AI, inventory and navigation behind replaceable boundaries. Do not couple those systems directly to the player controller.

For third-party systems, verify licence, provenance, Godot version, Android support and performance before importing source.
