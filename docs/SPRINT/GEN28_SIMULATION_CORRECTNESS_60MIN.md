# Gen28 — Simulation Correctness

**Duration:** 60 minutes.  
**Primary objective:** Make simulation time, survival progression and offline catch-up deterministic, bounded, resumable and free from skipped or duplicated elapsed time.

## Why this generation exists

Gen26 introduced UTC elapsed-time accounting and bounded passive catch-up. The audit highlighted edge cases around catch-up debt, app lifecycle, clock rollback, save failure and the point at which resident processing resumes. Gen27 provides the authoritative persistence contract; Gen28 makes its time semantics trustworthy.

## 60-minute execution

| Time | Work |
|---|---|
| 0–5 | Inspect authoritative clock, survival model, pause/resume, catch-up queue and tests. |
| 5–11 | Write the time-accounting invariant and decide what does and does not advance offline. |
| 11–33 | Implement the smallest correction to clock/debt accounting and lifecycle checkpointing. |
| 33–45 | Add deterministic chunk-equivalence, rollback, interruption and failure-injection tests. |
| 45–55 | Run focused + inherited regression; inspect edge cases and performance. |
| 55–60 | Record evidence and hand off simulation contracts to Gen29/Gen30. |

## In scope

- One authoritative simulation clock with explicit wall-clock and simulation-time roles.
- Define the offline simulation contract: passive survival needs may advance; autonomous movement, decisions, learning, memory creation, resource regrowth and world events do not advance unless separately implemented and explicitly approved.
- Deterministic catch-up chunks with persisted remaining debt and an idempotent commit point.
- Explicit policy for the 300-second per-launch budget: the UI must distinguish “catch-up complete” from “catch-up paused with debt remaining”. Do not silently pretend the world fully caught up.
- Ensure foreground simulation does not double-count elapsed wall time already applied by offline catch-up.
- Handle system clock moving backwards, large forward jumps, timezone changes, app pause, process death and repeated launch.
- Ensure survival values remain bounded and transitions such as exhaustion, unconsciousness and death are consistent.
- Keep catch-up work bounded per frame and avoid blocking the main thread with large loops.
- Make rates and units explicit (per simulated second/minute/hour).

## Out of scope

- Full offline autonomous AI or continuous hosted simulation.
- Weather, seasons, ecology or resource regrowth.
- Rebalancing all survival rates without evidence.
- Replacing the survival model or adding a new simulation framework.
- APK build/install/release.

## Critical acceptance criteria

1. Elapsed time is accounted for exactly once across save, close, relaunch and catch-up.
2. Chunked advancement produces the same result as equivalent uninterrupted advancement within a documented numeric tolerance.
3. A process interruption after a committed chunk resumes only the remaining debt; no chunk is replayed.
4. Failed writes do not discard uncommitted debt or claim it was simulated.
5. Clock rollback and implausible time jumps follow an explicit safe policy and are visible in diagnostics.
6. The resident's foreground simulation starts only after the catch-up policy says it may; pending debt remains visible and durable.
7. Passive offline simulation advances only the approved passive survival model; it does not fabricate autonomous actions or memories.
8. Existing Gen26 persistence and inherited regressions pass.

## Automated tests

- Property-style tests across random durations and chunk sizes for chunk equivalence.
- Repeated save/reload at every chunk boundary.
- Simulated force-close immediately before and after commit.
- Wall-clock rollback, timezone change and large-forward-jump cases using injected clock values.
- Catch-up budget exhaustion and next-launch resume.
- Failed snapshot write, unavailable backup and disk-full simulation where feasible.
- Survival boundary tests for 0/100 values, death threshold and status transitions.
- Foreground/offline transition test to detect double application.

## Device validation

Later, after APK approval, test Android pause/resume, process termination from system settings, device reboot and relaunch. Confirm the displayed state and survival values match the expected elapsed-time policy. No device result may be inferred from headless CI.

## Open-source/reuse decision

Use built-in Godot Time, SceneTree lifecycle notifications, FileAccess and the Gen27 persistence adapter. Do not import a real-time simulation framework for a single-agent passive catch-up loop. If a fixed-step accumulator is needed, implement a small project-owned version with deterministic tests.

## 100-point evidence ledger

- 10 pts: time semantics and offline/foreground contract.
- 20 pts: exact elapsed-time and debt accounting.
- 15 pts: deterministic bounded chunk scheduler.
- 15 pts: lifecycle, interruption and write-failure safety.
- 15 pts: survival bounds and state-transition correctness.
- 15 pts: clock anomaly handling and diagnostics.
- 10 pts: inherited regression, review and evidence.

**Hard gate:** no lost or double-counted simulation time; no fabricated offline autonomy.

## Risks and fallback

- Risk: wall clock is changed by user or network. Fallback: detect and quarantine implausible deltas; retain last trusted checkpoint and expose the discrepancy.
- Risk: catch-up backlog grows beyond one launch budget. Fallback: persist remaining debt and communicate it honestly; do not discard it.
- Risk: tests rely on real time and become flaky. Fallback: inject a deterministic clock source and avoid sleeping in tests.

## Handoff to Gen29

Gen29 uses the authoritative simulation clock for action deadlines, travel timeouts and progress. No independent task clock should drift from the world clock.
