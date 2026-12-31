# Gen 18 Implementation Sprint Closeout

**Status:** implementation fallback path delivered; CI verification is running for the final commit. Native local inference is explicitly deferred by the device-ABI gate.

## Delivered

- Versioned, bounded, provenance-labelled provider context built from the Gen17 cognitive core and current survival state. Context construction is read-only.
- Replaceable language-provider contract with response and failure signals.
- Deterministic offline fallback adapter. It defers response handling, calls Frank's existing Gen17 conversation method, supports request cancellation, and reports invalid context or unavailable-resident errors.
- Frank chat UI now routes ordinary conversation through the provider contract. Existing `give` and `teach` commands retain their validated deterministic paths. Superseded requests are cancelled and stale replies ignored.
- Gen18 provider contract tests cover deferred completion, request identity, cancellation and explicit errors.
- Android export remains version 0.18.0 / code 18; existing debug APK workflow remains in place.
- Godot validation workflow runs Gen11–Gen17 regressions plus Gen18 context and provider tests.

## Native local inference decision

The selected LiteRT-LM Kotlin Android plugin has not been integrated. The Xperia L3's installed ABI has not been verified, and the prepared evidence does not establish ARMv7 compatibility for the native runtime. In accordance with the approved plan, no arm64-only native dependency is forced into the build, Android minimum SDK is not raised, and existing ARMv7 app support is preserved.

This means Gen18 now has a working provider seam and deterministic offline conversation fallback, **not an on-device language model**. No cloud inference or model weights are used or bundled.

## Validation and APK evidence

Final commit under validation: `faf0c24ca24774726d552cb10dbd939758871c85`.

- Gen18 Android APK workflow run: [run 53018975108](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53018975108) — in progress at closeout authoring.
- Godot validation workflow run: [run 53018975135](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53018975135) — pending at closeout authoring.
- A prior APK build succeeded on the earlier implementation head; that artifact is not a substitute for the final-commit build.
- No final-commit APK artifact, signature verification, SHA-256 or regression pass is claimed until those runs complete.

## Protected boundaries

- Gen16 remains the accepted baseline; no owner acceptance of Gen17 or Gen18 is implied.
- No merge, production signing, release, publication, deployment, installation or owner acceptance.
- Device performance and native model compatibility remain unverified.
- The PR remains draft and unmerged.

## Follow-on requirement

A separate ABI-compatible local-runtime investigation is required before adding LiteRT-LM or another native inference engine. The future adapter must remain optional, asynchronous, replaceable and unable to mutate Frank's authoritative cognitive, survival or world state.
