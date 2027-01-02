# Gen 27 — Authoritative Simulation State Map

**Status:** audited inventory; persistence edge cases remain under verification.  
**Branch:** `feature/gen27-simulation-correctness`

This map distinguishes simulation authority from presentation state and identifies the owner and persistence path for each state family. It is an engineering audit, not a claim that every invariant has passed.

## State ownership and persistence

| State family | Authoritative owner | Mutation boundary | Persistence / restoration |
|---|---|---|---|
| Hunger, hydration, stamina, health | `autonomous_resident.gd`, with rate integration in `survival_capability_model.gd` | Resident simulation step; discrete eat, drink, sleep and death transitions | Gen26 snapshot fields `hunger`, `hydration`, `energy`, `health`, `survival_status`, `state`; survival model state is restored separately |
| Survival status and action state | `autonomous_resident.gd` | Explicit alive → unconscious/dead and recovery transitions; action state machine | Gen26 snapshot `survival_status`, `state`; validator rejects unknown status and incoherent unconscious state |
| Position and rotation | Resident `CharacterBody3D` | Physics movement and movement/action methods | Gen26 snapshot `position` and `rotation` |
| Activity, current target and action clocks | `autonomous_resident.gd` | Goal selection, target selection, arrival, action completion and retry/watchdog paths | Snapshot `activity_record`, `target_name`, exploration/sleep/eat/survival/pass-out clocks; target is rebound by name |
| Random exploration state | Resident `RandomNumberGenerator` | Seeded resident exploration decisions | Seed initialized on resident creation; Gen26 snapshot stores and restores `rng_state` |
| Inventory counts | Actor-owned `actor_resources.gd` | Validated add/remove/consume/restore methods | Gen26 snapshot `inventory`; snapshot restore rejects malformed counts and caps valid over-capacity counts |
| Cognition, knowledge and memories | `frank_cognitive_core.gd` plus resident memory/knowledge collections | Evidence recording, learning, dialogue and explicit memory operations | Gen26 snapshot `cognition`, `memories`, `world_facts`, `learned_facts`, learning flags; resident memory ConfigFile also stores selected state |
| Manipulated natural objects | `natural_resource.gd` plus `world_state_manager.gd` | Pickup/move/drop and material transformation | World registry stores stable object ID, transform and selected material metadata; Gen26 snapshot also records natural-resource transforms/material values |
| Harvestable world interactables | `survival_interactable.gd` plus `world_state_manager.gd` | Range-checked interaction and successful inventory/world mutation | Registry stores remaining hits, depleted state, fruit/fish/freshwater stock |
| Offline debt and catch-up clock | `gen26_world_persistence.gd` | Wall-clock reconciliation and bounded catch-up scheduler | Versioned snapshot stores pending catch-up debt and timestamp; advances in 5-second chunks with a 300-second per-launch cap |
| Presentation | Player/resident visuals, labels, speech bubbles, HUD and camera | Rendering and UI controllers | Not authoritative simulation state; may be reconstructed from authoritative state |

## Required invariants

1. Needs, stamina and health remain finite and within the model's 0–100 range.
2. Negative or non-finite elapsed time advances no simulation clocks or needs.
3. Critical health loss starts at the exact threshold-crossing time within a step.
4. Zero health is terminal: the resident becomes dead before any passive recovery can occur.
5. Dead actors cannot continue ordinary survival actions or be revived by an unrelated update.
6. Inventory counts are valid non-negative integers within item-specific capacity.
7. A failed action leaves both inventory and world-object stock unchanged.
8. A successful collection/consumption changes the actor ledger and world stock exactly once.
9. Physical reach is checked at the world mutation boundary, not only by UI prompts or goal selection.
10. A coherent unconscious state survives snapshot validation; contradictory state/status pairs are rejected.
11. Offline debt is bounded, checkpointed and applied once per committed catch-up chunk; unfinished debt remains persisted.
12. Seeded authoritative decisions restore from the saved RNG state rather than silently reseeding after a reload.

## Audit notes and remaining verification

- Gen27's current regression suite covers survival threshold integration and 60-second versus sixty 1-second partitioning; resource capacity, failed/successful collection and harvest, fishing, cooking-capacity and material-transformation outcomes; zero-health death; invalid-delta handling; and unconscious snapshot validation.
- The inherited Godot 4.8 validation workflow also covers the Gen16–Gen26 regressions and separate-process Gen26 persistence.
- The world registry currently persists interactable stock and depletion fields. In-progress cooking state, its actor association and transient fishing cooldown/regrowth clocks are not represented in that registry. Their restart semantics must be explicitly verified before awarding full save/reload transaction acceptance. In particular, a fish removed when cooking begins must not disappear if the process exits before the cooking timer completes.
- Gen26 stores the resident RNG state in the authoritative snapshot. The test suite still needs an explicit same-seed / save-reload replay comparison before the full deterministic acceptance score is awarded.
- The owner-device acceptance and APK delivery checks remain separate from CI simulation correctness.

