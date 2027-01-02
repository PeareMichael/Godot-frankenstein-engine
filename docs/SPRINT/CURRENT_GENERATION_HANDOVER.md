# Current Generation Handover — Gen27

**Last checked:** 2027-01-02  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**PR:** [#34 — Gen 27: Simulation Correctness](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/34)  
**State:** open, draft, unmerged  
**Branch:** `feature/gen27-simulation-correctness`  
**Base branch:** `feature/gen26-persistent-world`  
**Base SHA recorded on PR:** `99af348b78c2e48efa7ced93ba44e713ef4c54d0`  
**PR head at this handover:** `d9fd2c9f0d378c6e167c9529e5a37efc3116c8e8`


> Always re-fetch PR #34 and workflow runs before continuing. The head above is a snapshot, not a permanent assertion that the branch has not advanced.

## Latest documentation checkpoint — 2027-01-02

- Updated `docs/DEVELOPMENT/FRANKENSTEIN_ENGINE_OPERATING_CONTEXT.md` to make **Smart Continue** and **Approve All Remaining Work** project-wide controls, available during active sprints, between sprints and whenever project work is paused.
- Updated `docs/DEVELOPMENT/README.md` to point to the project-wide control contract.
- These are documentation-only commits; they do not change the Gen27 application code or its acceptance evidence. The latest PR head is recorded above.

## Generation mission

Make the simulation internally consistent, reproducible and truthful about completed actions. Preserve the Gen25 foundation and Gen26 persistence/offline-catch-up contracts. This is a correctness generation, not a content expansion.

## Confirmed context

- The owner-defined sequence is Gen26 persistence → Gen27 correctness → Gen28 navigation/action reliability → Gen29 cognition/learning → Gen30 Android runtime/performance → Gen31 expandable scientific world.
- Gen27 uses a 70-minute engineering timebox, 100 evidence-weighted acceptance points and a protected final 10-minute deep review.
- PR #34 remains draft/open/unmerged. No merge, production signing, release, publication, deployment or owner-device installation is authorised.
- Gen27 plan: [GEN27_SIMULATION_CORRECTNESS_PLAN.md](GEN27_SIMULATION_CORRECTNESS_PLAN.md).
- The PR description identifies the initial survival threshold integration correction and tests for 60-second versus sixty 1-second advancement, already-critical state and invalid negative elapsed time.
- PR diff includes tests/workflow coverage for resource transactions, survival terminal state, persistence validation and inherited simulation checks.
- The Gen27 plan's last recorded evidence checkpoint is older than the PR head. Do not use its score or workflow result as the current score without rechecking exact-head evidence.

## Immediate continuation procedure

1. Fetch PR #34 and confirm current head/base/status.
2. Inspect the current diff, especially any temporary diagnostic code in `tests/smoke_test.gd`; remove diagnostic-only prints/fixtures before final acceptance while retaining meaningful regression coverage.
3. Inspect workflow runs and identify the Godot validation result for the exact current head. Re-run validation if evidence is missing, stale or failed.
4. Diagnose and fix the freshwater interaction regression if it remains present. Do not weaken the interaction contract or hide the failure by changing unrelated test expectations.
5. Audit remaining Gen27 acceptance items against the 100-point plan. In particular, prove save/reload deterministic replay and cooking/fishing transient-state persistence semantics; the authoritative state map records these as outstanding verification risks.
6. Run directly affected tests and the complete inherited Gen16–Gen26 regression suite.
7. Complete the protected deep review and record the problem/fix checklist.
8. Only after review and validation pass, trigger the fresh Gen27 Android debug APK workflow. Verify it belongs to the exact final application-code head, package/version, debug signature, both ARM ABIs, embedded model integrity and uploaded artifact.
9. Keep PR draft/open/unmerged. Physical-device acceptance is a separate owner action.

## Do not

- Do not treat the PR head SHA in this file as current without fetching GitHub.
- Do not award acceptance points for code presence alone; require passing evidence.
- Do not start Android packaging before deep review and validation pass.
- Do not merge, production-sign, release, publish, deploy or install.
- Do not add new content/features outside Gen27 correctness scope.
- Do not send unsolicited progress reports during an active sprint.

## Completion record

Append a dated checkpoint to the Gen27 plan and update this handover after meaningful milestones. Include exact head SHA, workflow run IDs, passed/failed tests, score changes, remaining blockers and artifact identity. Never overwrite earlier evidence history.
