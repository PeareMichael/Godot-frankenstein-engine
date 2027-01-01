# Gen21 Combo Sprint — Embodied Intelligence & Avatar Rebuild

**Status:** Implementation in progress; automated verification and fresh APK delivery are the remaining sprint gates.
**Authorised duration:** 60 minutes, advanced combined sprint.
**Base:** Gen20 independent survival branch, commit 6a44995bd7f9de110c15db3b1587e9e947be105e.
**Working branch:** feature/gen21-embodied-intelligence-avatar-rebuild.
**Draft PR:** https://github.com/PeareMichael/Godot-frankenstein-engine/pull/26.
**Accepted baseline:** Gen16.

## Objective

Rework Frank as an embodied autonomous resident: improve his procedural Frankenstein avatar and make his cognitive system materially influence both survival and curiosity-driven decisions. The visual state must be driven by the resident's real runtime activity and needs, not a disconnected animation demo.

## Approved scope

### Avatar rebuild and polish
- Retain the lightweight procedural humanoid rig and Godot 4.8 Compatibility renderer.
- Improve face readability with nose, brows and expression changes.
- Add a coherent coat/vest/belt silhouette and small clothing details.
- Link upper-body pose, head tilt and expression to exploration, approach, object handling, gathering, eating, drinking, survival seeking and sleep/rest.
- Keep the avatar Android-friendly; no high-cost shaders or imported high-poly assets.

### Cognitive system
- Add a bounded decision history with an inspectable reason for each selected goal.
- Rank candidate actions using current priority, urgency, feasibility, novelty/curiosity, risk and smoothed reliability from prior successes/failures.
- Connect the shared cognitive core to survival goal selection and autonomous exploration/object-investigation/material-experiment choices.
- Persist decision history alongside existing knowledge and experience state.
- Keep the local language model optional and untrusted; it does not gain direct authority to mutate world state.

### Integration and verification
- Add Gen21 automated tests for decision ranking, learning influence, risk adjustment, persistence and activity-linked avatar expression.
- Preserve Gen11–Gen20 regressions.
- Build a fresh Android APK version 0.21.0 / version code 22 and verify package contents, model digest and APK signature.
- Perform a deep source and workflow review before closeout.

## Time allocation

| Segment | Allocation | Evidence |
|---|---:|---|
| Baseline and architecture audit | 10 min | Existing avatar/cognition contracts inspected |
| Avatar rebuild | 15 min | New visual details and state-driven expressions |
| Cognitive upgrade | 15 min | Action scoring, outcome learning and persistence |
| Integration and regression | 10 min | Survival/curiosity goal integration and Gen21 test |
| Deep review and delivery | 10 min | Full CI, APK verification, closeout and limitations |

## Acceptance criteria

1. Gen21 cognitive test passes and proves action selection, learning, risk assessment and persistence.
2. Frank's avatar exposes its current activity/expression and changes those values in response to real resident state.
3. Survival priorities and non-survival curiosity goals are routed through the same cognitive decision mechanism.
4. All existing generation regressions pass.
5. Fresh Gen21 APK version 0.21.0 / code 22 is built, signature-verified and uploaded.
6. Deep review documents remaining limitations honestly.

## Protected boundaries

- Gen16 remains the accepted baseline.
- Gen20 branch/PR remains unchanged and unmerged.
- Gen21 PR remains draft and unmerged.
- No production signing, release, merge, publication, deployment or owner-device installation.
- A successful CI APK is a debug test artifact, not physical-device acceptance.
- This sprint establishes a stronger bounded cognitive controller, not human-level general intelligence.
