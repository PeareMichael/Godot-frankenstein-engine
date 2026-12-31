# Gen 18 — Local AI Runtime on Android (60-minute implementation sprint)

## Sprint objective

Implement as much of a replaceable, offline local-language-model capability as can be completed safely in 60 minutes, integrated with Frank's existing Gen17 cognitive foundation, and finish by producing a successfully validated Android APK.

This is an implementation sprint, not a research-only sprint. Research and compatibility checks are time-boxed and feed immediate implementation. The APK build is a required deliverable. A working on-device inference path is the primary stretch target, but it must not be falsely claimed if the Xperia L3's Android/API/ABI constraints prevent it.

## Starting point and protected baseline

- Build from the current Gen17 branch head used to create this branch.
- Gen16 remains the accepted baseline until the owner explicitly promotes another generation.
- Gen17 remains open, draft and unmerged; no owner acceptance is assumed.
- Preserve Frank's identity, GDScript cognitive core, memory, needs, survival, autonomy, world simulation and existing save migrations.
- The local model is an optional, replaceable reasoning/language provider. It must never become the authority for world facts or execute physical actions directly.
- Do not merge, release, publish, production-sign, install or deploy without explicit owner approval.

## Research findings and candidate assets

Evidence found before preparation:

1. [GDLlama / LlamaChat](https://github.com/m-bo-one/GDLlama): Godot 4 GDExtension using llama.cpp, worker-thread inference, chat-template rendering and streaming. Inspect licence, Android build path, ABI and API compatibility before reuse.
2. [Godot + LOOM / SmolLM2-135M Android demonstration](https://www.youtube.com/watch?v=4i2e1ciWu7c): precedent for a Godot APK calling a native C-ABI local model runtime. Performance is not established; treat as a technical lead, not proof for our device.
3. [LocalSLM](https://github.com/rushigulumkar/LocalSLM): working JNI/llama.cpp Android app with GGUF import, model management and offline inference. Its stated Android 10+ requirement excludes direct use on our Android 8.1 target unless compatibility can be changed.
4. [TinyMobileLLM](https://github.com/m4vic/TinyMobileLLM): small-model mobile benchmark project; use its measurements to narrow candidates, not to predict Xperia L3 performance.
5. [llama.cpp Android build documentation](https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md): current documented arm64 Android example targets API 28. This is a compatibility warning for our API 27 phone, not proof that all llama.cpp revisions/build configurations require API 28.
6. A reported offline 0.6B run on a 4 GB Galaxy A05s used roughly 673 MB model memory in a whole-app run. That newer device is not a proxy for Xperia L3.

## Target-device constraints

- Owner device: Sony Xperia L3, Android 8.1 / API 27, approximately 3 GB RAM, MediaTek Helio P22 / Cortex-A53 family.
- Confirm actual installed ABI(s), memory class, available RAM and free storage. Do not infer ABI from CPU capability.
- Godot 4.8 Compatibility renderer; Android ARMv7 and ARM64 export targets currently enabled.
- No assumption of GPU/NPU acceleration.
- Model weights must be separate from the APK; do not bundle hundreds of MB into the first APK.
- Inference must be optional and idle unless explicitly requested; no background continuous generation.

## Technical direction

### Architecture

Keep the existing `frank_cognitive_core.gd` as the source of truth. Add a small provider boundary (e.g. `local_ai_provider.gd` plus a no-model fallback) so the cognitive core can request language/reasoning assistance without knowing the runtime implementation.

The provider may receive only bounded, retrieved, provenance-labelled context. Its response is an untrusted proposal. Frank's existing core must validate facts against observed/experienced/taught knowledge, check capabilities and survival priorities, and decide whether any proposed action is permitted. The model must not directly mutate world state, inventory, needs, memory or goals.

### Runtime/model investigation order

1. Inspect GDLlama's Android support and its pinned llama.cpp / godot-cpp versions.
2. Check whether its native library can be built for the Xperia's actual ABI and API 27 without raising the app's minimum Android version.
3. Compare against the small SmolLM2-135M + LOOM/C-ABI precedent and a llama.cpp GGUF route.
4. Evaluate Qwen2.5-0.5B-Instruct Q4 GGUF only if measured memory and ABI/API compatibility justify it. Do not assume a 0.5B model fits simply because its file is under 500 MB.
5. If no native inference route can be integrated and built within the timebox, deliver a clean replaceable provider interface, a documented tested runtime decision, and a working APK without pretending inference works.

### Candidate first models

- SmolLM2-135M-Instruct: smallest first inference candidate, but verify model format/runtime support and licence.
- SmolLM2-360M-Instruct: compare only if memory permits.
- Qwen2.5-0.5B-Instruct Q4 GGUF: stronger candidate for a later measured test; likely too risky as an assumed default on this phone.
- Do not download or commit model weights to the repository or APK.

## 60-minute execution plan

| Time | Work | Evidence / output |
|---|---|---|
| 0–7 min | Inspect current project export settings, Gen17 provider call sites, Android workflow and target ABI/API constraints. | Confirmed project baseline, current export minimum, build route and integration seam. |
| 7–15 min | Inspect GDLlama, llama.cpp Android sample and LOOM lead; make a compatibility decision based on API 27 and actual ABI. | Recorded runtime choice and explicit reasons; no speculative dependency added. |
| 15–32 min | Implement provider boundary and the best viable native inference integration. Keep model path external/importable and inference off the main thread. | Compiling provider; graceful no-model/unavailable state; bounded prompt/context and output. |
| 32–42 min | Connect provider to Gen17 dialogue/cognitive flow behind explicit opt-in; add safety/grounding validation and tests. | Existing cognitive core remains authoritative; regression and provider tests. |
| 42–50 min | Add minimal model discovery/import/configuration only if the selected runtime is working; otherwise document the exact next integration step and keep model files external. | Model metadata/path/checksum handling or a clearly defined adapter contract. |
| 50–60 min | Run Godot import and regression tests; execute Android APK workflow; inspect artifact, version/code and signature verification. | Successful debug APK build and validation evidence, or a precisely documented blocker with the APK workflow result. |

## Required implementation deliverables

- Version 0.18.0 / Android version code 18 for the Gen18 APK.
- Optional model-provider abstraction integrated with Gen17 without replacing the cognitive core.
- Safe unavailable/no-model behaviour; no crashes or gameplay dependency on inference.
- If feasible: Android-compatible native runtime, external GGUF/model loading, asynchronous generation, cancellation and bounded resource settings.
- Tests for provider fallback, prompt grounding/context bounds, provider errors and preservation of existing Gen11–Gen17 regression behaviour.
- Updated sprint closeout with exact commit, workflow run, artifact ID, APK size, SHA-256 and signature verification.
- Explicit statement whether actual local inference was built and exercised, or only the provider foundation was delivered.

## APK acceptance gate

The sprint is not complete until the Android workflow has produced an APK and the artifact is checked for:
- version name 0.18.0 and version code 18;
- successful Godot import/export and existing regression tests;
- successful APK signature verification;
- correct Android ABI packaging for the intended owner device;
- no accidental model weights bundled into the APK;
- no production signing, release or installation.

A CI-built APK proves build/export integrity, not runtime performance or owner-device acceptance. The owner must still install and test on the Xperia L3.

## Timebox and fallback rules

- Research is capped at 15 minutes. Do not let research consume the implementation/build window.
- Prefer an existing maintained integration over writing a new inference engine.
- Do not upgrade the app's minimum Android API merely to make a dependency compile without an explicit compatibility decision.
- If native inference is blocked by API/ABI or memory constraints, preserve the provider interface and complete the APK. Report the blocker and best next route honestly.
- Do not compromise Gen17 memory migrations, survival logic, save compatibility or frame responsiveness to force an LLM into the build.

## Out of scope

- Gen20 Autonomous Tool Use & Practical Experimentation.
- Fine-tuning or training a model on the phone.
- Cloud inference or any network dependency for inference.
- Large models (1B+ as a target assumption), continuous background inference, or model weights embedded in APK.
- Production release/signing, merge, publication, deployment, installation or owner acceptance.

## Owner approval

This document and branch are preparation only. Implementation must not begin until the owner explicitly says **Start**.
