# Gen 18 Combo Sprint — Research & Preparation Closeout

**Sprint:** Gen18 Combo Sprint  
**Timebox:** 60 minutes  
**Status:** Research and preparation completed; implementation sprint not started.  
**Branch:** `feature/gen18-local-ai-runtime`  
**Baseline:** Gen16 remains the accepted baseline; Gen17 is not owner-accepted.

## Executive conclusion

The strongest currently identified route for a real Android 8.1-compatible local model is:

**Google LiteRT-LM Kotlin Android runtime + a Godot Android Plugin v2 bridge + the 143 MB SmolLM2-135M-Instruct LiteRT-LM model.**

Why this is the lead:
- The official LiteRT-LM Android AAR declares `minSdk 24`; the Xperia L3 is Android 8.1/API 27, so the OS API level is within the documented minimum.
- The model is already converted to the `.litertlm` format, is 143 MB, and declares Apache-2.0.
- The model stays outside the APK and is loaded from an absolute app-private file path.
- The official Android Kotlin API supports background engine initialization and streamed multi-turn conversations.
- Godot Android Plugin v2 officially supports Kotlin/Java libraries and requires the Gradle Android build path, giving a documented bridge from GDScript to the Android runtime.

**Critical unresolved gate:** LiteRT-LM's published Android native libraries appear to cover `arm64-v8a` and `x86_64`, not `armeabi-v7a`. The Xperia L3 CPU may be 64-bit capable, but the installed Android OS ABI has not been verified. Do not assume that a 64-bit-capable CPU means the installed OS exposes `arm64-v8a`.

**Second unresolved gate:** 3 GB total RAM is below the current local-inference runtimes' comfortable/recommended Android specifications. The 135M model is the smallest sensible first trial, not proof that sustained inference will be usable while the 3D simulation is running. Owner-device memory, latency and thermal tests are mandatory.

## Verified project baseline and integration seams

Inspected the current Gen18 branch:
- `project.godot`: Godot 4.8, Compatibility renderer, 60 FPS cap.
- `export_presets.cfg`: Android export currently enables `armeabi-v7a` and `arm64-v8a`; version is still 0.17.0/code 17; Gradle build is currently disabled; no explicit Gradle min SDK is set.
- `scripts/frank_cognitive_core.gd`: existing shared knowledge with provenance/confidence/status, bounded experiences, action outcomes, working context, dialogue follow-up context and save/restore.
- `scripts/autonomous_resident.gd`: owns Frank's survival, world observations, memory, dialogue and current synchronous `receive_player_message` path.
- `scripts/touch_hud.gd`: `_send_chat()` currently calls Frank synchronously and immediately appends the response. A real model must not block this UI path; the chat UI needs an asynchronous pending/streaming result path.
- `tests/gen17_cognitive_test.gd`: existing tests cover provenance, belief updates, unknown acknowledgement, follow-ups and persistence.
- `.github/workflows/godot-validation.yml`: validates Gen11–Gen17 but its push branch list does not yet include Gen18.
- `.github/workflows/gen17-android-apk.yml`: provides a reusable Godot 4.8/JDK17/Android SDK debug APK build pattern with signature verification and artifact upload. A dedicated Gen18 workflow is required.
- `export_presets.cfg` and the Android workflow must be updated to version 0.18.0/code 18 in the implementation sprint.

## Reusable technology research

### 1. Preferred lead — LiteRT-LM + Godot Android Plugin v2

- [LiteRT-LM Android guide](https://developers.google.com/edge/litert-lm/android)
- [Android Kotlin integration skill](https://developer.android.google.cn/agents/skills/device-ai/litert/litert-lm/skill)
- [Google LiteRT sample repository](https://github.com/google-ai-edge/litert-samples)
- [Godot Android Plugin v2 documentation](https://docs.godotengine.org/en/latest/tutorials/platform/android/android_plugin.html)
- [Godot Android Plugin Template](https://github.com/m4gr3d/Godot-Android-Plugin-Template)
- [SmolLM2-135M-Instruct LiteRT-LM model](https://huggingface.co/litert-community/SmolLM2-135M-Instruct)

Verified points:
- The official LiteRT-LM Android 0.20.0 guide states minSdk 24 and uses `com.google.ai.edge.litertlm:litertlm-android:0.20.0`.
- Engine initialization loads weights and can block for seconds; it must run off the main thread.
- One single-thread executor should own engine and conversation creation, streaming, cancellation and closing.
- The model file must remain outside the APK and be passed to the engine by absolute path.
- The `SmolLM2_135M_Instruct.litertlm` file is 143 MB; model card declares Apache-2.0. Pin the model repository revision rather than following mutable `main`.
- Godot Android Plugin v2 exposes Kotlin methods/signals to GDScript and requires the Gradle build process. Current project has Gradle export disabled, so the build template and plugin module are real preparation tasks, not a drop-in change.
- Available dependency evidence lists native `.so` files for `arm64-v8a` and `x86_64`; no ARMv7 native binary was found. Treat `armeabi-v7a` as unsupported until the exact AAR is inspected.

Decision: use LiteRT-LM as the first implementation route, subject to the actual phone ABI check and successful dependency/build proof. Start with CPU backend only; do not assume GPU/OpenCL or NPU acceleration on the Helio P22.

### 2. Alternative — NobodyWho Godot GDExtension

- [NobodyWho Godot documentation](https://docs.nobodywho.ai/godot/)
- [NobodyWho source repository](https://github.com/nobodywho-ooo/nobodywho)
- [Godot Asset Store entry](https://store.godotengine.org/asset/nobodywho/nobodywho/)

Strengths:
- Direct Godot GDExtension API, model download/cache and chat integration.
- Godot 4.6+ requirement is compatible with this Godot 4.8 project.
- Android arm64 library exists; armv7 Android is not supported.
- Avoids building our own llama.cpp wrapper.

Reasons not selected as the first route:
- Project documentation recommends Android Snapdragon 855 / 6 GB RAM or better; the Xperia L3 has 3 GB.
- General recommended specs state 8 GB RAM.
- The Godot Asset Store marks v13.0.0 unstable/experimental.
- License is EUPL 1.2, which needs explicit project distribution/licensing review before adoption.
- Model memory guidance is materially above the target device comfort level.

Keep as a fallback for a later arm64-capable device experiment only if licensing and memory tests pass.

### 3. llama.cpp, GDLlama and other Godot wrappers

- [llama.cpp Android build guide](https://github.com/ggml-org/llama.cpp/blob/master/docs/android.md)
- [GDLlama / LlamaChat](https://github.com/m-bo-one/GDLlama)
- [godot-local-llm](https://github.com/MhrnMhrn/godot-local-llm)
- [godot_llama](https://github.com/mgrigajtis/godot_llama)

Findings:
- Current llama.cpp Android documentation shows an arm64 build using Android API 28. This is a warning, not proof that every llama.cpp revision requires API 28.
- Android NDK documentation defines `ANDROID_PLATFORM` as the native library's minimum API and supports API-specific builds. An API 27 build may be possible, but must be compiled and tested; no compatibility claim is made yet.
- Current GDLlama README targets Godot 4.5+ and offers worker-thread generation, but its CMake presets currently list Windows and Linux only; its build files do not provide a ready Android preset.
- godot-local-llm documents desktop binaries only (macOS, Linux and Windows); no Android binary path is supplied.
- These are valuable source references, but adapting and packaging a full llama.cpp/GDExtension Android runtime is more risk than using the official Android LiteRT-LM AAR for the first Gen18 attempt.

### 4. LocalSLM and LOOM

- [LocalSLM](https://github.com/rushigulumkar/LocalSLM)
- [Godot + LOOM + SmolLM2 Android demonstration](https://www.youtube.com/watch?v=4i2e1ciWu7c)

LocalSLM demonstrates a useful JNI/llama.cpp architecture, model management and offline inference, but documents Android 10/API 29 as its minimum, so it cannot be used directly on API 27.

The LOOM demonstration shows a Godot APK calling a native C-ABI model runtime, but its own description says performance testing was still in progress and cites expected rather than verified throughput. It is a lead, not a dependable production dependency.

### 5. Model shortlist

| Model | Evidence | Decision |
|---|---|---|
| SmolLM2-135M-Instruct LiteRT-LM | 143 MB, Apache-2.0, preconverted Android LiteRT-LM file | **First device trial** |
| SmolLM2-135M-Instruct GGUF Q4_K_M | About 105 MB, Apache-2.0 base model, community quantisation | Backup only if a GGUF runtime is selected |
| Qwen2.5-0.5B-Instruct Q4 GGUF | About 429–491 MB; separate mobile benchmark reports about 852 MB RSS for Q5 on its test device | Too risky as initial model for 3 GB phone |
| MobileLLM-R1 140M/360M | Research-oriented; Hugging Face final checkpoint license is fair-noncommercial-research and model card says not general-purpose chat | Exclude from product path |

The LiteRT community's 135M model has an available `.litertlm` file at a pinned repository revision: `749fc23bc8d7ef89db031d075004289c88f41c2f`. It is 143 MB. The implementation should pin this revision, download the model separately, validate expected file size and verify a trusted SHA-256 before loading. Do not invent a checksum; retrieve/record it from a trusted model-file source during implementation.

A separate LiteRT benchmark for a 135M dynamic-int8 model on a Samsung S24 Ultra reports 159 MB model size and 579 MB peak RSS. This is a different device and model/runtime measurement; use it as a memory warning only, never as an Xperia L3 performance prediction.

## Recommended architecture

Keep the existing Gen17 cognitive core as the authority. Add an interchangeable language/reasoning provider boundary, with LiteRT-LM as the first optional implementation and deterministic GDScript fallback always available.

The Kotlin plugin should expose a small API to GDScript:
- inspect runtime/model availability;
- download or import the separately stored model;
- asynchronously load/unload it;
- submit a bounded prompt;
- stream response chunks and signal completion/error/cancellation;
- report model/runtime status and memory-related failures.

The Kotlin side must use a single background executor for engine/conversation lifecycle and inference. No inference, model loading, downloading or file hashing on Godot's main thread.

The GDScript cognitive core should build the prompt from bounded, relevant and provenance-labelled context only:
- current dialogue and relevant follow-up context;
- relevant observed/experienced/taught facts;
- relevant memories and Frank's current condition where appropriate;
- explicit unknowns and uncertainty.

Keep existing deterministic commands such as item giving and teaching outside the LLM path. Use the model for open-ended conversation and natural-language understanding/reasoning proposals. Treat every model output as untrusted text; do not let it directly change memory, goals, inventory, survival state, world state or execute tools. Validate any fact against Frank's known evidence; ask a clarifying question or acknowledge uncertainty when not grounded. Gen20 tool use remains out of scope.

The touch chat currently expects a synchronous string. Change it to show a pending state and accept streamed/completed replies asynchronously. If the runtime is absent, model not downloaded, load fails or inference is cancelled, return to the existing deterministic response path without affecting simulation.

## Owner-device preflight required before native integration

On the Xperia L3, confirm:
1. Installed Android ABIs: run `adb shell getprop ro.product.cpu.abilist` (also record `ro.product.cpu.abi`).
2. Android API level and device model.
3. Memory class / large memory class and available RAM under the game, ideally with `adb shell dumpsys meminfo` while the game is running.
4. Free internal storage for the 143 MB model plus temporary download/cache space.

If `arm64-v8a` is not in the installed ABI list, the preferred LiteRT-LM route is blocked on this OS image. Do not raise the minimum Android version or silently remove ARMv7 compatibility to force it. Deliver the safe provider/fallback APK and report the hardware gate.

If arm64 is available, test with the smallest model, CPU backend, short context, bounded output and conservative thread count. Measure cold load, peak memory, time-to-first-token, tokens/sec, thermal behaviour and whether the world remains responsive. The 3 GB total RAM remains a significant risk.

## Implementation Sprint 2 — 60-minute schedule

| Time | Work | Required result |
|---|---|---|
| 0–8 min | Confirm phone ABI gate; add Godot Android build template; enable Gradle export; create minimal Kotlin plugin v2 module and pin LiteRT-LM dependency. | Plugin resolves and Gradle build starts; if ABI gate fails, switch immediately to fallback-only path. |
| 8–20 min | Implement Kotlin adapter lifecycle: model file availability/import or pinned download, async initialization, single-thread engine/conversation ownership, streaming, cancellation and close. | Plugin API callable from GDScript; errors and unavailable state are explicit. |
| 20–32 min | Implement GDScript provider contract/fallback and connect it to Frank's cognitive core and touch chat asynchronously. | Model assists open-ended conversation/understanding; no direct world mutation or tool execution. |
| 32–40 min | Add provider/fallback, bounded-context/provenance, error/cancellation and save/regression tests. | Tests pass; Gen11–Gen17 behaviours and save migrations preserved. |
| 40–60 min | Run Godot 4.8 validation, Android Gradle export, inspect APK version/ABIs, verify signature, hash and upload artifact. | Successfully built Gen18 debug APK 0.18.0/code18 with no model weights bundled. |

The schedule is deliberately aggressive. If the native bridge or ABI gate consumes too much time, preserve the provider interface and fallback and still prioritise the APK build. Do not sacrifice the final build/validation window.

## Implementation acceptance checklist

- [ ] Gen18 APK version name 0.18.0 and version code 18.
- [ ] Android APK workflow completes and artifact is uploaded.
- [ ] APK archive valid and debug signature verified.
- [ ] Correct native ABI(s) included for the owner phone; no unsupported ABI assumed.
- [ ] Model weights are not bundled in the APK or committed to Git.
- [ ] Model can be separately downloaded/imported, validated and stored outside APK.
- [ ] Inference and model lifecycle run off the main thread.
- [ ] Existing deterministic dialogue, item transfer, teaching, survival, autonomy, saves and Gen11–Gen17 regression tests remain valid.
- [ ] No-model/unavailable/error path works.
- [ ] Actual inference is clearly labelled as built and exercised only if it was genuinely run; CI build success alone is not device acceptance.
- [ ] Owner tests on Xperia L3 before any baseline promotion.

## Combo Sprint decision summary

**Proceed with:** LiteRT-LM Kotlin API + Godot Android Plugin v2 + 143 MB SmolLM2-135M-Instruct model, conditional on arm64 ABI verification and memory testing.

**Do not start with:** Qwen2.5-0.5B, a custom llama.cpp Android port, LocalSLM, or the experimental NobodyWho dependency as the default.

**Owner action needed before native inference:** confirm the installed Xperia L3 ABI list. If possible, supply the output of `adb shell getprop ro.product.cpu.abilist`.

## Protected boundaries

- This Combo Sprint changes planning and research documentation only.
- No Gen18 feature implementation has started.
- No APK has been built for Gen18.
- No model weights have been downloaded into the repository or APK.
- No merge, production signing, release, publication, deployment, installation or owner acceptance.
- Implementation Sprint 2 requires a separate explicit owner **Start** approval.
