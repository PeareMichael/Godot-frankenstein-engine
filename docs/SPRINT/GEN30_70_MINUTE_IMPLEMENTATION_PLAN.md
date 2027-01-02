# Gen 30 — Android Runtime and Performance Assurance

**Status:** Sprint started; repository reconnaissance and technology review underway.  
**Timebox:** 70 focused engineering minutes / 100 evidence-weighted points. Any continuation block is recorded separately; elapsed time never substitutes for evidence.  
**Branch:** `feature/gen30-android-runtime-performance-assurance`  
**Base:** `feature/gen29-unified-cognition-learning`  
**Starting branch head:** `c1defaeaec1ebabfb725bea2fc7889e3f8b1803e`  
**Validated Gen29 application tree:** `0e5a3ccf224320c445646827c952e705fd0ffca5`  
**Gen29 exact-head validation:** run `53305029176`, successful (31/31 steps).  
**Target device:** Sony Xperia L3 (I3312), Android 8.1. Physical testing remains owner-controlled.

## Mission and hard gates

Establish repeatable evidence for mobile runtime cost and lifecycle correctness without sacrificing simulation truth, world detail, save compatibility or the Android 8.1 compatibility floor.

Hard gates:
- No performance claim without device/build/workload/method/context.
- CI/emulator output is not physical-device performance evidence.
- No arbitrary FPS or memory target before representative baseline measurement.
- No minimum Android version change.
- Preserve Gen26 authoritative persistence, conservative offline policy and last-valid-save recovery.
- PR remains draft/unmerged. No production signing, release, publication, deployment or owner-device installation.
- Defer only demonstrably nonessential work to Gen32; record it explicitly.

## Initial repository reconnaissance

Inspected the current Gen29 branch and handover:
- Gen29 handover records a completed exact-head Godot 4.8 validation (31/31) and independently verified Android debug APK. It distinguishes the validated application SHA from later documentation-only branch commits.
- `project.godot` uses Godot 4.8, GL Compatibility and a 60 FPS maximum.
- `scripts/main.gd` already records startup timing for the playable core and deferred decoration/navigation startup. It constructs the procedural island, natural-resource field, player, resident and navigation region before attaching Gen26 persistence.
- `scripts/gen26_world_persistence.gd` owns the authoritative snapshot, autosaves every 30 seconds, checkpoints on application pause/window close, restores on resume, and processes offline catch-up in bounded five-second chunks with a 300-second per-launch budget. It deliberately pauses resident processing during catch-up.
- `scripts/autonomous_resident.gd` contains the Gen28 action lifecycle and Gen29 cognition integration; `scripts/frank_cognitive_core.gd` bounds decision history and learning state.
- `tests/smoke_test.gd` and the inherited validation workflow already cover broad gameplay regressions. The current validation workflow is branch-specific and its PR trigger covers code/test paths; ensure Gen30 code changes invoke it.

### Initial risk hypotheses (not yet findings)
1. Procedural world construction and navigation bake may dominate startup; existing timing logs can quantify this.
2. Repeated world creation, persistence restore, save serialization and catch-up may create spikes or unbounded growth not represented by the current smoke suite.
3. Pause/resume correctness exists in Gen26 code but needs explicit lifecycle tests around interrupted writes, repeated resume, and save recovery.
4. Actual Android CPU/RSS/thermal/battery measurements cannot be inferred from headless CI.

## Measurement methodology

Use a fixed deterministic workload with recorded:
- exact source commit, APK/build identity, device model/OS, renderer, display configuration and thermal/battery starting state;
- cold startup and warm startup timing;
- steady-state frame pacing (p50/p95/p99 frame time where sampling is available), process/physics time and FPS;
- process RSS / Java/native memory where Android tooling exposes it; Godot object/node/resource counts and static memory monitors as supplemental signals;
- scene/object counts, navigation readiness, save duration and file size, catch-up chunks/throughput and cumulative growth;
- lifecycle repetitions and a defined soak interval.

Separate debug instrumentation results from user-facing performance claims. Record profiler overhead and use the same build/workload when comparing before/after. Device-side Android Studio Profiler/ADB measurements are required for actual RSS/CPU/thermal claims. Do not claim Perfetto availability on Xperia L3: Godot 4.8 supports Perfetto templates, but Android's built-in system tracing service is present from Android 9, while the target is Android 8.1.

## Research and adopt/build decision

- **Adopt first:** Godot 4.8 built-in Profiler for frame, physics, idle and script timing; existing startup timing; Android Studio Profiler/ADB for process CPU and memory where available.
- **Perfetto:** optional on newer supplementary Android devices, not a required Xperia L3 dependency.
- **Build:** small project-local deterministic workload/telemetry and lifecycle regression fixtures only where the existing project lacks evidence.
- **Do not adopt:** a new runtime profiling SDK, telemetry service, rendering framework or LOD system without a measured net benefit and explicit compatibility/licensing review.

Sources:
- Godot 4.8 Profiler: https://docs.godotengine.org/en/4.8/tutorials/scripting/debug/the_profiler.html
- Godot 4.8 profiling overview: https://docs.godotengine.org/en/4.8/engine_details/development/profiling/index.html
- Godot 4.8 Perfetto and Android 9 service requirement: https://docs.godotengine.org/en/4.8/engine_details/development/profiling/perfetto.html
- Godot 4.8 project performance settings / frame pacing: https://docs.godotengine.org/en/4.8/classes/class_projectsettings.html
- Android Studio profiling: https://developer.android.com/studio/profile
- Android memory management: https://developer.android.com/topic/performance/memory/manage-app-memory
- Android performance evaluation: https://source.android.com/docs/core/tests/debug/eval_perf

## Weighted acceptance register (100 points)

| Work package | Points | Evidence required |
|---|---:|---|
| Reproducible workload and measurement methodology | 15 | Deterministic fixture, exact workload parameters, repeatable procedure |
| Baseline metrics and provisional budgets | 15 | Recorded build/device/workload metrics; provisional budgets justified by measurement |
| Lifecycle, checkpoint and process-recovery correctness | 20 | Pause/resume, duplicate notifications, process restart/recovery and consistency tests |
| Bounded catch-up, persistence failure safety and soak stability | 15 | Bounded chunk/launch tests, last-valid-save preservation, repeated-load/soak growth checks |
| Measured bottleneck optimisation and regression guardrails | 10 | Before/after evidence on same workload; correctness preserved |
| Inherited regression and Android compatibility | 10 | Full Godot 4.8 suite; export metadata and both ARM ABIs retained |
| Exact-head APK and independent verification | 15 | Fresh artifact from final source SHA; package, SDK, ABI, debug signature, assets and checksum verified |
| **Total** | **100** | |

No points are awarded merely for documentation or code presence if the corresponding test/evidence is absent. Physical Xperia L3 acceptance remains an external owner gate and is not silently converted into a remote pass.

## 70-minute execution cadence

- 00–05: confirm exact predecessor, working tree, existing CI and protected boundaries.
- 05–15: trace lifecycle, persistence, startup, catch-up and test gaps; finalise minimal contracts.
- 15–48: implement instrumentation/fixtures and only demonstrated high-value fixes.
- 48–60: focused tests, failure injection and inherited regression.
- 60–70: deep review, exact-head validation and Android packaging gate preparation.
- If CI/APK/physical evidence is incomplete at minute 70, report actual weighted score and continue in a labelled follow-on block.

## Initial deferral register for Gen32

Potentially deferrable only if profiling shows no current risk: broad architectural refactors, speculative LOD/distance culling, new profiling frameworks, visual redesign, and unrelated cleanup. Save integrity, bounded resource use, Android 8.1 compatibility, reproducible validation and feature-critical correctness are not deferrable.

## Progress ledger

| Stage | Status | Points |
|---|---|---:|
| Repository/baseline reconnaissance | In progress | 0 |
| Technology/open-source review | Initial review recorded; code-specific follow-up pending | 0 |
| Workload/measurement implementation | Not started | 0 |
| Lifecycle/recovery hardening | Not started | 0 |
| Regression/soak validation | Not started | 0 |
| Exact-head APK and independent verification | Not started | 0 |

**Current evidence-backed score: 0/100.** Sprint start and preparation do not earn implementation or acceptance points.
