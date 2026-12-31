# Gen 7 — Living Island Survival (Combined 60-Minute Sprint)

Status: IMPLEMENTATION COMPLETE — combined Gen 7 scope implemented, Godot 4.8 validation passed, and the Android debug APK was exported, archive-verified and uploaded. Physical Xperia L3 owner acceptance remains pending.

## Agreed combined goal

Combine the former Gen 7 Living Character & Responsive Animation scope and former Gen 8 Island Survival & AI-Ready Interactions scope into ONE generation: **Gen 7 — Living Island Survival**.

Deliver one playable Android increment that:
- Preserves Gen 6's third-person island, controls, physics interactions and Android compatibility.
- Turns the existing stick-man into a responsive animated character: idle/breathing, walk/run, jump ascent/fall, landing recovery and carrying pose, with smooth transitions and facing.
- Adds a small survival loop: catch raw fish, harvest wood from selected trees, and cook fish at an established campsite.
- Starts the world beside a compact campsite with a prebuilt, already-lit campfire, simple log seat and bedroll/tent silhouette. Cooking is immediately available; wood is not needed to build, light or fuel this fire.
- Establishes reusable actor-oriented world interaction interfaces and actor-owned resources so a future AI agent can perceive and use the same interactions as the player.
- Exports a generation-first named Android debug APK for ARMv7 + ARM64.

This is a scope-managed one-hour target, not a promise that every polish item can be completed regardless of build/test failures. Prioritise an integrated playable vertical slice, preserve the existing baseline and report any unfinished acceptance criteria honestly.

## Repository, baseline and sequencing

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 6 source branch: `feature/gen6-third-person-island`.
- Exact Gen 6 source head: `4d869da2cd3902a898934e80f5f0883969662073`.
- Gen 6 PR #6 remains open, draft and unmerged; preserve it unchanged.
- Combined Gen 7 branch: `feature/gen7-living-character-animation`, based on the exact Gen 6 source head above.
- Combined Gen 7 draft PR target: `feature/gen6-third-person-island`; preserve Gen 6 ancestry and do not rewrite PR #6.
- Previous separate Gen 8 sprint is absorbed into this Gen 7 plan. There is no separate Gen 8 implementation sprint for these features.
- Existing Gen 8 design decisions (especially the ready-built, already-lit campsite and future AI-agent architecture) remain requirements here.
- Gen 6 Godot 4.8 validation run `52902017169` — SUCCESS; Android debug APK run `52902017232` — SUCCESS.
- Gen 6 artifact ID `18303028714`, 55,077,728 bytes, SHA-256 `be040ad81f2c5e03ad0e9d7c3dfb9339172e6b44584a103741af4e6e9251d`.
- Gen 6 CI success does not prove physical Xperia L3 / Android 8.1 acceptance; owner testing remains separate.
- No merge, production signing, release, publication, deployment or installation.

## Preserve from Gen 6

- Deterministic low-poly island terrain, matching collision geometry, beach/coast transition, ocean and lightweight atmosphere.
- World-up grounded CharacterBody3D, camera-relative movement, jump and third-person SpringArm follow camera.
- Visible stick-man and named 18-bone humanoid Skeleton3D/rest hierarchy, with visual/rig separation for future Skin compatibility.
- D-pad-first controls, optional swipe movement, independent camera-look touch, action buttons, settings persistence and focus-loss reset.
- Six grabbable physics props, carry/drop/throw, interaction ray/reticle and all current interactions.
- Godot 4.8, Compatibility renderer, landscape Android, 60 FPS target, ARMv7 + ARM64, Android 8.1 minimum, package identity and existing CI trigger policy.
- No duplicate CI build from the same commit due to overlapping push and pull_request triggers.

## Reuse-first technical design

Use built-in Godot 4.8 GDScript and nodes. No imported animation packs/models, third-party runtime code/assets, native extensions or new external dependencies.

### Character animation

- CharacterBody3D remains authoritative for movement, collision, jump and physics. Animation observes movement state and never drives/overwrites physics.
- Keep animation in a reusable visual/rig layer with a narrow interface receiving planar speed, vertical velocity, grounded/jump/land state and carrying state.
- Use AnimationPlayer/AnimationTree or lightweight deterministic procedural Skeleton3D posing.
- Implement readable idle/breathing, walk, run, jump ascent, falling, landing recovery and carrying poses with smooth bounded transitions and responsive visual facing.
- Preserve the 18-bone hierarchy, names, rest transforms and future Skin compatibility.
- Keep bone work bounded; avoid per-frame allocations and expensive skeleton work.

### Shared AI-ready interaction contract

The future AI agent is a later feature. This generation builds only the reusable world interfaces:
- World objects expose stable identity/kind, `can_interact(actor)`, `get_interaction_prompt(actor)`, `interact(actor)`, and a compact structured observation of current state and available actions (exact naming may follow existing project conventions).
- Player touch controls and any future AI must call the same world-object interaction methods. Do not duplicate survival rules in a player-only or AI-only code path.
- Keep authoritative state on each world object: tree remaining resources, fishing availability/cooldown, campfire lit/cooking state.
- Put resource ownership in a reusable actor-owned component, not the HUD or a player-only global singleton.
- Do not make future AI depend on screen coordinates, button labels, reticle colour or UI text.
- Do not implement an AI character, autonomous behaviour, decision-making, navigation, planner, memory system, behaviour tree or AI dependency in this generation.

### Actor resource ledger

- Small reusable actor-owned resource component with integer `add`, `has`, `remove` and `get_count` operations.
- Track `wood`, `raw_fish` and `cooked_fish`.
- Session-only counts; no save/load or migration.
- No grid/drag-drop inventory, equipment, weight system or item database.

### Fishing

- At least one visible, targetable shoreline fishing spot in the minimum fallback; add a second if time permits.
- Clear low-cost cue (ripples/fish silhouette) and collision target.
- Interacting from shore performs a short bounded catch action, adds one raw fish to the actor's ledger and observes a short per-spot cooldown.
- No fishing rod, minigame, fish-school AI or water simulation.

### Wood gathering

- Add a small number of harvestable trees while preserving most existing deterministic island vegetation.
- Three successful chop interactions deplete a tree; depletion grants 2 wood and visibly changes/removes the tree.
- Wood is a resource for later systems, not a Gen 7 campfire construction/fuel requirement.
- No axe/tool durability, crafting, tree regrowth or complex falling-tree physics.

### Established campsite and cooking

- Compact campsite near player start: prebuilt and already-lit campfire, simple log seat and bedroll/tent silhouette.
- The fire is ready to use immediately and remains lit indefinitely in this generation. No wood requirement, fuel decay, refuelling, building or ignition.
- The campfire accepts raw fish through the same actor/object interaction contract.
- Cooking takes about 3 seconds, consumes one raw fish and adds one cooked fish to the actor ledger.
- Prevent cooking if the actor has no raw fish or the fire is already cooking.
- No shelter system or camp construction in this generation.

### Touch/UI integration

- Reuse existing contextual action button and interaction ray for both generic world interactions and physics prop grab/drop/throw.
- Preserve D-pad, optional swipe, independent camera look, jump and settings.
- Add a concise contextual prompt and compact resource readout; do not introduce a large inventory screen or unrelated HUD redesign.
- Ensure world interaction dispatch does not break existing physics prop interactions.

## 60-minute dependency-ordered workload

| Time | Work and evidence |
|---|---|
| 00–05 | Inspect Gen 6 controller, rig/rest pose, world generation, touch HUD, physics interaction and tests. Confirm actual interfaces and baseline. |
| 05–16 | Implement the character animation adapter and essential state-driven poses: idle, walk/run, jump/fall, landing and carry. Preserve controller/rig contracts. |
| 16–25 | Implement actor-owned resource ledger and shared world-object interaction/observation contract. |
| 25–36 | Implement the survival gathering loop: at least one shoreline fishing spot and two harvestable trees; raw fish, cooldown, three-hit tree depletion and wood yield. |
| 36–44 | Add the ready-built, already-lit campsite and cooking interaction/timer. Include simple camp details and immediate cooking availability. |
| 44–49 | Integrate contextual touch action dispatch, prompts and compact resource counts; regression-check grab/drop/throw. |
| 49–55 | Run focused new tests and Gen 6 regressions: animation state/rig, interaction contract, resource ownership, fish cooldown, tree depletion, cooking constraints, movement/camera/grounding/touch/physics. |
| 55–60 | Run Godot 4.8 validation and Android debug export for ARMv7 + ARM64; verify APK archive and generation-first name; commit checkpoint and open/update draft PR if evidence is available. |

CI may finish after the 60-minute implementation window. Do not claim an export, test or artifact succeeded until its evidence is available.

## Scope controls and fallback order

The one-hour workload is aggressive. If time or integration risk rises, preserve these priorities:

1. **Playable Gen 6 baseline and Android build integrity** — never sacrifice existing movement, camera, touch controls or physics interactions.
2. **Minimum visible character animation** — idle plus walk/run, with safe jump/fall and carry state if possible; keep physics independent.
3. **Complete minimum survival loop** — one fishing spot, two harvestable trees, actor resource ledger, prebuilt lit campfire and working fish cooking.
4. **Shared AI-ready interface** — narrow actor-oriented interaction and structured observations, no speculative framework.
5. **Polish** — additional fishing spot, animation secondary motion, campsite decoration and UI refinement only after core behaviour works.

If a feature cannot be completed safely, keep its interface coherent, record it as incomplete and do not fake acceptance. If APK export is blocked, preserve a validated source checkpoint, diagnose the exact blocker and leave the previous Gen 6 artifact untouched.

## Acceptance criteria

- All Gen 6 island, movement, camera, touch/settings and six physics-prop interactions remain functional.
- Character visibly animates in idle and locomotion; jump/fall/landing and carrying feedback are added without changing physics outcomes.
- Existing skeleton hierarchy, bone names and rest transforms remain compatible.
- Actor-owned resource ledger works for wood, raw fish and cooked fish.
- At least one shoreline fishing interaction yields raw fish and respects cooldown.
- At least two harvestable trees deplete after three successful chops and yield 2 wood each.
- A recognisable campsite is present at the start area with a prebuilt, already-lit campfire; it can cook raw fish immediately without wood.
- Cooking consumes one raw fish and yields one cooked fish after the short timer; invalid/overlapping cooking is prevented.
- Player and future AI use the same actor-oriented world interaction contract; objects expose structured observations and available actions.
- Contextual touch interaction works without breaking grab/drop/throw.
- Godot 4.8 validation and focused regressions pass.
- Android debug APK exports for ARMv7 + ARM64, archive verifies and every downloadable generation artifact begins with `Gen7-`, e.g. `Gen7-Godot-Frankenstein-Engine.apk`, `Gen7-Godot-Frankenstein-Engine-Source.zip`, and `Gen7-Godot-Frankenstein-Engine-Android`.
- Xperia L3 / Android 8.1 physical acceptance remains unverified until owner testing.

## Hard exclusions

No hunger/thirst/health, shelter mechanics, weather, day/night, wildlife/animal AI, multiplayer, save/load, axe durability, fishing minigame, general building, campfire ignition/fuel, combat, ragdoll, AI agent/decision-making/navigation/behaviour trees, external assets/dependencies, native extensions or unrelated redesign.

No merge, production signing, release, publication, deployment or installation without separate explicit owner approval.

## Execution checkpoint — 2026-12-31

Owner start approval received. Implementation has begun. Current committed work includes the actor-owned resource ledger, shared world-interaction contract, shoreline fishing spot with cooldown, two harvestable trees, ready-lit campsite, cooking timer, procedural character state animation, contextual touch/resource HUD, and Gen 7 CI artifact/test naming. Godot 4.8 validation run `52905058123` passed on commit `b96fbe48dea22781551141ad788d9e8089912d19`. Android debug APK run `52905058115` passed; APK `Gen7-Godot-Frankenstein-Engine.apk` (55,527,476 bytes) passed archive verification and was uploaded as artifact `Gen7-Godot-Frankenstein-Engine-Android` (artifact ID `18305256232`, ZIP size 55,087,942 bytes, SHA-256 `5a7ef5e39102081bc1dea4bcdd7159b46b649526657513db32f0f8c8bc3bf484`). Do not claim physical Xperia L3 acceptance until owner testing.

The planned one-hour workload has been implemented as a consolidated vertical slice. Do not claim physical Xperia L3 / Android 8.1 acceptance until the owner installs and tests the APK.
