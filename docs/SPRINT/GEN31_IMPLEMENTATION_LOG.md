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
- Prepared a Gen31 exact-head, temporary-debug-key APK workflow. It is gated by a reviewed gate record and a successful exact-head validation run; no APK build has been authorised by a gate record yet.

## Validation evidence

- Pre-change baseline retry: [53315038790](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53315038790) — success, attempt 2, source head `b010a77530fa19dca4523221522bbe38546a4c34`.
- First Gen31 integration run exposed an inherited resident navigation dead zone; a deterministic fix aligned navigation's terminal-path fallback with the true interaction radius. The smoke test then passed without weakening its assertion.
- The inherited Gen27 transaction test initially lacked the Gen26 clock provider required by the new fruit lifecycle. Its fixture was updated to use a clock-capable fake persistence provider; production behaviour was not relaxed.
- Final exact-head validation: [53317427638](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317427638) — **success**, push event, all 30 steps passed, source head `8f9b81eb56f569d04a058901c60401756055714e`.
- Matching pull-request validation: [53317431449](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317431449) — **success**, same exact source head, all 30 steps passed.
- The passing suite includes Godot 4.8 import, main-scene smoke, inherited Gen10–Gen30 regressions, Gen27 transaction/correctness tests, Gen28 navigation/action tests, Gen26 persistence including separate processes, and the dedicated Gen31 lifecycle test.
- The final Gen31 lifecycle test additionally verifies rejection of empty type IDs, zero capacity and zero intervals, plus rollback after failed regrowth persistence.


## Protected boundaries

PR #39 remains draft and unmerged. No production signing, release, publication, deployment, distribution, or physical-device installation has been performed or is authorised. The Android package workflow may produce only a temporary-key CI validation artifact after its exact-head gate is satisfied. Physical-device profiling and acceptance remain owner-controlled.

## Final review and remaining work

- Protected final code review completed and recorded in `GEN31_70_MINUTE_IMPLEMENTATION_PLAN.md`.
- Reviewed 18 changed files. No third-party runtime dependency, paid service, external runtime network dependency, renderer change, Android minimum-version change, or project-identity change was introduced.
- The coordinator is timer-driven at 0.5 seconds and processes only registered weak references; fruit catch-up is capped by the finite stock capacity. Gen26 simulation time remains the only lifecycle clock.
- Gen26 schema 3 remains the authoritative actor/world snapshot; the Gen19 registry is only a compatibility mirror. Harvest and regrowth failures restore in-memory inventory/stock/deadline state.
- Android package settings remain `com.pearemichael.godotfrankensteinengine`, `0.31.0` / version code `32`, min SDK `24`, target SDK `35`, ARMv7 + ARM64, Godot 4.8 GL Compatibility.

Remaining gated work:
1. Create the reviewed `docs/SPRINT/GEN31_ANDROID_APK_GATE.md` with validated source SHA `8f9b81eb56f569d04a058901c60401756055714e` and successful validation run ID `53317427638`.
2. Trigger and complete the temporary-debug-key Android APK workflow; independently verify package metadata, SDK levels, both ABIs, debug signature, embedded model/native assets, archive integrity, exact source SHA and SHA-256.
3. Record artifact evidence and Gen32 handoff. Do not install on the owner's device.

