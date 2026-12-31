# Gen 19 Combo Sprint — Integrated Local AI, Environment Foundation & Resource-Only Start

**Sprint type:** Combo Sprint (research, architecture inspection, feasibility, preparation only)  
**Target duration:** 60 minutes  
**Branch:** `feature/gen19-integrated-local-ai-new-world`  
**Starting commit:** `d49bd652e0efb0c457ec508ad7078af3e12bd567` (Gen 18B head)  
**Accepted baseline:** Gen16 remains accepted; this sprint does not promote a new baseline.  
**Status:** Combo Sprint preparation complete; Gen19 implementation sprint active. See [Gen19 Implementation Status](GEN19_IMPLEMENTATION_STATUS.md).  
**Implementation sprint:** explicitly started by the owner on 2026-12-31; progress is tracked in [Gen19 Implementation Status](GEN19_IMPLEMENTATION_STATUS.md).

## Objective

Prepare one integrated implementation sprint with three connected outcomes:

1. A self-contained Android APK containing the LiteRT-LM runtime and the model. No separate model download, manual installation, or user setup. If LiteRT-LM needs a filesystem path, the app automatically extracts/copies the bundled model into app-private storage on first launch, with progress, integrity checks, retry/error handling and sufficient-space checks.
2. A clean, extensible architecture boundary for environment/world, Frank's character/state, needs/survival, interaction, AI/decision-making, learning/memory and persistence. Keep working systems and behaviour; refactor progressively, not as an unrelated redesign.
3. A fresh Frank starting world containing natural resources only. No first house, shelter, camp, settlement, campfire, bedroll, storage, prebuilt tools/equipment or starter supplies. Frank must discover, gather and learn to use resources himself.

The implementation sprint must finish by producing a newly built, verifiable Gen19 Android APK. A previous generation's APK is not a Gen19 deliverable.

## Protected boundaries

- Preserve Gen16 as the accepted baseline.
- Reuse Gen18B's research, existing provider abstraction, deterministic fallback and validated build workflow where suitable.
- Preserve Frank's identity, cognition, memory, knowledge/provenance, survival behaviour, world interaction and save compatibility.
- Preserve the existing player controls and usable environment presentation unless a change is essential to the new starting world.
- Do not claim local inference, APK inclusion, extraction, compatibility or device operation without direct evidence.
- No merge, production signing, release, publication, deployment, installation or owner acceptance without separate explicit approval.
- Temporary CI debug signing only; do not change or replace production signing identity.

## Initial repository inspection

The Gen18B head contains:
- Godot 4.8 project using Compatibility renderer and Android 8.1 minimum target intent.
- Existing Android export preset currently has `gradle_build/use_gradle_build=false`.
- Android export currently includes both `armeabi-v7a` and `arm64-v8a`.
- Gen18B Android workflow builds a direct Godot APK using prebuilt export templates; it does not build a custom Gradle host.
- Existing scripts include `frank_cognitive_core.gd`, language-provider/fallback scripts, `autonomous_resident.gd`, `natural_resource.gd`, `natural_resource_field.gd`, `survival_interactable.gd` and `world_state_manager.gd`.
- `scripts/main.gd` is a large monolithic world bootstrap. It creates a `CentralBaseCamp`, shelter, campfire, bedroll, seats, storage, wood stack, paths, fishing starter equipment and other prearranged survival facilities. It also creates the player and first autonomous resident.
- The terrain, island, water, vegetation, natural resources and deterministic world generation can be retained while removing the starter camp and replacing it with resource-only placement.
- `natural_resource_field.gd` currently creates a few sticks and stones close to the camp; it needs to become a proper resource placement/system boundary rather than a camp-adjacent patch.

## Evidence-backed technical findings

### LiteRT-LM and the APK-bundled model

- LiteRT-LM's Kotlin API accepts an absolute model file path through `EngineConfig`.
- The candidate `litert-community/SmolLM2-135M-Instruct` is about 143 MB and was previously identified as Apache-2.0; pin the exact model revision and verify its SHA-256 before packaging.
- The Gen18B investigation did not verify the resolved AAR's native-library inventory or its packaging through a Godot Android Plugin v2 host.
- Google's current LiteRT-LM Android guidance recommends model delivery outside the APK and explicitly cautions against bundling a `.litertlm` file in assets. Google Play AI packs are a separate delivery mechanism and do not satisfy the owner's requirement that the model be contained in the APK.
- The owner requirement takes precedence for the intended design: investigate a bundled APK asset (or bundled Godot PCK resource) and a Kotlin-side copy into app-private files. This is a feasibility gate and must be tested, not assumed. If the documented API/packaging route cannot support it, record the exact blocker and do not silently switch to an external download.
- Extraction must be idempotent, asynchronous/off-main-thread, report byte progress, validate file length and pinned digest, use a temporary file plus atomic rename, handle interruption/retry, check free storage before copying, and never expose a half-written model to inference.
- The model may exist twice on-device (inside installed APK plus extracted private file). Measure the APK size, installed footprint and temporary/free-space requirements. Avoid a second copy if the runtime can safely consume a verified file path already present in app-private storage.
- Keep the model out of Git history. CI should fetch the exact pinned revision, verify the digest and embed it into the generated APK as part of the build.

### Godot Android integration

- Godot 4.8 documentation confirms Gradle builds are the route for adding Android/Kotlin SDK dependencies and customizing the Android template.
- Godot Android Plugin v2 requires the Gradle build process.
- The current export preset has Gradle disabled. A minimal Gradle host and v2 plugin are therefore prerequisites for the LiteRT-LM bridge.
- Pin compatible Godot Android library, Gradle plugin, Gradle wrapper, Kotlin and LiteRT-LM dependency versions. Avoid `latest.release`.
- The official Godot Android Plugin Template currently demonstrates a Kotlin v2 plugin with Java 17, Gradle wrapper 8.14.3, Android Gradle Plugin 8.13.2, Kotlin Android plugin 2.2.21, and a Godot Android library dependency pinned in the sample to 4.5.1. These are template reference values, not a ready-made Gen19 toolchain: update the Godot dependency to 4.8.0 stable and verify all pins against the 4.8 plugin API.
- The same template explicitly requires every remote Maven dependency to be declared in the export plugin's `_get_android_dependencies()` in addition to the plugin module Gradle dependencies. Omitting this causes export-time dependency resolution failures even if the AAR compiles locally.
- The LiteRT-LM 0.20.0 Android guide reports Kotlin 2.4.0 metadata and warns that Kotlin 2.2.x compilation fails; it recommends Kotlin 2.3 or newer. Therefore the template's Kotlin 2.2.21 pin is not compatible as-is. Select and test a Kotlin compiler/plugin version that can consume the exact LiteRT-LM AAR metadata, and record the resolved dependency graph.
- The template currently uses compileSdk 36 and minSdk 24. Keep minSdk at or below API 27; align compileSdk/Android SDK installation in CI with the selected pinned template.
- Inspect the actual resolved LiteRT-LM AAR (and transitive AAR/JAR dependencies) for `jni/arm64-v8a` and `jni/armeabi-v7a`; also inspect the packaged APK's `lib/` entries. Do not infer ABI coverage from the Android minSdk.
- The Xperia L3 is Android 8.1/API 27. The LiteRT-LM 0.20.0 Android guide identifies minSdk 24, which is OS-level compatibility only and does not prove ABI, RAM, performance or successful inference.
- Preserve both current app ABIs where possible. If the runtime has no ARMv7 native binary, make the limitation explicit and retain the deterministic fallback for unsupported devices. Do not raise minSdk above API 27 to make a dependency resolve.

### Model/device constraints

- The candidate model is approximately 143 MB before APK packaging.
- The Xperia L3 has approximately 3 GB total RAM; model load/inference latency, peak memory, thermal behaviour and impact on world simulation must be measured. Do not assume that a model which builds will run acceptably.
- User previously reported approximately 5.3 GB free storage on the temporary Xperia L3. Reconfirm before any owner-device install; no installation is authorised by this plan.
- CPU inference should be the first validated route. GPU/NPU support is optional and must not be assumed.

## Selected implementation approach (subject to proof)

1. Add a minimal Godot Android Plugin v2 Kotlin host and Gradle build, with pinned dependencies.
2. Resolve LiteRT-LM and inspect every relevant native ABI library before committing to the runtime route.
3. Bundle the pinned model into the APK through the host app's asset pipeline (or a verified equivalent that physically places the bytes inside the APK).
4. On first launch, plugin copies the asset to app-private storage with progress, checksum, free-space check, atomic completion and retryable errors.
5. Expose asynchronous initialization, response generation, cancellation, progress and error signals to GDScript. Never block the Godot main thread.
6. Keep the existing language-provider interface and deterministic fallback. Treat model output as untrusted proposals; existing cognition, memory, knowledge provenance and world-action validation remain authoritative.
7. Refactor world startup into replaceable modules while retaining current terrain, natural visual environment, player controls and working interaction contracts.
8. Generate a new starting configuration with Frank and natural resources only. Remove all starter camp/building/equipment objects and any player/Frank inventory grants that amount to starter equipment. Ensure the player can still enter and interact without creating a prebuilt human settlement.
9. Build and verify a new Gen19 APK. Test startup and local inference in CI/device where feasible; owner-device installation remains a separate approval.

## Architecture target

Keep responsibilities behind narrow interfaces:
- World bootstrap and environment generation.
- Terrain, water, weather/lighting and natural environment.
- Resource definitions, placement, discovery, gathering and persistence.
- Frank character, identity and current state.
- Needs and survival.
- Perception and interaction.
- Decision-making and AI provider.
- Learning, knowledge and memory.
- Save/load and schema migration.
- Android runtime/model lifecycle adapter.

Do not implement every future mechanic. The goal is clear ownership and replaceable seams while retaining existing working systems.

## Resource-only starting world acceptance

- [ ] Frank spawns into a fresh, deterministic natural environment.
- [ ] No house, shelter, camp, settlement, campfire, bedroll, storage, seats, paths to a base, starter tool or starter supply is pre-placed.
- [ ] No fishing rod or equivalent starter equipment is granted automatically.
- [ ] Natural resources are present and identifiable as world resources, with interaction/discovery support where already implemented.
- [ ] Resources are distributed naturally, not all clustered around a removed camp.
- [ ] Terrain, vegetation, water, lighting and performance remain coherent on the Compatibility renderer.
- [ ] The player can enter the world and interact with Frank/resources without a prebuilt home.
- [ ] Existing save data is not corrupted; new-world creation and old-save migration behaviour are explicit and tested.

## 60-minute Combo Sprint schedule (100 evidence points)

| Window | Work | Weight | Evidence |
|---|---|---:|---|
| 0–10 min | Inspect repository, baseline, Android export, workflows, existing world and cognitive/provider code | 15 | Branch/base verified; current camp and starter-item sources identified |
| 10–25 min | Research LiteRT-LM, Godot plugin v2, Gradle, APK asset delivery, model licensing/revision and ABI contents | 25 | Source-backed compatibility matrix; unresolved gates stated |
| 25–35 min | Design bundled-model lifecycle, storage/size handling, async bridge and fallback | 20 | Integration design, dependency pins to verify, model checksum gate |
| 35–45 min | Design world/Frank architecture seams and resource-only starting configuration | 20 | Module boundaries, exact camp/equipment removals, resource placement and save strategy |
| 45–55 min | Prepare implementation order, CI/build changes, tests and device validation | 15 | Ordered implementation checklist and verification commands |
| 55–60 min | Closeout, risk review and implementation readiness decision | 5 | Combo closeout and explicit remaining gates |

Progress is evidence-weighted. Do not award points for plans alone when the schedule requires a verified fact or artifact.

## Implementation sprint (started 2026-12-31)

The owner explicitly started implementation. Current execution sequence (with evidence and remaining gates in the status document):
1. 0–12 min: Gradle host, plugin v2 skeleton, pinned dependency resolution and AAR ABI inventory.
2. 12–25 min: bundled model asset, automated extraction/checksum/progress/error lifecycle.
3. 25–35 min: asynchronous GDScript provider bridge and deterministic fallback regression.
4. 35–47 min: modular world bootstrap and resource-only starting world; preserve player/Frank interactions.
5. 47–60 min: regression tests, Godot 4.8 import/export, APK build, package inspection, signature verification, SHA-256 and artifact upload.

This is intentionally aggressive. If runtime packaging blocks, preserve the working provider/fallback and resource-only world work, record the blocker, and continue only with verified work. Do not declare the self-contained local-AI objective complete unless the APK demonstrably contains the model and a real response is generated from it.

## Required implementation-sprint APK evidence

- New Gen19 APK, proposed version name `0.19.0`, version code `20`.
- Model bytes demonstrably present inside APK (inspect ZIP contents and record exact entry/size/hash).
- Runtime/plugin and required native libraries present for supported ABI(s).
- Model extraction completes automatically on first launch and validates the pinned hash.
- Real local inference response generated, not merely provider initialisation.
- APK size, installed storage and extraction-space requirements recorded.
- APK signature verification and SHA-256 recorded.
- CI artifact ID and workflow run URL recorded.
- Device installation/inference on Xperia L3 only after owner approval; CI success is not owner-device acceptance.

## Risks and fallback decisions

| Risk | Response |
|---|---|
| Google guidance discourages model-in-APK packaging | Treat asset embedding as an explicit experimental feasibility gate; no external-download substitution |
| LiteRT-LM AAR lacks ARMv7 | Keep ARMv7 app compatibility/fallback where possible; identify supported runtime ABI precisely |
| Gradle/Kotlin version conflict | Pin a compatible toolchain and use the smallest working plugin host |
| APK and installed footprint too large | Measure actual bytes and free-space needs; no assumptions; stop before device install if unsafe |
| Xperia L3 RAM/performance inadequate | Keep runtime optional and deterministic fallback; report measured limitation |
| Model copy interrupted or storage full | Progress, free-space preflight, temporary file, digest check, atomic rename, retry/error UI |
| World refactor breaks existing gameplay/save state | Small staged changes, existing regression suite, migration tests, preserve interaction contracts |
| Old save contains camp state | New-start configuration is clean; migration must be explicit and must not silently delete user-owned world changes |

## Research references

- [Godot 4.8 Gradle builds for Android](https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html)
- [Godot Android Plugin v2](https://docs.godotengine.org/en/stable/tutorials/platform/android/android_plugin.html)
- [Godot 4.8 Android export](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html)
- [LiteRT-LM Kotlin API getting started](https://github.com/google-ai-edge/LiteRT-LM/blob/main/docs/api/kotlin/getting_started.md)
- [Google Android LiteRT-LM integration guide](https://developer.android.google.cn/agents/skills/device-ai/litert/litert-lm/skill)
- [Candidate model](https://huggingface.co/litert-community/SmolLM2-135M-Instruct)
- [Godot Android Plugin Template](https://github.com/m4gr3d/Godot-Android-Plugin-Template)
- [Gen18B native runtime spike](GEN18B_NATIVE_RUNTIME_SPIKE.md)

## Sprint result

This Combo Sprint is complete only when the evidence-backed research, architecture inspection, feasibility decisions, implementation schedule and risk/fallback plan are recorded. It does not itself implement the runtime, refactor the world or build a Gen19 APK. The Combo Sprint itself remained preparation-only. The separately started implementation sprint is active and tracked in [Gen19 Implementation Status](GEN19_IMPLEMENTATION_STATUS.md).
