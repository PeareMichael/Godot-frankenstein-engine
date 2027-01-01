# Gen 19 Combo Sprint — Closeout

**Status:** Combo Sprint preparation complete; implementation sprint active. See [Gen19 Implementation Status](GEN19_IMPLEMENTATION_STATUS.md).  
**Plan:** [GEN19_COMBO_SPRINT_PLAN.md](GEN19_COMBO_SPRINT_PLAN.md)  
**Working PR:** https://github.com/PeareMichael/Godot-frankenstein-engine/pull/24  
**Branch:** feature/gen19-integrated-local-ai-new-world  
**Prepared from:** Gen18B head d49bd652e0efb0c457ec508ad7078af3e12bd567  
**Accepted baseline:** Gen16.

## Result

The Combo Sprint prepared the scope, architecture boundaries, feasibility gates, build/test sequence and fallback plan. The owner subsequently started implementation on 2026-12-31. PR #24 now contains implementation code, Android Gradle plugin/runtime work, resource-only world changes and CI workflows; it remains draft and unmerged, stacked on Gen18B PR #23.

Current implementation evidence, weighted progress, workflow runs and remaining gates are recorded in [Gen19 Implementation Status](GEN19_IMPLEMENTATION_STATUS.md).

## Evidence-backed findings

### Runtime integration
- Current project exports a direct Godot Android APK and has Gradle disabled.
- Godot Android Plugin v2 requires Gradle.
- Official Godot Plugin Template reference: Java 17, Gradle wrapper 8.14.3, AGP 8.13.2, Kotlin 2.2.21, compileSdk 36, minSdk 24 and a Godot Android library pinned in the sample to 4.5.1. The template must be adapted for Godot 4.8.
- The template requires remote Maven dependencies to be listed in the export plugin's _get_android_dependencies() as well as the Gradle module.
- LiteRT-LM 0.20.0's Android guidance reports Kotlin metadata 2.4.0 and warns Kotlin 2.2.x is insufficient. Kotlin toolchain must be upgraded and proven compatible.
- LiteRT-LM consumes a filesystem model path. Google's Android guide discourages putting .litertlm in APK assets and recommends separate model delivery. This conflicts with the owner's mandatory self-contained APK requirement.
- The proposed solution is APK-contained model bytes plus automatic app-private extraction and checksum verification. It remains an experimental feasibility gate; no external download fallback may be represented as satisfying the requirement.

### ABI and device
- Android 8.1/API 27 meets the documented minSdk 24 requirement at OS level.
- Actual AAR native-library ABI contents have not been inspected. The Gen18B investigation explicitly left this unresolved.
- The Xperia L3's real ABI list has not been directly queried from the handset in this sprint. Exact-model catalogue evidence is not a substitute for ADB evidence.
- Model performance, RAM, latency and thermals remain untested on the handset.

### Environment
- Existing scripts/main.gd is a monolithic world bootstrap.
- Existing world creates a central base camp and starter shelter, campfire, bedroll, seats, storage, wood stack, paths, fishing gear and other prearranged survival facilities.
- Existing terrain, ocean, vegetation and deterministic world generation can be retained.
- Existing natural resource field only places a small set of sticks and stones near the camp.
- Gen19 must remove the prebuilt base and all starter equipment/supplies, then distribute actual discoverable/gatherable natural resources through the world. Frank must not begin with a home.

### Frank's existing cognition
- Existing provider interface already supports async request identity, cancellation, errors and a deterministic fallback.
- Existing fallback defers to Frank's existing conversation handler and does not mutate cognition from the model provider.
- Existing cognitive core stores grounded knowledge, experience outcomes, dialogue context and save state.
- Keep this core authoritative. Local model output remains untrusted text/proposals and cannot directly mutate Frank's world state, memory or survival state.

## Readiness score (Combo Sprint only)

**100 / 100 preparation points**

| Preparation output | Points | Result |
|---|---:|---|
| Repository, branch, baseline, build and code inspection | 15/15 | Complete |
| External technical research and compatibility findings | 25/25 | Complete; unresolved facts recorded as gates |
| Runtime/model lifecycle and fallback design | 20/20 | Complete |
| World architecture and resource-only start design | 20/20 | Complete |
| Implementation sequence, tests, APK and risk plan | 15/15 | Complete |
| Closeout and handoff | 5/5 | Complete |

This remains a preparation score only. It is not the implementation progress score. The subsequent implementation sprint is tracked separately.

## Implementation sprint gate status

1. **APK-contained model:** model is pinned and verified; bytes are present in the Android plugin AAR. Final APK package verification is in progress. The route remains experimental because Google's guide recommends external model delivery.
2. **Dependencies and ABI:** Kotlin 2.4.0/Gradle 8.14.3 plugin AAR builds. Resolved native ABI inventory is recorded: LiteRT-LM JNI is available for arm64-v8a and x86_64; the LiteRT API/runtime AARs also include armeabi-v7a libraries. The user phone's actual ABI remains unqueried.
3. **Android 8.1/API 27:** minSdk 24 is configured, but owner-device runtime compatibility is not yet accepted.
4. **Model extraction:** first-launch app-private extraction, digest/size checks, storage preflight, progress, atomic completion and retry/error paths are implemented; real Android runtime validation remains pending.
5. **Fallback:** deterministic Gen18 provider remains in place and regression tests pass.
6. **Resource-only world:** implemented and covered by the Gen19 regression test; existing survival, cognitive and interaction regressions pass.
7. **APK/inference:** new 0.19.0/code20 APK export and package verification are running. Real local inference is being tested on an Intel macOS Android emulator. Neither APK artifact nor successful real inference is claimed until their workflows complete.

Do not claim the self-contained local AI objective complete until the actual APK contains the pinned model and real inference succeeds.

## Approval boundaries

- Gen16 remains the accepted baseline.
- PR #24 remains draft and unmerged.
- No production signing, release, merge, publication, deployment, device installation or owner acceptance is authorized.
- The Gen19 implementation sprint requires a separate explicit owner start.

## Research links

- https://docs.godotengine.org/en/4.8/tutorials/export/android_gradle_build.html
- https://docs.godotengine.org/en/stable/tutorials/platform/android/android_plugin.html
- https://github.com/m4gr3d/Godot-Android-Plugin-Template
- https://github.com/google-ai-edge/LiteRT-LM/blob/main/docs/api/kotlin/getting_started.md
- https://developer.android.google.cn/agents/skills/device-ai/litert/litert-lm/skill
- https://huggingface.co/litert-community/SmolLM2-135M-Instruct
