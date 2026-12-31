# Gen 13 — Deep Review & Fixes

## Sprint intent

Source-only stabilisation of the Gen 12 survival foundation. This generation does not export an APK and does not authorize merge, signing, release, publication, deployment, or device installation.

Base: `feature/gen12-basic-needs-resources-inventory`  
Working branch: `feature/gen13-deep-review-fixes`  
Pull request: #15 (draft)

## Implemented in this sprint

- [x] Pause stamina depletion during the sleep state.
- [x] Capture stamina on entering sleep and restore exactly five percentage points, bounded by the 100% maximum.
- [x] Replace Frank's direct water inventory grant with a pond interaction that checks actor distance and inventory capacity.
- [x] Keep freshwater collection independent of fishing-rod ownership and fish stock.
- [x] Expose freshwater collection as an available pond action in Frank's world observations.
- [x] Bound stackable inventory items to 99 and non-stackable tools to one.
- [x] Clamp and validate inventory snapshot values during restoration.
- [x] Report ConfigFile save failures rather than silently ignoring them.
- [x] Add cooldowns when food or water cannot be found.
- [x] Add a travel watchdog that abandons stalled food, water, or rest journeys and retries after a cooldown.
- [x] Prioritise active needs by estimated time to critical threshold.
- [x] Consume carried water when available rather than making an unnecessary pond trip.
- [x] Expand smoke tests for exact sleep recovery, freshwater interaction range and perception, inventory stack bounds, inventory restoration, Gen 11 schema-v1 migration, competing need priorities, and stalled-travel recovery.

## Validation status

- [ ] Godot 4.8 import and resource validation.
- [ ] Main-scene startup smoke test.
- [ ] Full Gen 12 survival and Gen 11/10/9/8/7 regression smoke test.
- [x] Final source-diff review completed; automated runtime validation remains outstanding.

The repository's validation workflow is configured for pull requests touching `scripts/**` or `tests/**`, and a Gen 13 branch-push trigger was added to request validation directly. GitHub has returned no workflow run and no commit status for the latest branch head despite those triggers. The changes are therefore not claimed as CI-verified; Godot 4.8 runtime validation remains blocked/unconfirmed.

## Explicitly not completed / deferred

- [ ] Visual polish of Frank's animations, speech bubble, needs display, and inventory presentation.
- [ ] Android performance profiling and memory/thermal assessment.
- [ ] Owner-device verification on the Xperia L3.
- [ ] Extended unattended survival test on physical hardware.

These are deferred rather than represented as completed. No APK has been built by Gen 13.
