# Android Build and Run

## Target
- Godot Engine 4.8, Compatibility renderer.
- Android-first; minimum physical-device target: Sony Xperia L3 / Android 8.1 (API 27).
- Landscape orientation; 60 FPS cap.
- Debug preset: `Android`; package ID: `com.pearemichael.godotfrankensteinengine`.
- ABIs: armeabi-v7a and arm64-v8a.

## Export
1. Open the project in Godot 4.8.
2. Install Godot's Android build template if required.
3. Configure Android SDK and Java SDK using **Project → Setup Android Build…** or Editor Settings.
4. Confirm the `Android` preset under **Project → Export**.
5. Export a debug APK to the preset path.

The GitHub Actions Android workflow exports a temporary debug-signed APK artifact. It is not a production release.

## Gen 2 touch controls
- Default movement: swipe by dragging on the left side of the screen.
- Camera look: drag on the right side of the screen.
- Visible on-screen D-pad buttons remain displayed while swipe is the active movement method.
- Jump, grab/drop and throw buttons remain displayed.
- Settings menu is available on-screen to switch the active movement method between swipe and D-pad.
- The selected movement mode is saved in `user://settings.cfg`; changing modes never hides the on-screen controls.

## Planet movement
The prototype uses a simple spherical collision body and gravity directed towards the planet centre. The player controller aligns its local up direction to the surface normal. This is an initial low-cost planet implementation, not a terrain or orbital simulation.

## Device acceptance
1. Download the Android debug artifact from the Gen 2 pull request's Actions checks.
2. Install it on the Xperia L3.
3. Verify launch, default swipe movement, visible D-pad/action buttons, camera look, settings persistence, jump and physics interactions.
4. Walk around the planet and check that gravity and orientation remain stable.
5. Check crashes, touch overlap, frame pacing, memory and thermal behaviour.

Physical-device installation/testing remains the owner's acceptance step. No production signing, release or deployment is configured.
