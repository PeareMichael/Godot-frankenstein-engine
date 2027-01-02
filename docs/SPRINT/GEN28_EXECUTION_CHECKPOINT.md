# Gen 28 Sprint Execution Checkpoint

**Status:** Started by explicit owner instruction.  
**Start time (UTC):** 2027-01-02T02:51:28.708Z  
**Planned timebox:** 70 minutes, with the final 10 minutes protected for deep review.  
**Branch:** `feature/gen28-autonomous-navigation-action-reliability`  
**PR:** [#35](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/35), draft/open/unmerged.  
**Predecessor:** Gen27 PR #34, draft/open/unmerged, head `aa890bd5f09c2ee7be40dcb6abc5a16c28944343`.  
**Plan:** `docs/SPRINT/GEN28_AUTONOMOUS_NAVIGATION_ACTION_RELIABILITY_PLAN.md`.

## Authority and boundary confirmation

The owner explicitly instructed: “Smart Continue Gen 28: start the prepared 70-minute sprint under the saved plan, evidence rules and protected boundaries.” This starts implementation within the prepared scope. It does not authorise merge, production signing, release, publication, deployment or owner-device installation.

## Initial verified repository state

- PR #34 is open, draft and unmerged; its recorded head is `aa890bd5f09c2ee7be40dcb6abc5a16c28944343`.
- PR #35 is open, draft and unmerged; it is stacked on the exact PR #34 head above.
- Gen27's authoritative state map identifies existing owners for resident position/rotation, current activity/target/action clocks, inventory, manipulated objects, harvestable interactables, and persistence. It also notes that target restoration currently uses a scene-node name where available and that several retry/watchdog clocks are transient.
- The project operating context says Gen25 is the working forward baseline but Gen16 remains the last owner-accepted baseline; README has older conflicting baseline wording and is lower in the source-of-truth order. Preserve this distinction; do not silently promote a baseline.
- No implementation change has yet been made in this execution checkpoint.

## 00–05 orientation findings

- Preserve the existing `CharacterBody3D` movement/physics path and authoritative interaction mutation boundaries; do not introduce a second movement owner.
- Existing Gen27 state map records action state/target on the autonomous resident and persists activity record and target name in the Gen26 schema-3 snapshot.
- Existing target identity rebinding by node name is a risk to inspect: verify whether stable IDs exist on actual target/resource objects before designing any new identity field.
- Existing short retry delays and travel-watchdog sampling clocks are transient. Determine whether this can cause false resume/completion or only a harmless replan delay; add persistence only if correctness requires it.
- No new action categories, cognition redesign or navigation framework import is in scope.

## Sprint clock and evidence

The 70-minute window begins at the timestamp above. Acceptance points remain 0/100 until tests and artifact evidence pass. The final 10 minutes are reserved for complete-diff/deep review; Android packaging must not start before review and required validation pass. If work or CI extends beyond the window, continue in a labelled follow-on and do not claim completion based on elapsed time.

## Next work

1. Inspect current autonomous resident movement, target selection, arrival, interaction and retry code plus relevant scene/navigation configuration.
2. Trace one existing supported autonomous task from goal selection through authoritative effect and persistence.
3. Define and test the canonical action lifecycle around existing architecture before broad refactoring.
4. Implement the smallest coherent reliable vertical slice; retain fallback work if a dependency blocks progress.
