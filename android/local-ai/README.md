# Gen 19 Android local-AI bridge

This is a Godot Android Plugin v2 proof of concept for the Gen19 local model runtime.

## Pinned toolchain

- Java 17
- Gradle 8.14.3
- Android Gradle Plugin 8.13.2
- Kotlin 2.4.0 (selected to read LiteRT-LM 0.20.x Kotlin metadata)
- Godot Android library 4.8.0.stable
- LiteRT-LM Android 0.20.1
- minSdk 24 (the target Xperia L3 runs API 27)

## Build and evidence

The `.github/workflows/gen19-android-plugin-spike.yml` workflow resolves the complete runtime graph, compiles the plugin, and inventories JNI shared libraries in resolved AARs. It does not yet claim model packaging or inference.

The official LiteRT-LM Android integration guidance says the model file should live outside the APK and not in `assets/`. Gen19's single-APK requirement conflicts with that guidance, so APK-contained model bytes and private-storage extraction remain a mandatory experimental feasibility gate. No external download or Play AI Pack is accepted as a substitute.

The generated plugin AAR is copied to `addons/FrankensteinLocalAI/bin/{debug,release}` by the eventual Android export workflow; generated binaries are not committed.
