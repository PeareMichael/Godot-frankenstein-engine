# Godot Frankenstein Engine

A modular, reusable Godot 4.8 foundation for assembling a playable 3D simulation from proven open-source systems.

## First playable prototype

This branch creates a lightweight 3D sandbox with a first-person player and interactive physics props.

- WASD movement, mouse look and jumping on desktop.
- On-screen directional controls, touch-look, jump, grab and throw on touchscreen devices.
- Press E to grab/carry or drop a physics object; Q or left-click throws it on desktop.
- Eight procedural physics props; no third-party asset downloads.

## Engine and target

- Godot 4.8 / GDScript.
- Compatibility renderer for a lower-cost Android-capable baseline.
- Xperia L3 / Android 8.1 compatibility is a design target; physical-device validation is still required.
- Modular player scene and script; runtime-generated test environment.

## Open and run

Open this folder in Godot 4.8 and press F5. See [Building and Running](docs/BUILDING.md) for controls and export notes, [Architecture](docs/ARCHITECTURE.md) for replaceable system boundaries, [Development Standard](docs/DEVELOPMENT_STANDARD.md) for the reuse-first workflow, and [Milestone 1](docs/MILESTONE_1.md) for the progressive integration plan, and [Upstream Candidates](docs/UPSTREAM_CANDIDATES.md) for the reuse shortlist and mobile adoption gates, and [Sprint Status](docs/SPRINT/SPRINT_STATUS.md) for evidence and remaining acceptance checks.

## Development status

This is a first prototype, not a completed engine. AI/autonomy, navigation, world generation, survival, resources/crafting, weather, save/load, Android packaging, and physical-device validation remain future work. Reuse suitable upstream systems only after checking licence, provenance, compatibility and maintenance status.

This repository is separate from Unity-Ai-Sim, World Lab: AI Sim, and The Void. No merge, signing, release, publication, deployment, or device installation is authorised by the sprint start.
