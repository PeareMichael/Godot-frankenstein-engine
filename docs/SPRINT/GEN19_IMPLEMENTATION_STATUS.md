# Gen 19 Implementation Status

**Sprint:** Gen 19 — Integrated Local AI, Extensible Environment & Resource-Only Starting World  
**Started:** 2026-12-31, explicitly started by the owner  
**Branch:** feature/gen19-integrated-local-ai-new-world  
**PR:** [#24 — Gen 19 Combo Sprint: Integrated Local AI & Resource-Only Starting World](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/24)  
**PR state:** Draft, open, unmerged  
**Accepted baseline:** Gen16 remains accepted; no baseline promotion  
**Current implementation progress:** 66 / 100 evidence-weighted points

**Progress: 66%** — █████████████░░░░░░░

This is implementation progress, not the separate 100/100 preparation score from the Combo Sprint. It does not represent completion or owner-device acceptance.

## Current outcome

The resource-only starting world and its interaction foundations are implemented. The Android plugin AAR compiles, the model is pinned and verified inside the AAR, and the LiteRT-LM native ABI inventory has been inspected. The full Godot regression suite passed on the implementation revision.

The new Gen19 Android APK export and actual local inference validation are still running. No final APK artifact, successful model inference result, Xperia L3 installation or owner acceptance is claimed yet.

## Evidence-weighted progress

| Workstream | Points earned | Weight | Evidence / remaining work |
|---|---:|---:|---|
| Resource-only world and gameplay regression | 20 | 20 | Implemented; Gen19 world, player interaction, Frank survival/material experimentation and older regression suites passed |
| Extensible architecture boundaries | 11 | 15 | Existing world/resource, Frank, survival, interaction, cognition/memory, provider and persistence boundaries retained; further world-bootstrap separation remains |
| Android plugin/runtime foundation | 16 | 20 | Godot 4.8 plugin AAR compiles; Gradle/Kotlin pins resolve; ABI inventory inspected; actual inference test pending |
| Bundled model and extraction lifecycle | 12 | 15 | Pinned model included in AAR; private-storage extraction, digest/size checks, storage preflight, progress state, atomic completion and retry/error handling implemented; runtime test pending |
| Real local model inference | 0 | 15 | Android emulator test is running; no successful inference evidence yet |
| New APK, package verification and artifact | 7 | 15 | Gradle export workflow prepared; first export reported build complete but Godot returned a shutdown error; workflow now verifies the output and is rerunning |

**Total: 66 / 100**

## Model and runtime evidence

### Pinned model

- Model: litert-community/SmolLM2-135M-Instruct
- Repository revision: 749fc23bc8d7ef89db031d075004289c88f41c2f
- File: SmolLM2_135M_Instruct.litertlm
- Exact size: **142,819,328 bytes**
- SHA-256: **ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37**
- Verified asset entry in the plugin AAR: assets/models/SmolLM2_135M_Instruct.litertlm
- Plugin AAR size: **121,856,193 bytes**
- The model is fetched and checksum-verified by CI; it is not committed to Git history.

### Android plugin

- Godot Android Plugin v2, Godot library 4.8.0 stable.
- Java 17.
- Gradle 8.14.3.
- Android Gradle Plugin 8.13.2.
- Kotlin 2.4.0, selected to consume LiteRT-LM 0.20.1 metadata.
- LiteRT-LM 0.20.1 and coroutines 1.10.2 are declared as host runtime dependencies by the export plugin.
- The plugin AAR uses compile-only dependencies so it does not embed duplicate Godot/LiteRT native libraries.
- The plugin AAR contains the bundled model asset and Kotlin bridge. The Godot host app supplies the Godot engine and resolved LiteRT runtime dependencies.

### Native ABI inventory

Resolved dependency AARs show:

| Library | ARM64 | ARMv7 | x86_64 |
|---|---:|---:|---:|
| liblitertlm_jni.so | Yes | **No** | Yes |
| liblitert_jni.so | Yes | Yes | Yes |
| libLiteRt.so | Yes | Yes | Yes |
| libLiteRtClGlAccelerator.so | Yes | Yes | Yes |

The LiteRT-LM JNI bridge itself has no armeabi-v7a binary. Keep this limitation explicit and retain deterministic fallback for unsupported ABIs. The Xperia L3 I3312's actual ABI has not yet been queried from the handset, so do not claim device ABI acceptance from catalogue assumptions.

### First-launch model lifecycle

Implemented in the Kotlin plugin:
- Read the bundled asset and copy it into app-private storage.
- Check available storage before copying.
- Report preparation status and byte progress.
- Verify expected file size and pinned SHA-256.
- Write to a temporary file and atomically rename only after verification.
- Retry after recoverable errors; do not expose partial files to inference.
- Initialize LiteRT-LM with an absolute private-storage model path.
- Provide asynchronous generation, cancellation, status and error accessors.

The actual lifecycle and generated response still require a successful Android instrumentation inference run. Google currently recommends delivering .litertlm models outside the APK; bundling is intentionally an experimental route to satisfy the owner's single-APK requirement. The successful AAR asset check does not by itself prove the final APK or runtime.

## World and Frank implementation

### Resource-only new start

- Removed the prebuilt central base camp and its shelter, campfire, bedroll, seats, storage, paths and starter equipment/supplies from the new-world bootstrap.
- Preserved the natural island/terrain, vegetation, water, player entry and Frank.
- Added a dedicated natural resource field with **18** physical natural resources distributed through the environment.
- Kept one small raw wood-and-stone natural cluster available for Frank's first material experiments; this is raw natural material, not starter equipment.
- No fishing rod or crafted starter tool is granted.
- Natural resource bodies are grabbable and expose the shared observation/interaction contract. Player colliders are forgiving enough for mobile pickup.
- Frank can perceive natural resources and use his existing carry/material experimentation path.
- Ground-rest fallback is retained instead of giving Frank a bedroll or home.

### Preserved architecture and behaviour

- Environment/bootstrap: scripts/main.gd
- Natural resource placement: scripts/natural_resource_field.gd
- Natural resource entity/interaction: scripts/natural_resource.gd
- Frank and autonomous behaviour: scripts/autonomous_resident.gd
- Grounded cognition and memory: scripts/frank_cognitive_core.gd
- Language provider and deterministic fallback: scripts/frank_litert_language_provider.gd and the existing fallback provider
- Interaction contracts: scripts/survival_interactable.gd
- Persistence: scripts/world_state_manager.gd

Model output remains untrusted dialogue. Existing cognition, knowledge provenance, survival state and world-action validation remain authoritative.

## Test and build evidence

### Godot regression

**Passed:** [Godot 4.8 validation run 53031261083](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53031261083)

Passed:
- Main scene smoke test.
- Player, world and interaction checks.
- Gen16 survival and material experimentation.
- Gen17 cognitive foundation.
- Gen18 grounded provider context.
- Gen18 fallback/chat adapter.
- Gen19 resource-only starting world.

The validation suite was rerun after the shared natural-resource interaction contract was added; see the current workflow run list for the latest run.

### Plugin AAR and ABI evidence

**Passed:** [Plugin AAR/ABI workflow run 53030819765](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53030819765)

- AAR built successfully.
- Model asset exists inside the AAR.
- AAR model hash matches the pinned SHA-256.
- Resolved LiteRT-LM AAR native ABI inventory recorded.
- Plugin AAR no longer embeds Godot/LiteRT runtime native libraries; host dependencies supply them.

### Android APK

**In progress:** [Gen19 Android APK workflow run 53031865201](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53031865201)

- Model fetch and checksum verification passed.
- Plugin AAR build passed.
- Godot 4.8 editor and Android export templates downloaded.
- Godot import and Android plugin loading passed.
- APK Gradle export and final package verification are being rerun.
- An earlier export logged “Build complete” and produced the APK, but Godot returned a non-zero exit during headless ADB shutdown. The workflow now accepts that exit only when the export log explicitly contains “Build complete” and the APK exists, then independently verifies package contents, model hash, native libraries, package version and signature.
- Expected APK version: **0.19.0**, version code **20**.
- CI debug signing only; not a production release.

### Real local inference

**In progress:** [Gen19 Local AI Inference workflow run 53030819745](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53030819745)

- Linux-hosted emulator attempt failed before running tests because the hosted runner lacked hardware acceleration.
- The inference test was moved to an Intel macOS runner using an x86_64 Android 35 image, which matches an available LiteRT-LM JNI ABI.
- Plugin and instrumentation APK build passed.
- The emulator/inference step has not yet returned a successful result. Do not claim real inference works until the test passes.

## Current blockers and remaining acceptance

1. Complete the new APK Gradle export.
2. Verify the APK contains the exact model asset and SHA-256, LiteRT-LM JNI/runtime libraries for supported ABI, correct package/version, and a valid CI debug signature.
3. Complete a real local inference response on the Android emulator. If the hosted emulator cannot run reliably, report the infrastructure limitation and do not substitute a compile-only result.
4. Measure the final APK size and installed/extraction footprint.
5. Only after the APK and inference gates pass, ask for separate approval before any Xperia L3 installation. The handset's ABI and runtime performance remain unverified.
6. Preserve Gen16 as accepted baseline until the owner explicitly promotes Gen19.
7. PR #24 remains draft and unmerged. No merge, production signing, release, publication, deployment or installation has been performed.

## Approval and safety boundaries

- No owner-device installation or test has been performed.
- No production signing identity has been changed.
- No merge, release, publication or deployment has been performed.
- CI debug artifacts are experimental and not a production release.
- Do not promote the baseline without explicit owner approval.

## Next execution

Continue the active workflows until the APK is independently verified and actual local inference is demonstrated. Then update this status with exact artifact IDs, run URLs, APK byte size, SHA-256, model entry/hash and inference result. Do not mark Gen19 complete while either delivery gate remains open.
