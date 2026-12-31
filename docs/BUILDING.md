# Building and Running

## Requirements
- Godot Engine 4.8
- No third-party assets or plugins are required.

## Run
1. Clone this repository and check out `feature/first-playable-prototype` (or the reviewed PR branch).
2. Open the repository folder in Godot 4.8.
3. Allow the editor to import the project.
4. Press F6 only if a scene is selected; otherwise press F5 to run the configured main scene.

## Desktop controls
- WASD: move
- Mouse: look around
- Space: jump
- E: grab or drop a nearby physics object
- Q or left mouse button: throw the held object
- Escape: release the mouse; click the window to recapture it

## Touchscreen controls
- Directional buttons at the lower-left: move
- Drag on the right side of the screen: look
- JUMP: jump
- GRAB: grab or drop a physics object
- THROW: throw the held object

The touch HUD appears when Godot detects a touchscreen.

## Android target
The project uses Godot's Compatibility renderer and has no external asset dependencies. Xperia L3 / Android 8.1 is the compatibility target carried by the project plan. An APK still requires a configured Godot 4.8 Android export template and Android SDK/JDK environment. Android packaging and physical-device validation are not claimed by this prototype commit.

## Known prototype limits
- The touch controls are an initial D-pad/action-button implementation, not a polished virtual joystick.
- The environment is generated from primitive meshes at runtime.
- There is no save system, AI, navigation, crafting, or procedural terrain yet.
