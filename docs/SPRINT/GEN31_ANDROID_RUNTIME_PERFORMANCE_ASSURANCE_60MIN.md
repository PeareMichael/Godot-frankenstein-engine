# Gen31 — Android Runtime & Performance Assurance

**Duration:** 60 minutes.  
**Primary objective:** Establish repeatable performance and stability measurements for the actual Android-first project, define realistic budgets and remove one measured high-impact bottleneck.

## Why this generation exists

Godot 4.8 CI success does not prove physical Android performance. The project targets Xperia L3 / Android 8.1 (API 27) as its documented minimum, while the user also has a newer Galaxy A14 device. The audit identified uncertainty around CPU/GPU frame pacing, memory, local model startup/inference, thermal behaviour and growth over time.

## 60-minute execution

| Time | Work |
|---|---|
| 0–6 | Inspect build standard, export settings, scene complexity, AI model integration, existing CI and available device evidence. |
| 6–12 | Define measurement scenarios and provisional budgets; label unknowns rather than inventing thresholds. |
| 12–30 | Add a lightweight benchmark/diagnostic harness and capture baseline metrics from reproducible headless/editor scenarios. |
| 30–42 | Identify the largest evidenced bottleneck and make one bounded, reversible optimisation. |
| 42–52 | Re-run benchmarks and regression; compare before/after using the same scenario. |
| 52–60 | Deep review, record provisional/final budgets and prepare the physical-device test protocol. |

## In scope

- Define measurement scenarios: cold startup, world generation, steady idle, Frank decision cycle, navigation, resource interaction, save/load, offline catch-up and local AI startup/request/fallback.
- Capture frame-time distributions (median, 95th percentile and worst observed), physics time, script hotspots, node/object counts, save/load duration, model load/inference duration and available memory indicators.
- Add low-overhead opt-in diagnostic logging with generation/build identity and no personal data.
- Set target budgets only where supported by measurements; otherwise mark them provisional and specify the device measurement needed to finalise them.
- Measure model extraction/storage and memory cost; preserve CPU fallback and operation when model/provider is unavailable.
- Review Android ABIs, minimum API, renderer, texture import and native plugin dependencies without changing the declared target silently.
- Optimise only a measured hotspot; keep a before/after result and regression test.
- Add long-session test instructions for memory growth, thermal throttling and scene/object accumulation.

## Out of scope

- Changing minimum Android version or dropping ARMv7/ARM64 without owner approval.
- Switching renderer or Godot version without measured evidence and approval.
- Replacing LiteRT-LM or importing a new native AI runtime during this short sprint.
- Claiming physical-device validation from CI or desktop.
- APK build, install, signing, release or deployment during the current approval hold.

## Critical acceptance criteria

1. The project has a repeatable benchmark protocol and machine-readable or structured result output.
2. Baseline measurements identify the scenario, device/host, build identity, renderer and test duration.
3. At least one optimisation is justified by measured evidence and has a before/after comparison, or the sprint records that no safe optimisation was warranted.
4. Diagnostics do not materially alter normal simulation behaviour and are disabled or low-overhead by default.
5. Model/provider failure does not prevent the core simulation from running.
6. Existing headless validation and inherited regressions pass.
7. Physical-device status is reported honestly as untested until a real approved build is installed and measured.

## Automated tests

- Benchmark harness produces stable scenario labels and valid result records.
- Deterministic simulation benchmark repeats within an agreed tolerance.
- Save/load and catch-up duration tests on representative state sizes.
- Memory/object-count trend test for repeated spawn/remove or load/unload cycles.
- Local AI provider startup/failure/cancellation/fallback tests.
- CI checks ensure both configured Android ABIs and minimum API settings remain unchanged.
- Regression suite after the measured optimisation.

## Device validation

The later owner-approved device protocol should test:
- Xperia L3 / Android 8.1 minimum-target compatibility, startup, touch input and sustained play;
- Galaxy A14 / Android 15 comparative performance;
- frame pacing, memory, storage, local model load/inference, background/foreground, long-session thermal behaviour and save reliability.

Capture actual measurements and device model/OS. Do not claim the target is passed without a real device run. No APK is built under this sprint while the current no-APK hold remains active.

## Open-source/reuse decision

Use Godot's built-in profiler and Android profiling support first. References: https://docs.godotengine.org/en/4.8/tutorials/scripting/debug/the_profiler.html and https://docs.godotengine.org/en/4.8/engine_details/development/profiling/index.html. For Android tracing, evaluate Perfetto only when the available build/device path supports it. Do not add a telemetry SDK or analytics service; local diagnostic output is sufficient.

## 100-point evidence ledger

- 10 pts: scenario/device matrix and measurement contract.
- 20 pts: repeatable benchmark and structured diagnostics.
- 15 pts: startup, frame-time, memory and simulation baseline.
- 15 pts: AI/model and save/load cost measurements.
- 15 pts: one measured optimisation with before/after evidence.
- 10 pts: fallback and long-session reliability tests.
- 15 pts: inherited regression, Android config review, deep review and device protocol.

**Hard gate:** no invented performance claims; no unmeasured optimisation that risks correctness.

## Risks and fallback

- Risk: no physical APK/device run is authorised. Fallback: complete the harness and host-side baselines, label Android runtime results unknown, and leave device acceptance open.
- Risk: host benchmarks do not represent Android. Fallback: use them only for relative regression detection; do not convert them into Android performance claims.
- Risk: profiler overhead distorts results. Fallback: keep profiling runs separate from ordinary gameplay runs and document the mode.

## Handoff to Gen32

Gen32 must use the budgets and measurement harness to bound world simulation, resource counts, update frequency and memory growth.
