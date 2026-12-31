# Milestone 1 — First Playable Simulation Foundation

## Outcome
A small, runnable Android simulation foundation that can progressively absorb proven open-source systems without coupling every capability into one monolithic project.

## First playable slice
- Android-first first-person free-look and movement.
- Touch D-pad, touch-look, jump and object action controls.
- Physics props and object interaction.
- Grab, carry, drop and throw.
- Godot 4.8 Compatibility renderer and low-resource device target.
- Debug APK export path for Xperia L3 / Android 8.1.

## Progressive system integration order
1. **Movement and interaction:** keep the player controller and interaction layer replaceable; validate touch behaviour on Android.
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
- Structural and interaction tests cover the first-person controller, touch HUD and physics object loop.
- An Android debug export preset targets API 27+ and both common ARM ABIs; actual export still depends on local Godot Android templates and SDK/JDK.
- Physical Xperia L3 / Android 8.1 validation is not yet complete.

## Completion criteria
The first playable foundation is accepted when a debug APK exports, installs and completes the core touch-and-physics interaction loop on the Xperia L3. Desktop gameplay is not a gate. Subsequent milestones add reusable systems progressively.
