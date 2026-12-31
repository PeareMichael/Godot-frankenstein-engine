# Building and Running

## Requirements
- Godot Engine 4.8
- No third-party assets or plugins are required.

## Run
1. Clone this repository and check out `feature/first-playable-prototype` (or the reviewed PR branch).
2. Open the repository folder in Godot 4.8.
3. Allow the editor to import the project.
4. Press F6 only if a scene is selected; otherwise press F5 to run the configured main scene.

## Controls
- WASD: move
- Mouse: look around
- Space: jump
- E: grab or drop a nearby physics object
- Q or left mouse button: throw the held object
- Escape: release the mouse; click the window to recapture it

## Android export
The project uses the Godot Compatibility renderer and contains no external assets. An Android APK still requires a configured Godot 4.8 Android export template and Android SDK/JDK environment. Android packaging and device validation are not claimed by this prototype commit.

## Known prototype limits
- Desktop keyboard/mouse input only; touch controls are not implemented yet.
- The environment is generated from primitive meshes at runtime.
- There is no save system, AI, navigation, crafting, or procedural terrain yet.
