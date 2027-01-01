# Gen 25 Consolidated Baseline — Android APK Build Request

Build a fresh Android debug APK from the exact head of `feature/gen25-consolidated-working-baseline`.

Required verification:
- Godot 4.8 Android export completes and produces a non-empty APK.
- APK signature verification passes.
- Package ID is `com.pearemichael.godotfrankensteinengine`.
- Version name is `0.25.0`; version code is `26`.
- Both `arm64-v8a` and `armeabi-v7a` are present.
- Embedded LiteRT-LM model and native runtime libraries are present.
- Embedded model SHA-256 matches the pinned model digest.
- APK checksum, size and artifact upload are recorded.

This is a CI debug test build only. It does not authorise production signing, release, publication, deployment, owner-device installation or baseline promotion.
