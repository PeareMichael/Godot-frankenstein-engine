# Gen31 Implementation Log

**Sprint:** Gen31 — Expandable Scientific World Foundation  
**Start authorised:** 2027-01-02, owner instruction in the active project conversation  
**Base branch:** `feature/gen30-android-runtime-performance-assurance`  
**Base commit:** `d140c291245bfe10ee87910f7589c7d027c254fb`  
**Working branch:** `feature/gen31-expandable-scientific-world-foundation`  
**Draft PR:** #39 — open, draft, unmerged

## Current implementation

- Added a typed, validated Godot-native fruit lifecycle definition and a `.tres` data asset.
- Added a bounded timer-driven coordinator that registers only fruit-tree interactables and processes them against the read-only Gen26 simulation clock.
- Removed per-interactable frame-delta fruit regrowth.
- Added persisted absolute regrowth deadlines to the stable-ID world registry, retaining compatibility with old saves that have stock but no deadline.
- Added rollback of actor inventory and fruit stock if the authoritative Gen26 save commit fails.
- Preserved Gen26 offline policy: environment time is frozen during offline passive-survival catch-up; the coordinator also suspends lifecycle processing during catch-up.
- Added focused Gen31 lifecycle regression coverage for definition validation, harvest, exact deadline boundary, reload, capacity, failed-save rollback, old-save migration, and offline catch-up.
- Added the Gen31 test to the inherited Godot 4.8 validation workflow.
- Prepared and executed the reviewed Gen31 exact-head temporary-debug-key APK workflow; the build, independent package/signature/content verification, and artifact upload all passed.

## Validation evidence

- Pre-change baseline retry: [53315038790](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53315038790) — success, attempt 2, source head `b010a77530fa19dca4523221522bbe38546a4c34`.
- First Gen31 integration run exposed an inherited resident navigation dead zone; a deterministic fix aligned navigation's terminal-path fallback with the true interaction radius. The smoke test then passed without weakening its assertion.
- The inherited Gen27 transaction test initially lacked the Gen26 clock provider required by the new fruit lifecycle. Its fixture was updated to use a clock-capable fake persistence provider; production behaviour was not relaxed.
- Final exact-head validation: [53317427638](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317427638) — **success**, push event, all 30 steps passed, source head `8f9b81eb56f569d04a058901c60401756055714e`.
- Matching pull-request validation: [53317431449](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317431449) — **success**, same exact source head, all 30 steps passed.
- The passing suite includes Godot 4.8 import, main-scene smoke, inherited Gen10–Gen30 regressions, Gen27 transaction/correctness tests, Gen28 navigation/action tests, Gen26 persistence including separate processes, and the dedicated Gen31 lifecycle test.
- The final Gen31 lifecycle test additionally verifies rejection of empty type IDs, zero capacity and zero intervals, plus rollback after failed regrowth persistence.
- Reviewed APK gate commit: `6232c9ae5f55dcaa1ba3bfdc72eefd71d0614233`; the workflow confirmed validated source `8f9b81eb56f569d04a058901c60401756055714e` and run `53317427638`, with no application/test/export input changes after that source.
- Android APK workflow: [53317665960](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317665960) — **success**, including all exact-head preflights, Android export, independent verification, and artifact upload.
- Artifact: `Gen31-Godot-Frankenstein-Engine-Android`, ID `18473587099`, expires 2027-02-01. ZIP size `197,559,425` bytes; artifact digest `5d21ae486246d93f7cb5dc5e3c4395a0e3bf4d507de0b8a594be80353505c`.
- APK size `301,933,445` bytes; SHA-256 `40cfbe72f0c1bcaf6d6cf049cf7ee906dd002d689e874fe185e7844d073ee091`. The APK reports package `com.pearemichael.godotfrankensteinengine`, version `0.31.0` / code `32`, min SDK `24`, target SDK `35`, and native ABIs `arm64-v8a` + `armeabi-v7a`; CI verified the temporary Android Debug certificate and model/native assets.
- APK's recorded build commit is the gate commit above; its application/test/export inputs are identical to the validated source SHA. Subsequent PR-head commits are documentation-only.


## Protected boundaries

PR #39 remains draft and unmerged. No production signing, release, publication, deployment, distribution, or physical-device installation has been performed or is authorised. The Android package workflow may produce only a temporary-key CI validation artifact after its exact-head gate is satisfied. Physical-device profiling and acceptance remain owner-controlled.

## Final review and remaining work

- Protected final code review completed and recorded in `GEN31_70_MINUTE_IMPLEMENTATION_PLAN.md`.
- Reviewed 18 changed files. No third-party runtime dependency, paid service, external runtime network dependency, renderer change, Android minimum-version change, or project-identity change was introduced.
- The coordinator is timer-driven at 0.5 seconds and processes only registered weak references; fruit catch-up is capped by the finite stock capacity. Gen26 simulation time remains the only lifecycle clock.
- Gen26 schema 3 remains the authoritative actor/world snapshot; the Gen19 registry is only a compatibility mirror. Harvest and regrowth failures restore in-memory inventory/stock/deadline state.
- Android package settings remain `com.pearemichael.godotfrankensteinengine`, `0.31.0` / version code `32`, min SDK `24`, target SDK `35`, ARMv7 + ARM64, Godot 4.8 GL Compatibility.

Gen31 CI deliverables are complete. The reviewed gate record, exact-head validation, temporary-debug-key APK, independent verification and artifact evidence are all complete. The APK is available from workflow run [53317665960](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317665960) (artifact ID `18473587099`). No PR merge, production signing, release, publication, deployment, distribution or owner-device installation has occurred. Owner-device installation, visual/gameplay/performance acceptance, and any Gen32 follow-on work remain separately owner-controlled.

