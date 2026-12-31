# Gen 2 Sprint Status

## Goal
Deliver a playable Android debug APK with a small spherical planet, planet-relative movement, swipe controls and a simple settings menu. Minimum physical target: Sony Xperia L3 / Android 8.1 (API 27).

## Implemented in the Gen 2 branch
- [x] Separate branch from the Gen 1 prototype.
- [x] Low-cost spherical planet mesh and collision.
- [x] Player radial gravity and surface-relative orientation.
- [x] Left-side swipe movement and right-side swipe camera look.
- [x] Settings menu to switch between swipe and D-pad.
- [x] Local persistence for selected movement mode.
- [x] Jump and grab/carry/drop/throw code retained.
- [x] Six simple grabbable objects on the planet.
- [x] Automated checks expanded for planet, controls, settings and interactions.
- [x] Android APK workflow changed to run on pull requests/manual dispatch only, avoiding duplicate push + pull-request APK builds.

## Verification pending
- [ ] Godot 4.8 project import and script parsing on the Gen 2 branch.
- [ ] Main scene and planet smoke test.
- [ ] Touch/settings/interaction automated test.
- [ ] Android debug APK export and archive verification.
- [ ] Owner installation and physical Xperia L3 acceptance.

## Important limitation
The planet is a simple sphere with basic surface patches. This is not yet a detailed procedural world. Automated CI evidence does not establish physical-device performance or acceptance.

## Approval boundary
No merge, production signing, release, publication, deployment or device installation has occurred.
