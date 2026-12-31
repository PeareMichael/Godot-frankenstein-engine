# Gen 18 Implementation Sprint Closeout

**Status:** provider foundation and deterministic offline fallback delivered; final CI and Android debug APK build passed. Native local inference remains explicitly deferred by the device-ABI compatibility gate.

## Delivered

- Versioned, bounded, provenance-labelled provider context built from the Gen17 cognitive core and current survival state. Context construction is read-only and capped at 1,800 characters.
- Replaceable language-provider contract with response and failure signals.
- Deterministic offline fallback adapter. It defers response handling, calls Frank's existing Gen17 conversation method, supports request cancellation, and reports invalid context or unavailable-resident errors.
- Frank chat routes ordinary conversation through the provider contract. Existing validated `give` and `teach` commands retain their deterministic paths. Superseded requests are cancelled and stale replies ignored.
- Gen18 provider contract tests cover deferred completion, request identity, cancellation and explicit errors.
- Android export remains version 0.18.0 / version code 18.
- Godot validation runs Gen11–Gen17 regressions plus Gen18 context and provider tests.

## Final validation evidence

Final implementation commit: `a795aa0e2f799020041170cf0843a9f7c4f0ff42`.

- **Android debug APK build and artifact upload passed:** [workflow run 53019152756](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53019152756).
- **Godot 4.8 push validation passed:** [workflow run 53019152757](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53019152757).
- **Godot 4.8 pull-request validation passed:** [workflow run 53019159595](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53019159595).
- APK artifact: [Gen18 Android APK](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53019152756/artifacts/18352201782), 55,209,641 bytes (about 55.2 MB), temporary debug-signed. Artifact expires 30 January 2027.
- APK SHA-256: `04a45616a7dbcc1db9bcbe8b8b2a2686e1bba16f7fd663378d932892b649d7`.
- Artifact ZIP SHA-256: `51cac7c40abf3a838f4104f8adb612f15dd48c53ba236818fcf882d66f8e9776`.
- APK signature verification succeeded with v2 and v3 schemes. The export logged a non-fatal missing-project-icon warning; it did not prevent export, signature verification or artifact upload.

## Native local inference decision

The selected LiteRT-LM Kotlin Android plugin has not been integrated. The Xperia L3's installed ABI has not been verified, and the prepared evidence does not establish ARMv7 compatibility for the native runtime. In accordance with the compatibility gate, no arm64-only native dependency was forced into the build, Android minimum SDK was not raised, and existing ARMv7 app support was preserved.

Gen18 therefore delivers a working provider seam and deterministic offline conversation fallback, **not an on-device language model**. No cloud inference or model weights are used or bundled. The APK build proves exportability, not owner-phone compatibility or performance.

## Protected boundaries

- Gen16 remains the accepted baseline; no owner acceptance of Gen17 or Gen18 is implied.
- PR #22 remains open, draft and unmerged.
- No production signing, release, publication, deployment, installation or owner acceptance has occurred.
- Device performance and native model compatibility remain unverified.

## Follow-on requirement

A separate ABI-compatible local-runtime investigation is required before adding LiteRT-LM or another native inference engine. The future adapter must remain optional, asynchronous, replaceable and unable to mutate Frank's authoritative cognitive, survival or world state.
