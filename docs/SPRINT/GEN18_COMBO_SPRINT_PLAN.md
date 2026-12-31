# Gen 18 — Combo Sprint: Local AI Research, Refinement & Implementation Preparation

**Duration:** 60 minutes  
**Sprint type:** Combo Sprint (planning/preparation only)  
**Follow-on:** Separate 60-minute Gen18 implementation sprint  
**Status:** Prepared; waiting for explicit owner approval to start this Combo Sprint.

## Objective

Use one focused hour to discover and evaluate existing work that can accelerate Gen18, establish what is realistically achievable on the Sony Xperia L3 (Android 8.1/API 27), refine the implementation scope, and prepare the technical groundwork for a separate 60-minute implementation sprint.

The Combo Sprint must optimise the next sprint, not begin implementing Gen18 features. Its final output is an evidence-backed, executable implementation plan with dependencies, decisions, tests, time allocations and fallbacks. The follow-on implementation sprint's required deliverable is a successfully built Gen18 APK.

## Gen18 outcome being prepared

Add an optional, replaceable, offline local language-model capability that can improve Frank's language understanding, conversation and reasoning assistance while preserving his Gen17 cognitive architecture as the authority for identity, memory, grounded knowledge, needs, survival, autonomy, goals and physical actions.

Model files should be separate from the APK and replaceable. No cloud inference. No model-generated action may directly mutate the world or bypass Frank's existing validation and decision systems.

## Protected project constraints

- Work on feature/gen18-local-ai-runtime, based on the current Gen17 branch head.
- Gen16 remains the accepted baseline unless the owner explicitly promotes another generation; Gen17 owner acceptance is not assumed.
- Target phone: Sony Xperia L3, Android 8.1/API 27, approximately 3 GB RAM, MediaTek Helio P22/Cortex-A53 family.
- Verify actual Android ABI(s), memory class, available RAM and storage; do not assume CPU capability equals installed OS ABI.
- Godot 4.8 Compatibility renderer; preserve existing Android export targets and minimum API unless evidence and owner approval support a change.
- Preserve all Gen11–Gen17 functionality, memory migrations, saves, survival and simulation.
- No model weights in Git or APK. No cloud inference.
- No merge, production signing, release, publication, deployment, installation or owner acceptance.

## Research leads already identified

These are leads to verify, not pre-approved dependencies:

1. [godot-local-llm](https://github.com/MhrnMhrn/godot-local-llm): Godot 4.3+ GDExtension integrating llama.cpp, GGUF loading, streaming and chat templates. Inspect Android build support, pinned dependencies, ABI/API, thread safety, licence and maintenance.
2. [GDLlama / LlamaChat](https://github.com/m-bo-one/GDLlama): another Godot 4 + llama.cpp integration. Compare its Android readiness and maturity against godot-local-llm.
3. [Official llama.cpp Android guide](https://github.com/ggml-org/llama.cpp/blob/master/docs/android.md): provides an Android app binding and NDK cross-compile route. Current documented arm64 example uses Android API 28, one level above our API 27 target; investigate older revisions/configurations or an alternative before selecting it.
4. [Godot Android plugin documentation](https://docs.godotengine.org/en/latest/tutorials/platform/android/android_plugin.html): Godot Android plugin v2 supports Kotlin/Java libraries, native libraries via JNI and GDExtension. This is a possible integration route if a ready-made GDExtension is unsuitable.
5. [TinyMobileLLM](https://github.com/m4vic/TinyMobileLLM): mobile GGUF/llama.cpp benchmark work. Its published Qwen2.5-0.5B Q5 mobile result reports about 852 MB memory and 16.25 tokens/s on its test phone; not a prediction for Xperia L3.
6. [MobileLLM-R1](https://github.com/facebookresearch/MobileLLM-R1): research on small parameter-count models (including 140M, 360M and 950M sizes). Check availability of instruction-tuned weights, licensing, formats and inference compatibility; benchmark scores alone do not prove usefulness as Frank's assistant.
7. [SmolLM2 model family](https://huggingface.co/HuggingFaceTB): small 135M/360M/1.7B candidates; verify exact instruct checkpoints, supported quantized formats and licence.
8. [Qwen2.5-0.5B-Instruct](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct): candidate for quality comparison, but do not assume its RAM or latency is acceptable on this device.
9. [LocalSLM](https://github.com/rushigulumkar/LocalSLM): Android JNI/llama.cpp example with GGUF model management; its stated Android 10+ baseline appears incompatible with direct use on API 27 unless the runtime path can be adapted.
10. [LOOM + SmolLM2-135M Godot Android demonstration](https://www.youtube.com/watch?v=4i2e1ciWu7c): useful native bridge precedent; verify code availability, licence, build reproducibility and actual device performance.

## 60-minute Combo Sprint schedule

| Time | Activity | Required evidence/output |
|---|---|---|
| 0–8 min | Inspect project baseline, Gen17 cognitive-core interfaces, Android export presets, CI build workflows, min API and packaged ABIs. | Exact integration seam, build constraints, current project facts and known gaps. |
| 8–23 min | Deep-search existing Godot/Android local inference projects, native bridges, runtimes and model-management examples. Inspect repositories, source code, issues/releases and licences. | Ranked reusable-resource matrix: capability, licence, maintenance, Android API, ABI, Godot compatibility, integration effort and risks. |
| 23–33 min | Compare runtimes and model candidates. Investigate API 27 and ARMv7/ARM64 paths; estimate weight, runtime RAM, context/KV cache and CPU cost separately. | Evidence-based runtime decision, shortlist of no more than three model candidates, explicit unresolved device checks. |
| 33–43 min | Refine Gen18 scope against a 60-minute implementation window. Separate must-have APK foundation from optional on-device inference and stretch goals. | Realistic deliverable boundary and prioritised implementation tasks. |
| 43–53 min | Prepare non-feature groundwork: dependency pins/licence notes, integration design, provider contract, model manifest/path strategy, test cases and CI/build instructions. | Ready-to-use technical specification and preparation artefacts; no feature implementation. |
| 53–60 min | Final review, risk/fallback decision, implementation sprint timebox and owner handoff. | Complete implementation sprint plan, acceptance checklist, exact remaining prerequisites and explicit go/no-go recommendation. |

## Questions the Combo Sprint must answer

### Reuse and runtime
- Is either existing Godot GDExtension genuinely Android-buildable for Godot 4.8 and our target ABI?
- Can llama.cpp be built for Android API 27 without raising the app's minimum Android version? If not, is a compatible pinned revision/configuration practical?
- Is Godot Android plugin v2 + JNI a lower-risk route than a GDExtension?
- Can an existing native bridge be reused legally and maintained safely, or is a thin custom adapter smaller and more reliable?
- What exact dependencies and build tools are required, and are they available in our CI?

### Device and model
- What ABI(s) does the Xperia L3's installed Android image actually support?
- What is its actual memory class and available memory under game load?
- Which model format/runtime pair supports that ABI/API?
- What is the smallest model that still provides useful instruction following and conversational value? Compare 135M, 360M and 0.5B instruct candidates rather than choosing by parameter count alone.
- What are model file size, peak runtime RAM, context/KV-cache cost, cold-load time, tokens/sec, thermal and battery effects?
- Can inference run asynchronously without blocking the Godot main thread?

### Frank integration and APK
- What exact Gen17 entry point should request language assistance?
- How will context be retrieved and provenance-labelled, and how will model output remain an untrusted suggestion?
- How will the no-model/unavailable path preserve current gameplay?
- What is the smallest useful user-facing control or setting for enabling/disabling the model?
- What can be completed, tested and exported in the implementation hour without compromising existing regression coverage?
- Which APK workflow, artifact checks, ABI checks and signature checks will prove the build succeeded?

## Provisional architecture direction

- Keep frank_cognitive_core.gd authoritative.
- Add a provider interface independent of any particular model/runtime, with a deterministic no-model fallback.
- Supply only bounded, relevant, provenance-labelled memories and observations.
- Treat generated text/reasoning as untrusted; Frank's core validates facts, capabilities, survival priorities and any action proposal.
- Keep model loading and inference off the main thread; support cancellation, bounded context/output and explicit unload/idle.
- Store model files outside the APK in app-private storage after user-selected import/download; validate model metadata, checksum, compatibility and licence before loading.
- No continuous inference; call the model only when needed.
- Do not add a large dependency or native binary until the Combo Sprint verifies it builds for the target.
- Keep any model/runtime replaceable independently of Frank's save data and identity.

## Provisional implementation-sprint deliverables

**Required:** a successfully built Gen18 debug APK (version 0.18.0, version code 18), with regression tests and signature verification. It must retain a graceful no-model path and must not bundle model weights.

**Primary feature target:** a replaceable provider interface connected to Frank's conversation/cognitive flow without replacing the cognitive core.

**Stretch target:** working Android local inference with an externally supplied small instruct model, if a compatible runtime and ABI can be built within the implementation sprint.

The Combo Sprint must decide whether native inference is a realistic sprint deliverable or should be a later follow-on. Do not promise on-device inference without evidence.

## Implementation sprint timebox to prepare

The Combo Sprint should produce a revised 60-minute implementation schedule. It must reserve a substantial final window for Godot validation, Android export, artifact inspection and signature verification. Do not allocate the whole hour to coding.

## Acceptance criteria for the Combo Sprint

- Existing projects/tools/models searched and ranked with source links and licence/compatibility notes.
- Current repository architecture and build pipeline inspected.
- Xperia-specific API/ABI/memory unknowns explicitly identified, with a method to measure them.
- A defensible runtime/model choice or a clear no-go reason.
- Implementation scope refined to what can realistically be completed in 60 minutes.
- Dependencies and preparation work identified and completed where safe.
- Implementation plan includes ordered tasks, time allocations, tests, APK build, validation and fallbacks.
- A final handoff states what is ready, what remains uncertain and whether native inference should be attempted in Sprint 2.

## Out of scope for this Combo Sprint

- Implementing the local AI provider or native inference feature.
- Downloading/committing model weights.
- Changing the app's minimum API without explicit approval.
- Replacing Frank's cognitive architecture.
- Gen20 Autonomous Tool Use & Practical Experimentation.
- Building the Gen18 APK (reserved for the implementation sprint).
- Merge, production signing, release, publication, deployment, installation or owner acceptance.

## Approval boundary

This document prepares the Combo Sprint only. It does not mean the Combo Sprint has been started or completed. The owner must explicitly say **Start Combo Sprint** before the 60-minute planning/research work begins. After the Combo Sprint, the implementation sprint requires a separate explicit **Start** approval.
