# Godot Frankenstein Engine

A mobile-first, persistent 3D world simulation built with Godot 4.8. Frank is an autonomous inhabitant who discovers, learns about and interacts with a natural world.

## Current working foundation — Gen 25 consolidation

The current integration candidate combines the cumulative work from Gen 23, Gen 24 and Gen 25:

- **Natural-world presentation (Gen 23):** deterministic terrain surface variation, seeded ground cover and batched tree canopies using MultiMesh, with presentation kept separate from interactive simulation objects.
- **Mobile rendering hardening (Gen 24):** non-interactive decorative geometry avoids individual real-time shadow casting and is tagged for diagnostics; Godot 4.8 GL Compatibility is retained.
- **Frank's intelligence and conversation (Gen 25):** deterministic offline intent/topic understanding, follow-up and compound-question handling, provenance-aware evidence retrieval, bounded context for optional local inference and conservative response grounding.
- **Preserved simulation:** survival needs, resource discovery and interaction, learning, memory, persistence, embodied behaviour and the resource-only fresh starting world.

This is a **working integration candidate**, not yet the owner-accepted production baseline. Gen16 remains the last explicitly accepted baseline until owner-device review and explicit promotion.

See [Gen 25 Consolidated Working Baseline](docs/BASELINES/GEN25_CONSOLIDATED_WORKING_BASELINE.md) for the architecture, verification gates, known limitations and continuation rules.

## Engine and mobile target

- Godot 4.8; GL Compatibility renderer.
- Android package: `com.pearemichael.godotfrankensteinengine`.
- Gen25 package metadata: version `0.25.0`, version code `26`.
- Android ABIs: `arm64-v8a` and `armeabi-v7a`; minimum SDK 24.
- Xperia L3 / Android 8.1 remains the physical-device compatibility target.
- CI debug APKs are test artifacts, not production releases or proof of device acceptance.

## Development documentation

Start every work session with the [Development Documentation Index](docs/DEVELOPMENT/README.md) and its [Canonical Operating Context](docs/DEVELOPMENT/FRANKENSTEIN_ENGINE_OPERATING_CONTEXT.md). The index links the full development standard, current generation handover, baseline record and active sprint plan.

## Development and validation

- Run the complete Godot 4.8 regression workflow before accepting changes.
- Build a fresh Android APK for each generation; an earlier generation's APK never substitutes for the current build.
- Treat CI timing as a regression signal only. FPS, memory, thermals and visual quality require real-device testing.
- Keep simulation authority, persistent state and gameplay objects independent from decorative rendering and optional language-model providers.

## Protected boundaries

- Do not add a starter house, shelter, camp, settlement or starter equipment to a fresh world.
- Optional local inference must not be required for offline core behaviour.
- Intelligence can propose actions; the simulation validates and executes them.
- Preserve existing save data and identity/personality continuity.
- No merge, production signing, release, publication, deployment or owner-device installation without explicit approval.
