# Gen32 Deferred-Work Register

**Status:** Open; reviewed during Gen32 preparation on 2027-01-02.  
**Rule:** Every item is a candidate for consolidation only while nonessential. Correctness, data integrity, security, build integrity, Android compatibility and feature-critical work are never deferred. An item is closed only with the evidence recorded below.  
**Gen31 baseline:** Do not edit validated Gen31 application/test source `8f9b81eb56f569d04a058901c60401756055714e`.

## Priority legend

- **P0:** correctness, data integrity, security, build integrity or required Android compatibility; must be fixed before affected acceptance.
- **P1:** demonstrated reliability/maintenance issue with low risk; address after the fruit-bush critical path.
- **P2:** non-blocking tooling/deprecation/diagnostic maintenance; only address if time and compatibility evidence permit.
- **P3:** optional improvement; explicitly parked until a later generation.

## Carried forward from Gen28 workflow evidence

| ID | Priority | Observed item | Why it was deferred | Closure evidence / reclassification |
|---|---|---|---|---|
| G32-M01 | P2 | Godot export reports `ERROR: No project icon specified`, while APK manifest has Android mipmap icon resources and artifact verification passes. | Export metadata/config inconsistency; no APK integrity failure demonstrated. | Set/verify intended project icon; clean export; inspect launcher icon densities; diagnostic absent. Reclassify P0 if packaged icon is actually missing/broken. |
| G32-M02 | P1 | Android export shutdown emits `EditorSettings not instantiated yet`, scan-thread-aborted and ObjectDB leak diagnostics after export completion. | Export completed; APK signature, package, model, ABI and checksum checks passed. | Reproduce pinned Godot 4.8; attribute diagnostics to project vs exporter; fix project-owned leaks and prove clean shutdown where feasible. P0 if export integrity is compromised. |
| G32-M03 | P1 | Inherited Gen27 resource-transaction test exits with two ObjectDB instances leaked despite assertions passing. | Non-failing test cleanup warning. | Focused verbose leak run; identify owners; deterministic teardown; no project-owned leaked instances. |
| G32-M04 | P2 | Navigation warns that `agent_height` is ceiled and `agent_max_climb` floored to voxel `cell_height` units. | Navigation/action scenarios pass; no demonstrated route failure. | Review Godot 4.8 quantisation, choose intentional values, document tolerances, rerun obstacle/reachability suite. Never weaken collision or route safety to silence warning. |
| G32-M05 | P2 | Gradle 8.14.3 emits Kotlin Gradle Plugin deprecation and Gradle 9 incompatibility warnings. | Pinned toolchain builds and verifies APK. | Run `--warning-mode all`; inventory exact deprecations; check Kotlin/Android plugin compatibility; upgrade in controlled branch; prove reproducible APK. |
| G32-M06 | P2 | GitHub Actions reports `actions/setup-java@v4` deprecated and Node 20 actions moving to Node 24; checkout, setup-java, upload-artifact and android-actions/setup-android implicated. | Workflows completed successfully. | Check supported action majors and Node 24 compatibility; update deliberately; run full Godot + Android workflows. |
| G32-M07 | P3 | Node tooling emits deprecated `punycode` and legacy `url.parse()` warnings. | Tooling dependency warnings did not affect workflow success. | Attribute to action/dependency; update upstream where supported; prove CI remains green. |

Source handoff: `docs/SPRINT/GEN28_ACCEPTANCE_HANDOFF_AND_GEN32_DEFERRED_WORK.md`.

## Gen30–Gen31 follow-up audit

| ID | Priority | Candidate | Why not blocking now | Closure evidence |
|---|---|---|---|---|
| G32-M08 | P1 | Review Gen30 persistence/runtime instrumentation for diagnostic completeness and bounded overhead. | Gen30 exact-head CI and Android build passed; owner-device profiling is separate. | Confirm counters are bounded, no per-frame unbounded allocations, snapshot telemetry remains observational, and tests cover reset/restart semantics. |
| G32-M09 | P1 | Verify Android 8.1 / API 27 compatibility on the actual minimum phone when owner has the device available. | CI cannot substitute for Xperia L3 physical acceptance; currently no device installation authorised. | Owner-controlled installation and tests for startup, rendering, touch, save/restart, CPU/RAM, thermals and stability. No claim before owner supplies evidence. |
| G32-M10 | P2 | Review APK size and duplicate native payloads, especially LiteRT-LM arm64-only JNI with ARMv7 deterministic fallback. | Current APK build and ABI checks pass; size optimisation is not required to make the deliverable function. | Compare package contents and per-ABI payloads; only remove bytes with proof that fallback and model/runtime contracts remain intact. |
| G32-M11 | P2 | Review CI workflow duplication, branch triggers and stale generation-specific workflow entries. | Gen31 validation and APK workflows passed; broad workflow rewrite could destabilise the release path. | Map workflow triggers, avoid duplicate push/PR builds, preserve exact-head gates, run all affected workflows. |
| G32-M12 | P2 | Improve automated visual structure checks for procedural environment objects beyond current smoke assertions. | No current functional defect demonstrated outside the fruit-tree taxonomy correction, which is Gen32 P0 scope. | Deterministic scene inventory and geometry assertions with low overhead; no brittle pixel snapshots. |
| G32-M13 | P3 | Broad cleanup/refactor of older scripts and long files. | Not needed for Gen32 deliverable; high regression risk and low visible value. | Separate scoped proposal with baseline tests and measurable maintenance benefit. |

## Gen32 critical-path item (not deferrable)

| ID | Priority | Work | Acceptance |
|---|---|---|---|
| G32-C01 | P0 | Replace fruit-producing tree representation with a low-growing fruit bush; canonical `fruit_bush` lifecycle identity; preserve legacy `fruit_tree` save/registry compatibility; preserve separate wood `harvest_tree`. | Visual, interaction, lifecycle, idempotent migration, stock/deadline persistence, failure rollback and inherited regression evidence all pass. |

## New findings

No new Gen32 implementation findings have been confirmed yet. Add each finding with:
- source commit/workflow/test and reproducible log or code location;
- severity and user impact;
- dependency and estimated implementation cost;
- reason it cannot be safely closed in the current sprint;
- exact closure test/evidence;
- explicit reassessment date/generation.

## Deferral governance

1. A warning is not automatically a defect; reproduce and attribute it.
2. A passing workflow does not make an unexamined warning harmless; preserve the evidence and inspect its source.
3. Do not spend the fruit-bush critical path on broad toolchain upgrades or cosmetic cleanup.
4. If any deferred item is shown to cause save loss, duplicate inventory/world state, unsafe action, crash, exploitable input, invalid APK, or Android 8.1 incompatibility, reclassify it P0 and address it before the affected build/acceptance.
5. Never close an item by deleting its test, weakening an assertion, hiding a warning, or changing the baseline without evidence.
