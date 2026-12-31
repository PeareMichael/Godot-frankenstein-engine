# Gen 2 Sprint Workload — Small Planet Playable APK

## Target
Produce one Android debug APK for owner installation and testing on Xperia L3 / Android 8.1.

## Dependency-ordered workload
1. Establish a separate feature branch from the accepted Gen 1 prototype.
2. Replace the flat environment with a lightweight spherical planet and collision.
3. Implement radial gravity and align the first-person controller to the local surface normal.
4. Add left-side swipe movement and right-side swipe look.
5. Add a settings menu to select swipe or D-pad movement; persist the choice.
6. Preserve jump and physics-object interaction.
7. Expand automated tests for planet, control selection and interactions.
8. Configure CI to avoid duplicate APK builds from push and pull_request events.
9. Open a draft PR to trigger one validation workflow and one APK export workflow.
10. Inspect workflow results and correct any evidence-backed failures.

## Backup tasks
- Improve planet surface decoration without increasing dependency weight.
- Add touch sensitivity configuration.
- Improve settings touch target sizes.
- Add additional radial-gravity and surface-alignment tests.
- Fix Android export or archive validation failures.

## Boundaries
No production signing, merge, release, publication, deployment or phone installation without explicit approval. A successful debug APK is not physical-device acceptance.
