# Gen 24 Android APK Build Request

**Generation:** Gen 24  
**Branch:** `feature/gen24-mobile-world-quality`  
**Package:** `com.pearemichael.godotfrankensteinengine`  
**Version:** `0.24.0`  
**Version code:** `25`  
**Renderer:** Godot 4.8 GL Compatibility  
**Architectures:** ARMv7 and ARM64

Build a fresh Gen24 Android debug APK from this branch. Rebuild the existing local AI Android plugin AAR and include the pinned embedded model. Verify package name, version code/name, both ARM ABIs, APK signature, native libraries, embedded model SHA-256, APK size and APK SHA-256. Upload the APK and verification metadata as a GitHub Actions artifact.

This is a development/debug build only. Do not production-sign, release, publish, deploy or install it on the owner's device. The existing debug signing approach must not be represented as production signing. Gen16 remains the accepted baseline.

The workflow is explicitly triggered by a commit containing `[build-gen24-apk]` or by manual workflow dispatch.
