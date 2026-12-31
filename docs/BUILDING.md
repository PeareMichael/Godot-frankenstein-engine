# Android Build and Run

## Target
- Godot Engine 4.8.
- Android-first; minimum physical-device target: Sony Xperia L3 / Android 8.1 (API 27).
- Compatibility renderer.
- Debug APK preset: `Android`.
- Package ID: `com.pearemichael.godotfrankensteinengine`.
- Uses Godot's default minimum SDK; the Xperia L3 target runs Android 8.1 / API 27.
- ABIs: armeabi-v7a and arm64-v8a.

## Configure Godot for Android export
1. Open the project in Godot 4.8.
2. Use **Project → Install Android Build Template** if the editor reports that templates are missing.
3. In Godot 4.8, use **Project → Setup Android Build…** to install/configure the Android and Java SDKs automatically, or configure their paths in Editor Settings.
4. Open **Project → Export** and confirm the `Android` preset is present.
5. Confirm the editor's Android SDK path and Java SDK path are configured. Do not put signing passwords or keystores in the repository.
6. Export a **debug APK** to `build/android/GodotFrankensteinEngine-debug.apk`.

The preset is a debug configuration, not a production release configuration. Export still requires the Godot 4.8 Android export template and a working Android SDK/JDK setup on the machine performing the export.

## Install and test
1. Transfer the debug APK to the Xperia L3.
2. Install it using Android's normal package installer (allow installation from the chosen file source if prompted).
3. Launch in landscape and verify startup, movement D-pad, right-side touch-look, jump, grab/carry/drop and throw. The prototype caps the frame rate at 60 FPS.
4. Check for crashes, touch overlap, slowdowns, thermal rise and memory pressure during a short session.
5. Record the Android version, device ABI, APK version and test results before claiming device acceptance.

Physical-device installation/testing has not yet been performed. No release signing or production distribution is configured.

## Touch controls
- Directional buttons at the lower-left: move.
- Drag on the right side: look.
- JUMP: jump.
- GRAB: grab or drop a physics object.
- THROW: throw the held object.

The touch HUD is created when Godot reports touchscreen availability. Desktop keyboard/mouse input remains a development fallback only.

## Current prototype limits
- The touch controls are an initial D-pad/action-button implementation, not a polished virtual joystick.
- The environment is generated from primitive meshes at runtime.
- There is no save system, AI, navigation, crafting or procedural terrain yet.
