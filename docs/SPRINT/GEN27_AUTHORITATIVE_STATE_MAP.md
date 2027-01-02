# Gen 27 — Authoritative Simulation State Map

**Status:** schema-3 shared world/inventory transaction path implemented and regression-verified; physical-device acceptance remains separate.  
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
12. Seeded authoritative decisions restore from the saved RNG state rather than silently reseeding after a reload.\n13. World-object changes and actor inventories commit together in the Gen26 snapshot before the Gen19 registry mirror advances; schema-3 snapshots are authoritative on recovery.

## Audit notes and remaining verification

- Gen27's current regression suite covers survival threshold integration and 60-second versus sixty 1-second partitioning; resource capacity, failed/successful collection and harvest, fishing, cooking-capacity and material-transformation outcomes; zero-health death; invalid-delta handling; and unconscious snapshot validation.
- The inherited Godot 4.8 validation workflow also covers the Gen16–Gen26 regressions and separate-process Gen26 persistence.
- The world registry persists interactable stock, depletion and harvest-hit progress. Successful non-final harvest hits now save their updated hit count as well as the final depletion state.
- Cooking is intentionally transient, but its ingredient is not consumed when the timer starts. Raw fish remains in the actor's authoritative inventory until the cooked output can be committed. If the process exits mid-cook, the timer disappears and the restored inventory still contains the raw fish, so the incomplete action rolls back without resource loss. Tests cover interruption/snapshot restoration and an output stack becoming full during cooking.
- Fishing cooldown and fruit-regrowth clocks remain transient. Their reset can change waiting time after restart, but does not duplicate or lose world resources; exact timer continuity is not currently an acceptance requirement.
- Gen26 stores the resident RNG state in the authoritative snapshot. The persistence regression now mutates the live RNG after saving and verifies the restored stream produces the exact next value from the saved state.
- The owner-device acceptance and APK delivery checks remain separate from CI simulation correctness.



## Complete snapshot and world-state ledger

### Gen26 resident snapshot

The current schema is version 3. The snapshot is written through a temporary file, validated, then promoted while preserving the previous verified file as backup. Schema 3 marks the shared world/inventory snapshot authoritative when a world registry was captured.

| Snapshot field | Authority / purpose | Validation and restoration |
|---|---|---|
| `actor_id` | Stable resident identity | Required non-empty string; used to prevent restoring another actor's save |
| `position`, `rotation` | Resident transform | Required `Vector3` values; restored to the resident |
| `state`, `activity_record`, `target_name` | Current action and target identity | Required state/status coherence; target is rebound by stable scene-node name when available |
| `survival_status` | Alive, unconscious or dead lifecycle | Only those three values accepted; state and health must agree |
| `hunger`, `hydration`, `energy`, `health` | Authoritative survival values | Required finite numbers in [0, 100]; dead requires health 0 and non-dead requires health above 0 |
| `curiosity`, `traits`, `player_name` | Resident disposition and learned player identity | Restored with the resident snapshot; traits are copied as a dictionary |
| `memories`, `world_facts`, `learned_facts` | Episodic memory and grounded knowledge | Deep-copied on save/restore; bounded cognitive structures are trimmed by their owners |
| `knows_sleep_restores_stamina`, `asked_player_name` | Durable learning and social-state flags | Restored as booleans |
| `inventory` | Frank's resident-owned item counts | Dictionary required; each item is restored only as a finite non-negative integer and capped at its item-specific stack limit |
| `player_inventory` (optional for older snapshots) | Player-owned item counts | Captured from the real Player `ActorResources` node and restored when the Player exists; each item is sanitised by the same item-specific stack limits |\n| `cognition` | Cognitive core knowledge, experiences, decisions, working memory, causal rules, plans, dialogue and vocabulary | Dictionary required; cognitive core restores bounded collections and trims over-limit history |
| `survival_model` | Survival integrator state, including model health | Dictionary required; restored separately from the resident's top-level survival values |
| `world_objects`, `natural_resources` | Manipulated object and natural-material state | Deep-copied in the schema-3 shared commit; pre-schema-3 migration merges the legacy registry once before promoting the snapshot |\n| `world_objects_authoritative` | Commit-authority marker | True only when the world registry was captured; schema-3 restore prefers this snapshot over a stale registry mirror |
| `rng_state` | Deterministic resident random stream | Saved and restored to the resident RNG so the next draw continues the saved sequence |
| `explore_target`, `explore_clock`, `sleep_clock`, `eat_clock`, `survival_action_clock`, `passout_clock`, `passout_grace_clock` | Active simulation/action timing | Restored as the saved target and clocks; negative/non-finite frame deltas are rejected before clocks advance |

Metadata stores schema version, last-accounted UTC timestamp, world simulation time and pending offline catch-up debt. Catch-up applies bounded 5-second chunks, with a 300-second per-launch cap; each committed chunk includes the updated state and remaining debt. Terminal death is applied before that chunk is committed.

### Separate world registry

`world_state_manager.gd` owns `user://frankenstein_world_gen19.cfg` (schema version 2):

- Manipulated objects are keyed by stable object ID and persist position, rotation and selected material/tool metadata.
- Interactables are keyed by `interactable:<stable_id>` and persist remaining harvest hits, depletion, fruit stock, pond fish stock and freshwater stock.
- The registry is loaded independently. Its latest resource entries take precedence over older fallback copies in the Gen26 resident snapshot.
- A successful resource mutation saves the registry immediately. Inventory mutation and world-stock mutation are ordered so a failed inventory commit cannot consume world stock.


### Player inventory and manipulated-object continuity

- The optional `player_inventory` snapshot field was added without invalidating older snapshots. The real Player's `ActorResources` node is captured/restored; the main scene creates this node before the Gen26 manager performs its deferred restore.
- Player item transfers to Frank commit the shared snapshot after both inventories have been updated. Successful fishing-spot collection commits actor inventory even though its cooldown remains transient.
- Player drop/throw and Frank release operations save the manipulated object's transform and the shared world snapshot. Material experiments save transformed object metadata and the same snapshot.
- Gen20 reload coverage checks fruit and freshwater stock in the Gen19 registry and Gen26 snapshot, then verifies automatically restored interactable values after a fresh main-scene load.

### Intentionally transient state

The following values are not part of the authoritative saved snapshot: fishing cooldown timestamps, fruit-regrowth elapsed timer, cooking timer/cooking actor reference, short retry delays, scan/think/reflection scheduling clocks, speech-bubble duration and travel-watchdog sampling clocks. Their reset after process restart may change a wait or replan delay, but must not duplicate or lose an item or world resource. Cooking is specifically interruption-safe because raw fish remains in inventory until cooked output is successfully committed. If a future requirement makes timer continuity authoritative, it must be added through a versioned save migration and restart tests rather than silently treating the current timer as persistent.

## Invariant-to-evidence index

| Invariant family | Primary evidence |
|---|---|
| Survival rate reference values and exact critical-threshold integration | `tests/gen27_simulation_correctness_test.gd` |
| Equivalent elapsed-time partitions and invalid-delta rejection | `tests/gen27_simulation_correctness_test.gd`; bounded catch-up and RNG restore in `tests/gen26_persistence_test.gd` |
| Zero-health terminal transition, no passive resurrection and coherent alive/unconscious/dead snapshots | `tests/gen27_survival_status_test.gd` |
| Offline terminal health transition committed in the same snapshot | `tests/gen26_persistence_test.gd` |
| Inventory bounds, malformed counts, range checks, immediate fishing inventory save and resource conservation | `tests/gen27_resource_transaction_test.gd` |\n| Player inventory snapshot/restore and manipulated-object transform persistence | `tests/gen26_persistence_test.gd` |\n| Fruit/freshwater stock persistence across a real main-scene reload | `tests/gen20_independent_survival_cycle_test.gd` |
| Cooking interruption and output-capacity rollback | `tests/gen27_resource_transaction_test.gd` |
| Inherited action watchdog/retry and interaction regressions | `tests/smoke_test.gd` plus the full Godot 4.8 validation workflow |
| Save migration, backup recovery, interrupted-write safety, restart/background catch-up and deterministic RNG continuation | `tests/gen26_persistence_test.gd` and the separate-process persistence workflow step |

## Explicit residual boundaries

- The world registry persists stock and object/material state, but it does not preserve transient cooldown or regrowth elapsed time. This is documented behaviour, not a claim of exact timer continuity.
- The resident snapshot validates required core fields and dictionary containers. Each subsystem remains responsible for validating its own nested payload when restoring it.
- Resource stock and actor inventories are written to two files in sequence (Gen19 world registry, then Gen26 snapshot). Normal reload and both stored values are tested, but a process kill in the narrow interval between those writes is not yet covered by a transaction journal; do not claim cross-file crash atomicity.
- Physical-device FPS, memory, thermals, installation and visual acceptance cannot be established by CI; those remain owner-device checks.
