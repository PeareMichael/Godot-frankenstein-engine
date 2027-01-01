# Gen27 — Authoritative Simulation Persistence

**Duration:** 60 minutes.  
**Primary objective:** Make one explicit system authoritative for durable simulation state, and remove ambiguity between the Gen19 world registry, Gen26 snapshot and actor-local memory saves without losing existing player/world data.

## Why this generation exists

The audit identified overlapping persistence owners and merge rules. Gen26 snapshot coverage is improved, but the project still needs a single documented authority for each durable data domain, explicit load order, stable identity rules and a migration path. Do not replace working persistence wholesale.

## 60-minute execution

| Time | Work |
|---|---|
| 0–6 | Inspect Gen26 manager, Gen19 world registry, actor memory, player/inventory state, startup order and existing tests. Draw the current ownership map. |
| 6–12 | Define a compact persistence contract: owner per domain, schema version, stable IDs, restore phases and failure policy. |
| 12–34 | Implement the smallest safe consolidation: one coordinator/authority, explicit adapters for existing stores, deterministic restore order and missing/duplicate-ID validation. Include player transform/orientation and inventory only if inspection confirms they are currently omitted and can be restored safely. |
| 34–45 | Add focused migration, duplicate-ID, round-trip and load-order tests. |
| 45–55 | Run persistence tests plus Gen16–Gen26 inherited regression; review backup/recovery and corruption behaviour. |
| 55–60 | Record evidence, unresolved compatibility cases and handoff to Gen28. |

## In scope

- Create an ownership table for actor cognition/memory, survival state, inventory, player state, world objects/resources, simulation clock and pending catch-up debt.
- Select one authoritative coordinator for snapshot orchestration; keep domain-specific serializers as adapters rather than competing save owners.
- Define a versioned, deterministic snapshot envelope with schema version, generation metadata, save timestamp, world seed/identity and payload validation.
- Use stable actor/object IDs; reject duplicate or malformed IDs rather than silently merging unrelated objects.
- Restore in dependency order: validate snapshot, construct world, restore durable objects, restore actors/inventory/cognition, restore player state, then resume simulation.
- Preserve the last known-good backup and fail closed when no valid save exists.
- Add an explicit migration from the currently shipped Gen19/Gen26 formats. Do not delete legacy files until a successful new-format commit and verified reload.
- Save the player position and orientation if absent from the current snapshot; verify collision-safe spawn recovery.
- Keep saves in user:// and retain a human-inspectable debug representation where practical.

## Out of scope

- New gameplay, crafting, world expansion or AI capabilities.
- Replacing all save files with a third-party save framework.
- Cloud sync, multiplayer, cross-device sync or encrypted account services.
- Changing the Android package/signing configuration.
- APK build, install, release or baseline promotion.

## Critical acceptance criteria

1. Exactly one coordinator decides when a complete world snapshot is committed.
2. Every durable domain has one named source of truth and a documented adapter/restore phase.
3. Current Gen26 and legacy Gen19 saves either migrate successfully or are preserved with a clear recovery error; no silent new-world overwrite.
4. A save/reload round trip preserves Frank's needs, cognition/memory, inventory, world resources/edits, player transform and simulation clock.
5. Duplicate IDs, missing required fields, unsupported future schema and corrupt primary/backup are handled deterministically.
6. A failed migration or write leaves the last valid save recoverable.
7. Existing inherited regression tests pass.

## Automated tests

- Full round-trip from a real main-scene state, not only fake objects.
- Legacy Gen19 + Gen26 migration fixture and post-migration reload.
- Stable-ID uniqueness and duplicate collision rejection.
- Restore-order test for resources referenced by actors.
- Player position/orientation/inventory persistence.
- Fault injection at temporary write, validation, backup rotation and promotion.
- Unknown future schema and missing-field fail-closed tests.
- Repeat save/load idempotence: loading twice must not duplicate world objects.

## Device validation

No APK is authorised in this planning sequence. When later approved, test a real close/relaunch on the declared minimum Android device and confirm the player, Frank, world resources and inventory survive. Desktop/headless success is not physical-device acceptance.

## Open-source/reuse decision

Prefer Godot 4.8 FileAccess, ConfigFile/JSON or Variant serialization according to payload needs, and the existing project-owned serializer. Godot's official save tutorial is a pattern reference, not a requirement to copy its group-based example. Do not add a persistence plugin unless it proves migration, atomicity and Android behaviour superior to the existing code.

## 100-point evidence ledger

- 10 pts: current persistence ownership map and compatibility inventory.
- 20 pts: authoritative coordinator and domain ownership contract.
- 20 pts: deterministic versioned snapshot and stable identity validation.
- 15 pts: explicit Gen19/Gen26 migration and fail-safe rollback.
- 15 pts: player + actor + inventory + world round-trip coverage.
- 10 pts: crash/write-fault and corruption recovery tests.
- 10 pts: inherited regression, deep review and evidence report.

**Hard gate:** criteria 1–6 must pass. A high score cannot compensate for data loss or unsafe migration.

## Risks and fallback

- Risk: legacy state sources disagree. Fallback: preserve both source files, define precedence per domain and emit a migration report; do not guess silently.
- Risk: 60 minutes is insufficient for broad migration. Fallback: deliver ownership contract + coordinator seam + tests, leave legacy conversion behind an explicit compatibility adapter and report it as incomplete.
- Risk: player state restoration causes spawn inside geometry. Fallback: validate safe ground placement and retain last-known-safe spawn.

## Handoff to Gen28

Gen28 must consume the authoritative world clock and snapshot API. It must not create a second clock or independent persistence path.
