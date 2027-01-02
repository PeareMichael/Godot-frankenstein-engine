# Gen 28 Acceptance Handoff and Gen32 Deferred Maintenance Register

**Recorded:** 2027-01-02  
**Gen28 result:** 100/100 technical acceptance — passed  
**PR:** [#35 — Gen 28: Autonomous Navigation and Action Reliability](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/35)  
**Branch:** `feature/gen28-autonomous-navigation-action-reliability`  
**Verified application/build source head:** `8e34fd4ea48f3c1b837f61631615d1b2f798f645`

## Owner-facing acceptance decision

Gen28 has met its 100-point technical acceptance model on the source head above. This is a CI- and artifact-evidence-based technical acceptance decision, not a claim of owner-device acceptance or production readiness.

The following evidence passed on the exact source head:

- Godot 4.8 PR validation run [53297303510](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53297303510): completed successfully.
- Godot 4.8 push validation run [53297298823](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53297298823): completed successfully.
- Android APK workflow [53297298867](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53297298867): completed successfully; Android APK job succeeded and artifact upload completed.
- Focused supported-action outcome matrix: 39 cases covering success, failure and interruption passed.
- Navigation evidence: production-world bake, native obstacle routing/traversal, local steering fallback and blocked-corridor safety passed.
- Persistence evidence: separate-process save/load and action restore/revalidation/cancellation tests passed.
- Inherited Gen16–Gen27 regression suite passed.

The 100-point model is fully credited as follows:

| Acceptance area | Points |
|---|---:|
| Canonical action record and lifecycle | 15/15 |
| Target validation, reachable navigation and collision/interaction constraints | 20/20 |
| Stuck detection, bounded recovery and stale-target handling | 15/15 |
| Authoritative action outcomes and side-effect safety | 15/15 |
| Save/load, interruption and safe resume/cancel | 10/10 |
| Truthful HUD and diagnostics | 5/5 |
| Focused scenarios and inherited Gen16–Gen27 regression | 10/10 |
| Exact-head Android APK and independent artifact verification | 10/10 |
| **Total** | **100/100** |

No acceptance credit is based solely on code inspection. The exact-head CI and APK evidence above is the basis for this closeout.

## Android validation artifact

- Artifact: [Gen28 Android debug APK — workflow artifact 18464863527](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53297298867/artifacts/18464863527)
- ZIP SHA-256: `984a014c2dad03354f7278921f36063262c9c03f64d5cb67b5941b6873deff76`
- APK SHA-256: `e70fe196f5b2e57c40cf0e6505fc20079304630510b6a0767f4b50e497a21196`
- Embedded source commit: `8e34fd4ea48f3c1b837f61631615d1b2f798f645`
- Package: `com.pearemichael.godotfrankensteinengine`
- Version: `0.28.0`, versionCode `29`
- SDK: min 24, target 35, compile 36
- ABIs: `arm64-v8a` and `armeabi-v7a`
- Signature: valid APK v2 signature using a temporary CI-generated Android debug certificate (`CN=Android Debug`); **not production-signed**.
- Embedded LiteRT-LM model SHA-256: `ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37`.

The artifact ZIP digest, APK digest, embedded checksum, source SHA, package/version metadata, signature, model digest and required ABI/native-library entries were independently checked. The artifact is a validation/debug build and is not a production release.

## Remaining owner-controlled acceptance

The automated technical gate does not replace owner-controlled physical-device acceptance. The owner may install and test the debug APK separately, including visual/gameplay behaviour, device compatibility, performance and thermal behaviour. No device installation has been performed as part of this closeout.

## Gen32 deferred-work register — non-blocking maintenance

These items were observed in successful Gen28 workflow logs. They did not fail the Gen28 acceptance gates and are recorded for Gen32 consolidation rather than expanding Gen28 after its verified acceptance. They are maintenance follow-ups, not hidden Gen28 acceptance failures.

| ID | Observed item | Why deferred | Gen32 closure evidence |
|---|---|---|---|
| G32-M01 | Godot export reports `ERROR: No project icon specified`, although the resulting APK manifest contains Android mipmap icon resources and artifact verification succeeds. | Export metadata/configuration inconsistency; no APK integrity or upload failure demonstrated. | Set/verify the intended project icon in project settings, run a clean Android export, inspect packaged launcher icons on supported densities and confirm the diagnostic is gone. |
| G32-M02 | Godot shutdown reports `EditorSettings not instantiated yet` for `export/android/shutdown_adb_on_exit`, plus `Scan thread aborted...` and one ObjectDB instance leaked at exit in the APK job. | Shutdown diagnostics occur after the export reports completion; APK independently passes signature, metadata, checksum, model, ABI and upload checks. | Reproduce with the pinned Godot 4.8 export environment; identify whether these are editor/exporter lifecycle diagnostics or project-owned resources; remove project-owned leaks and verify clean shutdown where feasible. |
| G32-M03 | Inherited Gen27 resource-transaction regression exits with two ObjectDB instances leaked despite passing its assertions. | Non-failing inherited-test cleanup warning; not a Gen28 functional failure. | Run the focused test with verbose leak diagnostics, identify owners, add deterministic teardown and confirm no leaked instances. |
| G32-M04 | Navigation configuration warns that `agent_height` is ceiled and `agent_max_climb` is floored to `cell_height` voxel units. | Navigation and obstacle scenarios pass; warning concerns quantisation/precision rather than a demonstrated route failure. | Review Godot 4.8 navigation parameter quantisation; choose cell/agent values intentionally, document tolerances, and rerun production-world obstacle and reachability tests. Do not trade away collision or route safety to silence the warning. |
| G32-M05 | Android build uses Gradle 8.14.3, which emits a Kotlin Gradle Plugin deprecation warning; Gradle also reports deprecated features incompatible with Gradle 9.0. | Pinned toolchain built and verified the APK successfully; upgrading during Gen28 closeout would add avoidable build risk. | Inventory the individual Gradle deprecations with `--warning-mode all`, check Kotlin/Android plugin compatibility, upgrade in a controlled branch and prove reproducible APK verification. |
| G32-M06 | GitHub Actions reports `actions/setup-java@v4` deprecated and Node.js 20-based actions being forced to Node.js 24; checkout, setup-java, upload-artifact and android-actions/setup-android are implicated. | Workflows completed successfully; action/runtime migration is independent maintenance. | Check supported current action major versions and Node 24 compatibility, update pinned actions deliberately, then run the full Godot and Android workflows. |
| G32-M07 | Node dependency/runtime logs include deprecated `punycode` and legacy `url.parse()` warnings. | Warnings originate in tooling dependencies and did not affect workflow success; no application runtime defect was demonstrated. | Attribute each warning to its action/dependency, update upstream dependency versions where supported, and confirm the warnings disappear without breaking CI. |

**Deferral rule:** Gen32 must not treat these records as permission to defer correctness, security, build integrity, Android compatibility, persistence, or required regression work. Each item closes only with the evidence listed above; if investigation shows a functional/security/build-integrity defect, reclassify it as blocking and address it before the affected deliverable is accepted.

## Protected boundaries and handoff state

- PR #35 remains **open, draft and unmerged**.
- No merge, production signing, release, publication, deployment or installation was performed or authorised.
- The production signing identity has not been changed.
- Gen28's technical result remains 100/100; this documentation records the evidence and maintenance backlog without changing application code.
- Owner next step, if desired: review the handoff, then independently decide whether to install the debug APK and perform physical-device acceptance. A separate explicit approval is required for any protected repository or release action.
