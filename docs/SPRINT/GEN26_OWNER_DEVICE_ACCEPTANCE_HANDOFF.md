# Gen 26 — Owner Device Acceptance Handoff

**Status:** CI closeout is 95/100 evidence points. The remaining 5 points require owner-device acceptance and are deliberately not claimed by CI.

## Verified CI foundation

- Latest branch head before this handoff: `b600c8fcac0c8b8e425d32a24bbafbf1a0f070e2`.
- Godot 4.8 validation passed on that head, including Gen16–Gen26 regression, persistent-world recovery, offline catch-up, HUD state and separate-process persistence.
- The latest successful Android APK was built from application-code commit `6e900aa304b71612df23ba317414a74b027b9077`, artifact `18434736047`.
- The two subsequent commits changed only this sprint evidence document; no application code changed.

## Remaining owner-device acceptance (5 points)

1. Install and launch the candidate on the owner's Android phone.
2. Confirm the world and Frank's state survive normal app closure and relaunch.
3. Confirm force-stop/process-kill and relaunch do not duplicate already-accounted offline progression or lose persisted catch-up debt.
4. Inspect the activity-first HUD on the physical portrait display for clipping, legibility, touch reach and control overlap.
5. Record device model, Android version, observed result and any defects. Do not infer FPS, thermal or memory measurements without measuring them.

No device installation or physical-device test is performed by this handoff. Keep the PR draft and unmerged; no release, publication, deployment or production signing is authorised.

## Gen 27 dependency decision

The automated critical foundation is verified. Gen 27 may proceed on a new branch based on the Gen 26 candidate, while the owner-only five-point acceptance remains visible as an outstanding follow-up. Gen 27 must not erase or silently close this Gen 26 acceptance item.
