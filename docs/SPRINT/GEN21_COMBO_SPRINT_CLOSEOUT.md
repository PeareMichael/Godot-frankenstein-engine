# Gen21 Combo Sprint — Closeout

**Status:** Implementation and CI delivery complete; owner-device installation and visual acceptance remain with the owner.
**Plan:** [GEN21_COMBO_SPRINT_PLAN.md](GEN21_COMBO_SPRINT_PLAN.md)
**Draft PR:** https://github.com/PeareMichael/Godot-frankenstein-engine/pull/26
**Branch:** feature/gen21-embodied-intelligence-avatar-rebuild
**Accepted baseline:** Gen16.
**Sprint allocation:** 60 minutes (10 audit, 15 avatar, 15 cognition, 10 integration/tests, 10 deep review).

## Delivered

### Frank's avatar
- Added brows and a shaped nose to the existing Frankenstein face, retaining his visible eye and bolt details.
- Added coat lapels, contrasting vest, buttons, belt and buckle to give Frank a more coherent character silhouette.
- Added expression states (curious, focused, content, concerned and sleepy) driven by the resident's actual activity and need levels.
- Added activity-specific head, torso and arm poses for exploration, approaching people/objects, carrying, gathering, eating, drinking, survival seeking and sleeping/resting.
- Exposed a small visual-state inspection method for automated regression tests.

### Cognitive system
- Added a bounded, persistent decision history with candidate count, selected action, score and a short reason.
- Added evidence-weighted action ranking using priority/urgency, feasibility, novelty/curiosity, risk and smoothed prior success/failure reliability.
- Routed survival-goal selection through the shared cognitive core.
- Routed curiosity-driven object investigation, material experimentation and exploration through the same selection mechanism.
- Recorded material-experiment outcomes so future choices can be influenced by success or failure.
- Preserved existing grounded knowledge, episodic experiences, dialogue context, offline fallback and optional local language-provider boundary.

### Tests and package
- Added `tests/gen21_embodied_intelligence_test.gd` covering action selection, urgency, risk, experience learning, decision persistence and activity-linked avatar expressions.
- Updated the legacy smoke-test package assertion from Gen20's package version to Gen21's.
- Added a dedicated Gen21 Android build workflow.
- Android package version: **0.21.0**, version code **22**.
- Package ID: `com.pearemichael.godotfrankensteinengine`.
- Both ARM64 and ARMv7 native ABIs are included.
- The pinned LiteRT-LM model is present in the APK and its SHA-256 was verified.

## Verification evidence

### Godot 4.8 full validation
- Run: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53199924364
- Source head: `e7b03d8e8e29325d4964a11b06a0fb4b41bc9d62`.
- Result: **SUCCESS**.
- Passed project import, main-scene startup, full smoke/interaction checks, Gen16 survival, Gen17 cognitive, Gen18 provider, Gen19 resource-only world, Gen20 discovery/survival and Gen21 cognitive/avatar tests.

### Fresh Gen21 Android APK
- Run: https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53199595174
- APK build source: `5763996f4ad045a6d962a8dd31cad809f7d1efed`.
- Current branch head is `e7b03d8e8e29325d4964a11b06a0fb4b41bc9d62`; comparison confirms the only later change is the smoke-test expectation update. Runtime source in the APK is identical to current branch runtime source.
- Artifact: [Gen21-Godot-Frankenstein-Engine-Android](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53199595174/artifacts/18425442002).
- Artifact ID: `18425442002`; ZIP size: `197,364,916` bytes; ZIP SHA-256: `8ad0971fd6fd8c0ac0abab68ee5fffbcaeb9646e5e0b58a255163034ca63320b`.
- APK file: `Gen21-Godot-Frankenstein-Engine.apk`.
- APK size: `301,733,264` bytes.
- APK SHA-256: `ea18f708add2a8577d807e50e467dcf1126cf9503e69fcb8e0363e5b8cb4ddbb`.
- APK signature: verified with APK Signature Scheme v2.
- Model SHA-256: `ccdc5c85735743f081b7d44ca309cab569f76c0f2f0e8e163449a63721969c37` — verified.
- Artifact expiry: 2027-01-31.

## Deep-review limitations

- The avatar is still a lightweight procedural model. This sprint adds detail and state-driven poses/expressions; it does not include a bespoke artist-authored high-fidelity mesh, facial blend-shape rig or motion-capture animation set.
- The cognitive system is a bounded, explainable decision controller with persisted evidence and learned action-outcome weighting. It is not human-level general intelligence and does not claim open-ended causal reasoning.
- Local model inference remains an optional language capability; the deterministic cognitive and survival systems remain authoritative.
- CI export and signature verification do not prove Xperia L3 runtime performance, memory/thermal behaviour or the owner's visual acceptance.
- The APK is temporary CI debug-signed. It may not update an already-installed package signed with a different key; a signature mismatch may require uninstalling the older test build before installing this one.
- No device installation was performed.

## Final status and protected boundaries

**Gen21 implementation and CI delivery: 100% complete.** Owner-device installation and acceptance are separate pending steps.

- Gen16 remains the accepted baseline.
- Gen20 remains unmerged and preserved.
- Gen21 PR #26 remains open and draft.
- No merge, production signing, release, publication, deployment or installation was performed.
