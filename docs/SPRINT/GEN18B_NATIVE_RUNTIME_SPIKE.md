# Gen 18B — Native Local AI Runtime Spike

**Sprint target:** 30 minutes  
**Branch:** `feature/gen18b-litertlm-runtime-spike`  
**Starting point:** Gen18 head `c1d18f9c82aca26f6f0f35b5245415e6e9c06cdb`  
**Sprint result:** CI/APK deliverables complete; native LiteRT-LM inference deferred behind a verified integration gate.  
**PR:** https://github.com/PeareMichael/Godot-frankenstein-engine/pull/23

## Verified compatibility findings

### Target device

Sony's official Xperia L3 specification lists:
- MediaTek MT6762 processor;
- 3 GB RAM;
- Android Oreo as its shipped operating system.

The owner's device is the Xperia L3 I3312 on Android 8.1.0 (API 27). An exact-model Android device-catalog record identifies:
- primary ABI: `arm64-v8a`;
- secondary 32-bit ABI: `armeabi-v7a`;
- Android SDK: 27;
- reported memory: 2819 MB.

This resolves the model/ABI research question sufficiently to prioritise `arm64-v8a` native libraries while retaining `armeabi-v7a` app support. The ABI was identified from an exact I3312 device record, not queried directly from the physical handset with ADB; owner-device installation and runtime verification remain outstanding. The Android API level is above LiteRT-LM's documented Android minimum (API 24). These facts establish OS/ABI plausibility only, not runtime performance or model fit.

Sony specification: https://www.sony.co.uk/electronics/support/mobile-phones-tablets-mobile-phones/xperia-l3/specifications

### Runtime

Google's LiteRT-LM Kotlin guide documents the Android Maven artifact:
`com.google.ai.edge.litertlm:litertlm-android`

Google's current guide describes the Kotlin Android/JVM API, Maven integration and asynchronous model interaction. Google's Android sample guidance identifies LiteRT-LM 0.20.0 with minSdk 24. The exact dependency version must be pinned and checked against the Android Gradle Plugin/Kotlin versions in the eventual Godot Android plugin host.

References:
- https://developers.google.com/edge/litert-lm/android
- https://github.com/google-ai-edge/LiteRT-LM/blob/main/agents/skills/create-litert-lm-android-demo-app/references/dependency_maven_integration.md
- https://developer.android.google.cn/agents/skills/device-ai/litert/litert-lm/skill

**Still unverified:** the resolved LiteRT-LM AAR's actual `.so` inventory for `arm64-v8a` and `armeabi-v7a`, and its packaging through this project's Godot Android plugin host. The general LiteRT ABI documentation is not proof of the LiteRT-LM AAR's contents. No claim is made that the AAR has been inspected.

### Candidate model

The proposed `litert-community/SmolLM2-135M-Instruct` repository contains a single 143 MB `.litertlm` model and declares Apache-2.0 licensing. Its model card identifies it as a LiteRT-LM-ready model for Android.

Model: https://huggingface.co/litert-community/SmolLM2-135M-Instruct

The model must be downloaded separately to app-private storage and passed to `EngineConfig` by absolute path. It must not be bundled in the APK. Model availability and format do not prove that it will fit or run acceptably on the Xperia L3.

## Integration decision

Do **not** force a speculative LiteRT-LM dependency into the current APK. The current project exports Godot's Android preset directly (Gradle build integration is disabled in `export_presets.cfg`). A real Kotlin runtime requires a correctly packaged Godot Android plugin/Gradle host, pinned dependency versions, actual native ABI inspection, model lifecycle and download/storage handling, and asynchronous calls across the Godot boundary.

The next implementation step is a minimal Godot Android plugin v2 host that:
1. exposes runtime availability and supported ABI information to GDScript;
2. accepts an app-private model path and prompt/context;
3. initializes LiteRT-LM off the main thread;
4. streams or returns a response asynchronously;
5. supports cancellation and explicit errors;
6. leaves the Gen18 deterministic fallback operational whenever the model/runtime is absent or fails.

## Sprint acceptance evidence

- [x] New Gen18B Android APK built from this branch head.
- [x] Godot 4.8 regression validation passed.
- [x] APK signature verification and artifact integrity verified.
- [ ] Native LiteRT-LM inference demonstrated by an actual generated response.
- [ ] Xperia L3 owner-device installation and inference tested.

### CI and APK evidence

- Android APK workflow run: `53020181024` — success.
- Godot 4.8 validation run: `53020180977` — success.
- All Android workflow steps passed, including resource import, signed APK export, `apksigner verify --verbose`, SHA-256 generation and artifact upload.
- Artifact: `Gen18B-Godot-Frankenstein-Engine-Android` (artifact ID `18353320448`), 55,209,639-byte ZIP; expires 2027-01-30.
- APK inside artifact: 55,657,677 bytes.
- APK SHA-256: `cc0e329832824573b56faf1a106723783773109929692c6a1f8725944864d2d1`.
- Artifact ZIP SHA-256: `6dbfffafd01b6d8c33ca422a3a3b0950516df6fbb9ddced5c566e7978c3d1b17`.
- Package metadata: version `0.18.1`, version code `19`.
- Signing: temporary CI Android debug key; not production-signed.

The APK artifact was downloaded and its embedded SHA-256 file independently matched the APK bytes. The workflow's APK signature-verification step passed.

Gen16 remains the accepted baseline. This sprint does not claim native local inference, physical-device installation, or owner acceptance. PR #23 remains draft and unmerged. No merge, release, production signing, publication, installation, deployment or owner acceptance is authorized by this spike.
