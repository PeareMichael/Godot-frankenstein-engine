# Gen 18B — Native Local AI Runtime Spike

**Sprint target:** 30 minutes  
**Branch:** `feature/gen18b-litertlm-runtime-spike`  
**Starting point:** Gen18 head `c1d18f9c82aca26f6f0f35b5245415e6e9c06cdb`  
**Status:** Compatibility investigation complete; native runtime integration remains gated; sprint APK build required and will be tracked separately.

## Verified compatibility findings

### Target device

Sony's official Xperia L3 specification lists:
- MediaTek MT6762 processor;
- 3 GB RAM;
- Android Oreo as its shipped operating system.

The owner's device is the Xperia L3 I3312 on Android 8.1.0 (API 27). The Android API level is above LiteRT-LM's documented Android minimum (API 24). This establishes OS-level eligibility only; it does **not** establish runtime performance or native ABI compatibility.

Sony specification: https://www.sony.co.uk/electronics/support/mobile-phones-tablets-mobile-phones/xperia-l3/specifications

### Runtime

Google's LiteRT-LM Kotlin guide documents the Android artifact:
`com.google.ai.edge.litertlm:litertlm-android`

Google's current Android sample guide identifies LiteRT-LM 0.20.0 and declares minSdk 24. The official Kotlin getting-started guide also documents that newer releases (0.17.x/0.18.x) carry Kotlin 2.4 metadata and therefore require a Kotlin 2.3+ compiler. The exact dependency version must be pinned and checked against the Android Gradle Plugin/Kotlin versions in the eventual Godot Android plugin host.

References:
- https://github.com/google-ai-edge/LiteRT-LM/blob/main/docs/api/kotlin/getting_started.md
- https://developer.android.google.cn/agents/skills/device-ai/litert/litert-lm/skill

### Candidate model

The proposed `litert-community/SmolLM2-135M-Instruct` repository contains a single 143 MB `.litertlm` model and declares Apache-2.0 licensing. Its model card explicitly identifies it as a LiteRT-LM-ready model for Android.

Model: https://huggingface.co/litert-community/SmolLM2-135M-Instruct

The model must be downloaded separately to app-private storage and passed to `EngineConfig` by absolute path. It must not be bundled in the APK. Model availability and format do not prove that it will fit or run acceptably on the Xperia L3.

## Compatibility gate — still open

The Xperia L3's installed ABI has not been read from the owner's actual device. The SoC name alone is not sufficient evidence of the installed Android userspace ABI. In particular, do not infer `arm64-v8a` or `armeabi-v7a` from the processor marketing name.

The published LiteRT-LM Android documentation reviewed in this spike establishes minSdk/API compatibility but does not, by itself, prove that the selected AAR contains the native libraries required for both ABIs used by this project's APK preset. Do not add the dependency until the resolved AAR's ABI contents and the Godot Android plugin packaging path have been checked.

## Integration decision

Do **not** force a speculative LiteRT-LM dependency into the current APK. The current project exports Godot's Android preset directly (Gradle build integration is disabled in `export_presets.cfg`). A real Kotlin runtime requires a correctly packaged Godot Android plugin/Gradle host, pinned dependency versions, native ABI inspection, model lifecycle and download/storage handling, and asynchronous calls across the Godot boundary.

The next implementation step is a minimal Godot Android plugin v2 host that:
1. exposes runtime availability and supported ABI information to GDScript;
2. accepts an app-private model path and prompt/context;
3. initializes LiteRT-LM off the main thread;
4. streams or returns a response asynchronously;
5. supports cancellation and explicit errors;
6. leaves the Gen18 deterministic fallback operational whenever the model/runtime is absent or fails.

Only after the plugin AAR/native libraries are inspected for `armeabi-v7a` and `arm64-v8a`, and the Android Gradle/Kotlin toolchain is pinned, should the LiteRT-LM dependency be introduced.

## Sprint acceptance evidence

- [ ] New Gen18B Android APK built from this branch head.
- [ ] Godot 4.8 regression validation passed.
- [ ] APK signature and artifact integrity verified.
- [ ] Native LiteRT-LM inference demonstrated by an actual generated response.
- [ ] Xperia L3 owner-device installation and inference tested.

The first three are CI deliverables. The final two are not claimed unless their evidence exists. Gen16 remains the accepted baseline. No merge, release, production signing, publication, installation, deployment or owner acceptance is authorized by this spike.
