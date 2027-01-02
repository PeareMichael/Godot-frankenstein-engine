# Gen30 Android Debug APK Gate

validated_source_sha: f0590546acf0cf40dbb612662408464b2935a07f
validation_run_id: 53311009938

**Gate status:** APPROVED — temporary-key Android debug APK build and independent verification only.  
**Validated source:** `f0590546acf0cf40dbb612662408464b2935a07f`  
**Exact-head Godot 4.8 validation:** run `53311009938` — successful, all 31 steps on exact source head.  
**PR:** #38 — remains open, draft and unmerged.

## Final review checklist

- [x] Gen30 telemetry and persistence metrics compile and run in Godot 4.8.
- [x] Bounded frame-sample history, percentile reporting and startup timing are covered by the smoke regression.
- [x] Persistence save duration/size/failure counters and catch-up metrics are covered by the smoke regression.
- [x] Repeated pause/resume notifications, force-close/process restart, bounded catch-up, interrupted writes, last-valid-save recovery and corruption protection pass.
- [x] Full inherited Gen10–Gen29 Godot 4.8 regression passes on the validated source SHA.
- [x] Export preset version is `0.30.0` / versionCode `31`; package identity remains `com.pearemichael.godotfrankensteinengine`.
- [x] Minimum SDK 24, target SDK 35, GL Compatibility, ARMv7 and ARM64 remain configured.
- [x] Export path and temporary debug-key path are Gen30-specific.
- [x] APK workflow verifies exact validation run, unchanged application/test inputs, package identity/version, SDK levels, both ABIs, temporary debug signature, pinned model integrity, native libraries, source commit and APK checksum.
- [ ] Fresh APK artifact built and uploaded from the exact Gen30 gate head.
- [ ] Independent APK verification sidecars inspected after workflow completion.

## CI-only performance baseline

The headless Godot 4.8 CI sample is recorded in `GEN30_70_MINUTE_IMPLEMENTATION_PLAN.md`. It is not a physical Android performance result and does not establish Xperia L3 CPU, RSS, GPU, battery or thermal budgets.

## Protected boundaries

Authorised: build and verify a temporary Android debug APK using the generated CI-only debug key.

Not authorised: PR merge, production signing, release, publication, deployment or owner-device installation. Physical Xperia L3 installation, profiling and acceptance remain owner-controlled.

The gate workflow must confirm that the application, tests, export preset, plugins and assets are unchanged from the validated source SHA before packaging.

Build trigger record: final review and exact-head Godot 4.8 validation are complete. The approved CI-only temporary-key Android debug APK build and independent package verification may run from this documentation-only gate commit; application, tests, export preset, plugins and assets remain pinned to the validated source SHA above. Physical-device profiling and acceptance remain owner-controlled.
