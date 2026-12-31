# Milestone 2 — Small Planet and Touch-First Controls

## Outcome
An installable Android increment that replaces the flat test floor with a small spherical planet and introduces swipe-first movement with visible on-screen controls.

## Included
- Low-cost spherical planet with collision.
- Radial gravity towards the planet centre.
- Player surface alignment and planet-relative movement.
- Default left-side swipe movement and right-side swipe camera look.
- On-screen D-pad, jump, grab/drop and throw buttons remain visible while swipe is active.
- On-screen settings menu to switch the active movement method between swipe and D-pad.
- Persistent local control-mode preference.
- Jump and existing grab/carry/drop/throw interactions retained.
- Android debug APK export and automated scene/control/interaction validation.

## Explicitly deferred
- High-detail terrain, procedural biomes or large-world LOD.
- Weather, seasons, water simulation or complex vegetation.
- Multiple planets, orbital mechanics or space travel.
- AI agents, navigation, survival, inventory, crafting and building.
- Production signing, release, merge, publication, deployment or device installation.

## Reuse-first research
Use Godot's built-in touch events, physics and scene systems for this first increment. The Cuberact Godot planet generator is a possible future reference, but its larger-scale generation/LOD features are unnecessary for this small prototype. Do not import it until licence, compatibility and Xperia L3 performance have been checked. A third-party joystick is unnecessary while the built-in touch-drag implementation meets the requirement.

## Acceptance
1. Godot 4.8 project import and scene smoke test pass.
2. Planet collision and player radial-up alignment are present.
3. Swipe movement and look are wired to distinct touch regions and swipe is the default.
4. On-screen D-pad/action buttons remain visible in both swipe and D-pad modes.
5. Settings switch between swipe and D-pad and persist the selection.
6. Jump and grab/carry/drop/throw tests pass.
7. One Android debug APK artifact is produced successfully.
8. Owner tests the APK on Xperia L3 / Android 8.1 before device acceptance is claimed.

## Approval boundary
Work remains on a separate Gen 2 feature branch and draft PR. Do not merge, production-sign, release, publish, deploy or install without explicit owner approval.
