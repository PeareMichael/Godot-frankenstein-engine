# Gen 30 — Android Runtime and Performance Assurance

**Status:** Runtime telemetry and persistence instrumentation implemented; asynchronous initial-checkpoint test race fixed; full inherited Godot 4.8 validation passed on the current exact source. Gated Android export and owner-device profiling remain pending.  
**Timebox:** 70 focused engineering minutes / 100 evidence-weighted points. Any continuation block is recorded separately; elapsed time never substitutes for evidence.  
**Branch:** `feature/gen30-android-runtime-performance-assurance`  
**Base:** `feature/gen29-unified-cognition-learning`  
**Starting branch head:** `c1defaeaec1ebabfb725bea2fc7889e3f8b1803e`  
**Current validated source:** `f0590546acf0cf40dbb612662408464b2935a07f`  
**Exact-head validation:** run `53311009938`, successful (31 steps) on source head `f0590546acf0cf40dbb612662408464b2935a07f`.  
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

## Gen30 Android package contract

The export preset now targets `0.30.0` / versionCode `31`, retains package identity `com.pearemichael.godotfrankensteinengine`, min SDK 24, target SDK 35, GL Compatibility, ARMv7 and ARM64, and uses a temporary `gen30-debug.keystore` created only inside CI. The export destination is `build/android/Gen30-Godot-Frankenstein-Engine.apk`. The Gen30 gated workflow is prepared to verify APK badging, both ABIs, debug certificate, embedded pinned model/native libraries, source commit and checksum before artifact upload. It is not triggered until the explicit gate-record commit after exact-head validation.

## First CI baseline and verification evidence

**Validation run:** [53308032410](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53308032410) — Godot 4.8 validation passed all 31 steps on source head `d7de4c3ddacef6a36f5ff3ab47d0536d434147f9`.

The run exercised the real procedural world, navigation bake, resident/cognition, Gen26 persistence, Gen28 navigation and the inherited Gen10–Gen29 regression suite. Gen30 telemetry and persistence metrics were emitted from the headless GL Compatibility runner.

**Observed headless CI sample** (not an Android or Xperia L3 result):
- World ready: 179.7 ms in the representative main-scene sample; repeated scene starts in this suite ranged approximately 113–215 ms, with playable-core construction around 38–44 ms.
- FPS: 60; frame-time p50/p95/p99: 16.67 ms (headless runner cadence, not a device frame-pacing claim).
- Godot process time: 0.84 ms; physics time: 1.19 ms; navigation time: 0.02 ms.
- Godot static memory monitor: 70,214,134 bytes; object count 2,343; node count 374; resource count 30.
- Persistence: 27 save attempts, 27 successes, 0 failures; last save 2.68 ms; snapshot size 32,631 bytes.
- Catch-up: one committed chunk; 4.48 simulated seconds; 0.00 seconds pending.
- Draw calls, rendered objects/primitives and video-memory counters were zero because the run was headless; they are not usable graphics measurements.

**Interpretation:** this is a repeatable CI sanity baseline and confirms that instrumentation, startup, persistence accounting and the inherited regressions work. It does not establish Android CPU/RSS, GPU, battery, thermal or Xperia L3 performance budgets. No optimization is justified from this headless sample alone.

The Gen26 persistence regression also now explicitly repeats pause notifications and resume notifications, verifying durable checkpoint accounting and preventing the same background interval from being replayed. This passed in run `53308032410`, alongside force-close recovery, bounded catch-up, save/load replay, interrupted-write, corrupt-save and backup-recovery checks.

## Weighted acceptance register (100 points)

| Work package | Points | Evidence required |
|---|---:|---|
| Reproducible workload and measurement methodology | 12/15 | Deterministic telemetry fixture, exact CI workload and repeatable procedure verified |
| Baseline metrics and provisional budgets | 5/15 | Headless build/workload baseline recorded; Android device budgets remain unmeasured |
| Lifecycle, checkpoint and process-recovery correctness | 18/20 | Repeated pause/resume, process restart, force-close and world consistency regressions pass |
| Bounded catch-up, persistence failure safety and soak stability | 12/15 | Bounded chunks/budget, interrupted writes, last-valid-save recovery and repeated save/load replay pass |
| Measured bottleneck optimisation and regression guardrails | 0/10 | No target-device bottleneck yet demonstrated; no speculative optimisation applied |
| Inherited regression and Android compatibility | 8/10 | Full 31-step Godot 4.8 regression passes; Gen30 package version/path, debug key path and both ARM ABI settings are asserted; final APK inspection pending |
| Exact-head APK and independent verification | 0/15 | Not yet built |
| **Total** | **55/100** | |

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
| Repository/baseline reconnaissance | Complete | 0 (orientation only) |
| Technology/open-source review | Initial Godot/Android review recorded; no new runtime dependency adopted | 0 (decision record only) |
| Workload/measurement implementation | Telemetry, bounded frame sampling, startup and persistence metrics; CI smoke verified | 17 |
| Lifecycle/recovery hardening | Repeated pause/resume, process restart and recovery regression evidence passed | 18 |
| Regression/soak validation | Full inherited 31-step suite passed; bounded catch-up and repeated save/load coverage | 17 |
| Exact-head APK and independent verification | Pending | 0 |

**Latest validation:** [run 53311009938](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53311009938) — all 31 steps successful after correcting the asynchronous persistence-readiness assertion.\n\n**Current evidence-backed acceptance score: 55/100.** This score includes only the completed CI-backed portions shown in the weighted register. It does not count Android device profiling, APK delivery, measured optimisation or physical acceptance.
