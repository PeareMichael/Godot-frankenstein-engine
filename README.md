# Godot Frankenstein Engine

A modular, reusable Godot 4.8 foundation for assembling a playable 3D simulation from proven open-source systems.

## First playable Android prototype

This branch creates a lightweight 3D sandbox with a first-person camera and interactive physics props.

- Android-first touchscreen D-pad, touch-look, jump, grab and throw controls.
- Grab/carry/drop/throw physics interaction.
- Eight procedural physics props; no third-party asset downloads.
- Godot 4.8 Compatibility renderer.
- Xperia L3 / Android 8.1 (API 27) is the minimum physical-device target.

## Android build

A tracked debug export preset named `Android` targets the Xperia L3 (Android 8.1 / API 27) and includes armeabi-v7a and arm64-v8a. It uses Godot's default minimum SDK for the prebuilt export template. Export requires Godot 4.8 Android export templates and a configured Android SDK/JDK. See [Android Build and Run](docs/BUILDING.md).

## Development status

The prototype is not yet device-accepted: APK export, Xperia L3 installation and physical touch/performance testing remain outstanding. AI/autonomy, navigation, world generation, survival, inventory/crafting, weather and save/load are later progressive integrations. Desktop is a development convenience, not an acceptance gate.

See [Architecture](docs/ARCHITECTURE.md), [Development Standard](docs/DEVELOPMENT_STANDARD.md), [Milestone 1](docs/MILESTONE_1.md), [Upstream Candidates](docs/UPSTREAM_CANDIDATES.md) and [Sprint Status](docs/SPRINT/SPRINT_STATUS.md).

This repository is separate from Unity-Ai-Sim, World Lab: AI Sim and The Void. No merge, production signing, release, publication, deployment or device installation is authorised by the sprint start.
