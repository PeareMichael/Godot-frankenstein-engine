# Gen29 Android Debug APK Gate

**Gate status:** APPROVED — debug APK build only  
**Validated application SHA:** `8eaa15b34b3ca57c11ff2c327ceacad482e3127e`  
**Exact-head Godot 4.8 validation:** run `53304302259` — completed successfully  
**PR:** #37 — remains open, draft and unmerged.

## Final review checklist

- [x] Gen29 implementation and deep review complete.
- [x] Exact-head Godot 4.8 import, main-scene smoke, Gen29 dedicated tests and full inherited Gen10–Gen28 regression passed on the validated application SHA.
- [x] Canonical terminal action learning is idempotent and requires resident-verified success; unverified success is rejected; cancellation remains inconclusive.
- [x] Decision traces preserve originating action identity, evidence provenance/confidence/relevance, ranked candidate scores/reasons and terminal learning state.
- [x] Evidence and candidate retrieval/history are bounded and deterministic.
- [x] Provider/model output is capped as low-confidence dialogue memory; provider context is read-only.
- [x] Cognitive persistence, cooldown restart recovery, legacy snapshot compatibility and Gen26 separate-process persistence are verified.
- [x] Android export metadata reviewed: package `com.pearemichael.godotfrankensteinengine`, version `0.29.0`, versionCode `30`, min SDK `24`, target SDK `35`, ARMv7 and ARM64, GL Compatibility.
- [x] APK workflow uses a temporary CI debug key only; manual dispatch is disabled to prevent bypassing the reviewed gate.
- [x] APK workflow independently checks package identity/version, min/target SDK, ABIs, debug signature, pinned model hash/size, required native libraries, exact build commit and APK SHA-256.
- [x] Compared the branch after validated SHA `8eaa15b34b3ca57c11ff2c327ceacad482e3127e`: only Gen29 sprint/handover documentation changed. This gate commit is documentation-only; application code remains unchanged.

## Build instructions

The commit carrying this gate includes `[build-gen29-apk]`, which is the sole automatic packaging trigger. Build the Gen29 Android debug APK from the reviewed branch head and retain the uploaded verification evidence.

Required artifact checks:

1. Package identity and `0.29.0` / versionCode `30`.
2. min SDK 24 and target SDK 35.
3. ARMv7 and ARM64 native architectures and expected plugin libraries.
4. Temporary Android Debug certificate; no production signing identity.
5. Pinned SmolLM2 model size and SHA-256.
6. APK source commit, file size and APK SHA-256.
7. Uploaded APK and all verification sidecar files.

## Scope and boundaries

Authorised: CI build and verification of a temporary-key-signed Android debug APK.

Not authorised: PR merge, production signing, release, publication, deployment or owner-device installation. Physical-device installation and acceptance remain owner-controlled.

Do not award the final 10 Gen29 acceptance points until the APK artifact and every required verification item above pass.