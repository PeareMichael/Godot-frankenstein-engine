# Milestone 1 — First Playable Simulation Foundation

## Outcome
A small, runnable Godot 4.8 simulation foundation that can progressively absorb proven open-source systems without coupling every capability into one monolithic project.

## First playable slice
- First-person free-look and movement.
- Physics props and object interaction.
- Grab, carry, drop and throw.
- Desktop controls plus initial touchscreen controls.
- Compatibility renderer and a low-resource mobile target.

## Progressive system integration order
1. **Movement and interaction:** keep the player controller and interaction layer replaceable; improve touch and physics behaviour.
2. **Physics and object behaviours:** reuse suitable Godot physics/interaction components where they add proven value.
3. **Navigation and AI autonomy:** evaluate independent navigation and agent systems; keep agent logic separate from rendering and input.
4. **World and terrain generation:** integrate a proven generator behind a world-generation adapter.
5. **Survival and needs:** add optional needs such as eating only after the world/agent loop is stable.
6. **Resources, crafting and building:** add data-driven inventories and recipes, then construction.
7. **Weather and environment:** add environment simulation as a separate system with bounded performance cost.

## Reuse policy
For each candidate system, record its upstream URL, licence, pinned revision, Godot version, platform compatibility, dependency footprint, integration boundary and local changes before adopting it. Prefer multiple small, replaceable systems over one large framework.

## Current evidence
- Godot 4.8 project import and headless scene launch pass in GitHub Actions.
- Structural smoke test checks one player, camera, interaction ray and eight grabbable props.
- Manual gameplay and Xperia L3 / Android 8.1 validation are not yet complete.
- Android export packaging is not yet configured.

## Completion criteria
Milestone 1 advances through small reviewed increments. The foundation is complete only when the initial interaction loop is manually playable, target-device constraints are validated, and the first reusable upstream system has been integrated with its licence and provenance recorded.
