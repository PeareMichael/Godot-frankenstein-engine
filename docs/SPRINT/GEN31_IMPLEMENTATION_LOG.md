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

- Pre-change baseline: first full run had an inherited autonomous-resident smoke assertion failure; retry of the same unchanged application commit passed all 31 steps. This establishes an intermittent baseline test issue, not a Gen31 regression.
- Baseline retry run: [53315038790](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53315038790) — success, attempt 2, source head `b010a77530fa19dca4523221522bbe38546a4c34`.
- Current validation run is being executed for the Gen31 implementation and lifecycle regression. Record its final result and exact head here after completion.

## Protected boundaries

PR #39 remains draft and unmerged. No production signing, release, publication, deployment, distribution, or physical-device installation has been performed or is authorised. The Android package workflow may produce only a temporary-key CI validation artifact after its exact-head gate is satisfied. Physical-device profiling and acceptance remain owner-controlled.

## Remaining work

1. Complete current exact-head Godot 4.8 validation; fix demonstrated failures only.
2. Review lifecycle ordering, save failure behavior, legacy compatibility, offline policy, and bounded coordinator processing.
3. Complete inherited regressions and focused Gen31 tests on the final application/test source head.
4. Complete the protected final review phase and record exact source SHA + successful validation run.
5. Create the reviewed APK gate record and build/independently verify the temporary-key Gen31 Android debug APK.
6. Record the final evidence, limitations, and genuinely nonessential Gen32 deferred items.
