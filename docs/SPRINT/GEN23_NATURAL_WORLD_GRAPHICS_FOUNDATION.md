# Gen 23 — Natural World Graphics Foundation
**Sprint:** 70-minute Advanced Combo Sprint  
**Branch:** `feature/gen23-natural-world-graphics-foundation`  
**Parent:** Gen22 development branch; Gen16 remains the accepted baseline.  
**Status:** In progress.

## Mission
Replace the simple geometric presentation with a richer natural environment while establishing a graphics foundation that can scale into future terrain, vegetation, weather, ecosystems, structures and character presentation. Preserve the existing simulation and all established gameplay.

## Workstreams
1. **Graphics foundation:** reusable presentation components, deterministic environmental placement, material/lighting consistency and mobile-conscious instancing.
2. **Natural-world upgrade:** richer terrain surface, ground cover, vegetation and natural environmental detail. Do not add a starter camp, shelter, settlement or equipment to the resource-only starting world.
3. **Performance:** inspect draw calls/object counts, mesh and collision costs, shadows, memory, startup time and mobile rendering constraints. Prefer MultiMesh batching for repeated decorative geometry; keep interactive resources individually addressable.
4. **Regression and delivery:** preserve player movement/interactions, natural-resource discovery, survival, Frank's cognition/memory/learning/dialogue, world persistence and existing regression tests. Build a fresh Android debug APK and verify artifact integrity.

## Time allocation
| Minutes | Focus |
|---:|---|
| 0–10 | Audit current renderer, scene generation, project renderer settings, performance instrumentation and tests |
| 10–30 | Modular graphics foundation and deterministic batched environmental detail |
| 30–45 | Integrate richer natural-world presentation without altering simulation semantics |
| 45–55 | Profile and optimise rendering/startup/memory costs |
| 55–60 | Gameplay and regression integration |
| 60–70 | Deep review, CI validation, fresh APK export/artifact verification and closeout |

## Acceptance evidence
- Clearly improved natural-world presentation beyond the existing flat vertex-colour terrain and primitive foliage.
- Reusable, documented graphics component(s) with deterministic placement and mobile-aware batching.
- No change to natural-only starting-world rules or interactive resource identity/behaviour.
- Existing gameplay and cognitive systems remain operational; full available Godot regression suite passes.
- Fresh Gen23 Android APK exported, signature/content checks pass, artifact uploaded and checksum recorded.
- Performance observations recorded honestly; no device FPS or thermal claims without device measurements.

## Boundaries
No merge, production signing, release, publication, deployment or owner-device installation. Keep Gen16 as accepted baseline. Do not remove or weaken tests to obtain a green result. CI export does not imply physical-device acceptance.
