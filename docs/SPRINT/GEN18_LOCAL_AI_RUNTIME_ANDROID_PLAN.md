# Gen 18 — Implementation Sprint 2: Offline Local AI Runtime

**Duration:** 60 minutes  
**Prerequisite:** Gen18 Combo Sprint completed and reviewed.  
**Status:** Prepared only. This implementation sprint has not started.  
**Required deliverable:** Successfully built Gen18 Android debug APK, version 0.18.0 / code 18.

## Objective

Implement the strongest practical, replaceable offline local language/reasoning capability for Frank, connected to the Gen17 cognitive foundation, and successfully build the Gen18 APK before the end of the hour.

The first runtime route is **Google LiteRT-LM Kotlin Android API through a Godot Android Plugin v2 bridge**, subject to the owner-device ABI gate. The first model candidate is **SmolLM2-135M-Instruct LiteRT-LM**, a 143 MB Apache-2.0 model stored separately from the APK.

This is a distinct implementation sprint. It is not the Combo Sprint. The Combo Sprint research and evidence are recorded in:
- [Gen18 Combo Sprint Plan](GEN18_COMBO_SPRINT_PLAN.md)
- [Gen18 Combo Sprint Closeout](GEN18_COMBO_SPRINT_CLOSEOUT.md)

## Protected baseline and boundaries

- Build from the current Gen18 branch head, based on the Gen17 branch.
- Gen16 remains the accepted baseline until explicit owner promotion; Gen17 owner acceptance is not assumed.
- Preserve Frank's identity, existing GDScript cognitive core, knowledge/provenance, memory, needs, survival, autonomy, world simulation and all save migrations.
- The local model is an optional, replaceable assistant to Frank's cognitive system. It is not the source of truth.
- No cloud inference. No model weights in Git or the APK.
- No Gen20 tool execution or autonomous physical action implementation.
- No merge, production signing, release, publication, deployment, installation or owner acceptance without separate explicit approval.

## Technical decision from the Combo Sprint

### Preferred route

- [LiteRT-LM Android guide](https://developers.google.com/edge/litert-lm/android)
- [LiteRT-LM Kotlin integration guide](https://developer.android.google.cn/agents/skills/device-ai/litert/litert-lm/skill)
- [Godot Android Plugin v2 guide](https://docs.godotengine.org/en/latest/tutorials/platform/android/android_plugin.html)
- [Godot Android Plugin Template](https://github.com/m4gr3d/Godot-Android-Plugin-Template)
- [SmolLM2-135M-Instruct LiteRT-LM model](https://huggingface.co/litert-community/SmolLM2-135M-Instruct)

The documented LiteRT-LM 0.20.0 Android AAR minimum SDK is 24, compatible with Android 8.1/API27. The model file is 143 MB and declares Apache-2.0. Pin the model to repository revision `749fc23bc8d7ef89db031d075004289c88f41c2f`, not mutable `main`.

The current Android native-library evidence indicates `arm64-v8a` and `x86_64` support, with no verified `armeabi-v7a` binary. Before implementing native inference, obtain the actual owner-phone output of:

```sh
adb shell getprop ro.product.cpu.abilist
```

If `arm64-v8a` is absent, do not attempt to force the plugin onto ARMv7, do not raise the app minimum Android version, and do not remove existing ARMv7 compatibility to hide the problem. Switch to the provider/fallback APK path and report the ABI blocker.

The project currently has Gradle export disabled. Godot Android Plugin v2 requires the Gradle build process and the installed Godot Android build template. The implementation must enable and validate this route. Keep minSdk at 24 or lower only if the dependency and Godot export both validate; never raise it above API27 for this device.

### Model and device limits

- First trial: SmolLM2-135M-Instruct, 143 MB `.litertlm`.
- Model is downloaded/imported separately and stored in app-private storage; pass an absolute file path to LiteRT-LM.
- No model file is bundled into the APK.
- CPU backend first; no GPU/NPU assumption.
- 3 GB total device RAM is a serious risk. Use a short context, bounded output and conservative thread count. Measure real memory, load time, response latency, thermal behaviour and world responsiveness on the Xperia L3 before claiming it is usable.
- Do not default to Qwen2.5-0.5B or other larger models on this device without measured evidence.

## Architecture

Keep `scripts/frank_cognitive_core.gd` authoritative. Add a provider interface independent of LiteRT-LM, with a deterministic no-model fallback.

The model may assist:
- natural-language understanding of open-ended player messages;
- contextual conversation and follow-up handling;
- explanation and reasoning proposals grounded in Frank's retrieved knowledge and experiences;
- clarifying questions when the player's intent is ambiguous.

The model must not:
- become omniscient about unseen world state;
- directly write persistent knowledge or memory;
- change needs, survival state, goals, inventory or world objects;
- execute tools or physical actions;
- bypass deterministic item-transfer and teaching validation.

Supply only bounded, relevant, provenance-labelled context. Validate claims against observed, experienced or taught knowledge. Treat model output as untrusted text; acknowledge uncertainty or ask for clarification where grounding is insufficient.

The current `touch_hud.gd` chat path calls Frank synchronously. Add an asynchronous pending/streaming/completion/error path so model loading and inference never block the Godot main thread or freeze the UI. Existing deterministic commands such as `give` and `teach` should continue through their current validated routes.

## Implementation Sprint 2 schedule

| Time | Work | Required evidence/output |
|---|---|---|
| 0–8 min | Confirm owner ABI gate. Install/use Godot Android build template, enable Gradle export, create minimal Kotlin plugin v2 module, pin LiteRT-LM dependency. | ABI decision recorded; Gradle dependency resolves. If ABI fails, immediately switch to fallback-only path. |
| 8–20 min | Implement Kotlin bridge lifecycle: model availability/download or import, async engine initialization, single-thread engine/conversation ownership, streaming, cancellation and close. | Plugin methods/signals callable from GDScript; errors are explicit. |
| 20–32 min | Add GDScript provider contract and deterministic fallback; build bounded context from the cognitive core; connect asynchronous chat UI. | Model assists open-ended dialogue/understanding without changing world state. |
| 32–40 min | Add tests for fallback, context bounds/provenance, errors/cancellation, save compatibility and Gen11–Gen17 regressions. | All available validation tests pass. |
| 40–60 min | Run Godot validation, Gradle Android export, inspect APK version/ABI, verify signature and SHA-256, upload artifact. | Successfully built Gen18 APK artifact. |

This schedule is aggressive. If the ABI gate, Gradle plugin or native runtime blocks progress, preserve the provider interface and deterministic fallback, then prioritise the APK build. Do not consume the final build/validation window trying to force an unverified native dependency.

## Required deliverables

- Android version name 0.18.0 and version code 18.
- Dedicated Gen18 Android APK workflow based on the validated Gen17 workflow, with Gradle build support if LiteRT-LM is selected.
- Gen18 validation workflow/branch coverage for the new tests.
- Optional provider interface and no-model fallback.
- If ABI and build integration permit: LiteRT-LM Kotlin bridge with external model loading and asynchronous generation.
- Model weights kept outside APK and Git; download/import integrity checks.
- Tests for provider fallback, bounded/provenance-labelled prompt context, errors/cancellation and existing Gen11–Gen17 regressions.
- Successful debug APK export, signature verification, artifact ID, size, SHA-256 and exact workflow run.
- Honest statement whether local inference was only compiled, actually exercised in CI, or exercised on the Xperia L3. CI APK success does not prove owner-device performance.

## APK acceptance gate

The sprint is not complete until the Android workflow has produced an APK and the artifact is checked for:
- version name 0.18.0 and version code 18;
- successful Godot import/export and regression tests;
- successful APK signature verification;
- correct native ABI packaging for the owner phone;
- no model weights bundled into the APK;
- debug/test signing only, with no production signing or installation.

The owner must install and test the APK separately. Do not claim device acceptance from CI results.

## Fallback rules

1. If the phone lacks `arm64-v8a`, do not attempt to use arm64-only LiteRT-LM binaries. Deliver the provider/fallback foundation and APK, document that native inference is blocked by the installed ABI, and propose a separate ARMv7-compatible research path.
2. If Gradle/LiteRT-LM integration cannot be made to build promptly, do not spend the entire sprint porting llama.cpp. Keep the provider boundary and no-model behaviour, build the APK and record the exact blocker.
3. If model load or inference memory is excessive, unload cleanly and leave the model optional. Do not degrade survival/world simulation responsiveness.
4. Do not claim the 135M model provides advanced reasoning without a device benchmark and representative conversation tests.

## Out of scope

- Gen20 Autonomous Tool Use & Practical Experimentation.
- Fine-tuning or training on the Xperia L3.
- Cloud inference.
- Large model deployment or model weights embedded in the APK.
- Full model marketplace/model manager beyond the minimal first-model download/import path.
- Merge, production release/signing, publication, deployment, installation or owner acceptance.

## Owner approval

This plan is prepared only. Combo Sprint completion does not authorise implementation. Implementation Sprint 2 must not begin until the owner explicitly says **Start Gen18 implementation sprint**.
