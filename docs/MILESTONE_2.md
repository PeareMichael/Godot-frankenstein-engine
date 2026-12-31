# Milestone 2 — Small Planet and Touch-First Controls

## Outcome
An installable Android increment that replaces the flat test floor with a small spherical planet and adds a simple swipe-first control scheme.

## Included
- Low-cost spherical planet with collision.
- Radial gravity towards the planet centre.
- Player surface alignment and planet-relative movement.
- Left-side swipe movement and right-side swipe camera look.
- Settings menu to switch between swipe and D-pad movement.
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
3. Swipe movement and look are wired to distinct touch regions.
4. Settings switch between swipe and D-pad and persist the selection.
5. Jump and grab/carry/drop/throw tests pass.
6. One Android debug APK artifact is produced successfully.
7. Owner tests the APK on Xperia L3 / Android 8.1 before device acceptance is claimed.

## Approval boundary
Work remains on a separate Gen 2 feature branch and draft PR. Do not merge, production-sign, release, publish, deploy or install without explicit owner approval.
