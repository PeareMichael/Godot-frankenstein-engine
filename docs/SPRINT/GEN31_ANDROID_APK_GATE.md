# Gen31 Android APK — Reviewed Build Gate

**Gate decision:** APPROVED for a temporary-debug-key CI validation APK only.  
**Review date:** 2027-01-02.  
**Working branch:** `feature/gen31-expandable-scientific-world-foundation`.  
**Draft PR:** #39; must remain open, draft and unmerged.

validated_source_sha: 8f9b81eb56f569d04a058901c60401756055714e
validation_run_id: 53317427638

## Exact-head evidence

- Godot 4.8 validation run `53317427638` completed successfully on the exact validated source SHA above; all 30 steps passed.
- Matching pull-request run `53317431449` also completed successfully on the same SHA.
- The Gen31 focused lifecycle test and full inherited suite passed, including the autonomous-resident recovery, Gen27 resource transaction, Gen28 navigation, and Gen26 separate-process persistence tests.
- The only commits after the validated source SHA before this gate are documentation-only updates to the Gen31 implementation plan and implementation log. The GitHub compare result confirms no changes to project, scripts, tests, add-ons, Android sources, assets, or export presets.

## Build scope

- Permit only the existing Gen31 Android debug APK workflow.
- Generate a temporary CI-only Android debug signing key; never use production signing credentials.
- Independently verify package identity, version/version code, min/target SDK, ARMv7 and ARM64 ABIs, debug certificate, embedded model/native assets, archive integrity, source commit and SHA-256.
- Preserve Godot 4.8, GL Compatibility, Android API 24 minimum, target SDK 35 and existing package identity.

## Protected boundaries

This gate does not authorise PR or branch merge, production signing, release, publication, deployment, distribution, or installation on the owner's physical device. No physical-device profiling or acceptance is performed by CI. The resulting APK is a validation artifact only; owner-device installation remains separately controlled by the owner.

**Gate condition:** the APK workflow must independently confirm this record, the successful exact-head validation run, and no changes to application/test/export inputs between `validated_source_sha` and the gate commit.
