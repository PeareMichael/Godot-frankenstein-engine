# Godot Frankenstein Engine

A modular, reusable Godot 4.8 foundation for assembling a playable 3D simulation from proven open-source systems.

## Gen 2 — Small Planet Playable Prototype

This branch advances the first playable Android prototype into a small spherical world.

- Small low-cost spherical planet with a walkable collision surface.
- Planet-relative first-person movement and radial gravity.
- Swipe movement on the left side and swipe camera-look on the right.
- Settings menu to switch between swipe and D-pad movement; selection is saved locally.
- Jump and physics-object grab, carry, drop and throw retained.
- Godot 4.8 Compatibility renderer; landscape; 60 FPS cap.
- Xperia L3 / Android 8.1 (API 27) remains the minimum physical-device target.

## Android build

The tracked debug export preset named `Android` includes armeabi-v7a and arm64-v8a. See [Android Build and Run](docs/BUILDING.md). A successful CI APK export is not the same as physical-device acceptance.

## Development status

Gen 2 is a small first step, not a finished planet/world generator. Terrain detail, weather, larger space, AI/autonomy, navigation, survival, inventory/crafting and save/load remain future progressive integrations.

See [Architecture](docs/ARCHITECTURE.md), [Development Standard](docs/DEVELOPMENT_STANDARD.md), [Milestone 1](docs/MILESTONE_1.md), [Milestone 2](docs/MILESTONE_2.md), [Upstream Candidates](docs/UPSTREAM_CANDIDATES.md) and [Sprint Status](docs/SPRINT/SPRINT_STATUS.md).

This repository is separate from Unity-Ai-Sim, World Lab: AI Sim and The Void. No merge, production signing, release, publication, deployment or device installation is authorised by this sprint.
