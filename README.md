# Godot Frankenstein Engine

A modular, reusable Godot 4.8 foundation for assembling a playable 3D simulation from proven open-source systems.

## First playable prototype

This branch creates a lightweight 3D sandbox with a first-person player and interactive physics props.

- WASD movement, mouse look and jumping.
- Press E to grab/carry or drop a physics object.
- Press Q or left-click to throw the held object.
- Procedural primitive environment; no third-party asset downloads.

## Engine and rendering

- Godot 4.8 / GDScript.
- Compatibility renderer selected for a lower-cost baseline.
- Modular player scene and script; runtime-generated test environment.

## Open and run

Open this folder in Godot 4.8 and press F5. See [Building and Running](docs/BUILDING.md) for controls and export notes, and [Architecture](docs/ARCHITECTURE.md) for replaceable system boundaries.

## Development status

This is a first prototype, not a completed engine. AI/autonomy, navigation, world generation, survival, resources/crafting, weather, touch controls, save/load, and Android packaging/validation remain future work.

This repository is separate from Unity-Ai-Sim, World Lab: AI Sim, and The Void. No merge, signing, release, publication, deployment, or device installation is authorised by the sprint start.
