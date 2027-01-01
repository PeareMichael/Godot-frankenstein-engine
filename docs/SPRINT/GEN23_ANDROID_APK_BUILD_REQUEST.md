# Gen 23 Android APK build request

This commit explicitly requests the Gen23 Android debug APK workflow for the current Gen23 branch head. It does not authorise merging, production signing, release, publication, deployment or installation.

Latest source head for the fresh Gen23 debug APK request: 25b87faabe87118362c732fefa22e4abb05eddbb. This marker is intentionally re-issued after the graphics and regression updates.

APK request re-issued after correcting the artifact upload path. Application source is unchanged from the fully passing regression head 25b87faabe87118362c732fefa22e4abb05eddbb; workflow fix commit: 348892f9c97d4f6331df683b7ac8b371e66443d0.

Gen23 packaging workflow has been upgraded to build and install the local AI Android plugin AAR, verify the embedded model and APK signature, and emit SHA-256 metadata. Android version: 0.23.0 (version code 24).
