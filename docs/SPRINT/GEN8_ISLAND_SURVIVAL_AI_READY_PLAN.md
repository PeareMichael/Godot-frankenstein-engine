# Gen 8 — Island Survival & AI-Ready Interactions (60-Minute Sprint)

Status: PREPARED — planning only. Gen 7 must be completed first. The owner must separately say **Start** or **Go** when Gen 8 is next in sequence.

## Agreed goal

After Gen 7, turn the existing island into a small, playable survival loop:

1. Start at an established campsite on the island, with a campfire already built and burning.
2. Catch raw fish at marked shoreline fishing spots.
3. Chop existing island trees to gather wood.
4. Bring raw fish back to the ready-to-use campfire and cook it.
5. Keep camp construction and fire building/ignition for a later generation.

Deliver an Android debug APK while preserving Gen 7 character animation and all Gen 6 movement, camera, touch, physics and island features.

## Non-negotiable future AI-agent architecture

The world is being prepared for an AI agent that will later inhabit and interact with it. Gen 8 must not implement the AI agent, but it must avoid player-only, hard-coded survival actions.

- Build a small reusable world-interaction contract. World objects expose whether an actor can interact, a human-readable action prompt, an interaction method that accepts an actor, and a compact structured observation of their identity, state and available affordances.
- Player controls and the future AI must invoke the same world-object interaction methods. Do not duplicate fishing, chopping or cooking rules in an AI-only code path; future build/lighting actions should also use this contract when introduced.
- Keep resource ownership on the actor through a reusable inventory/resource component, not in the HUD or a player-only global singleton. The player and a future AI actor can each own the same component.
- Keep world-object state authoritative on the world objects: tree remaining resources, fishing availability/cooldown, prebuilt campfire lit/cooking state and cooking state.
- Make interactions discoverable through stable groups/IDs and structured state. Do not make the future agent depend on screen coordinates, button labels, reticle colour or UI text.
- Keep the interaction contract narrow and practical. Do not build a speculative general-purpose AI framework, planner, memory system, navigation system or behaviour tree in this generation.
- Do not add an AI character, AI decision-making, autonomous behaviour or AI dependencies in Gen 8.

## Repository and sequencing

- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Current accepted implementation anchor: Gen 6 source head `4d869da2cd3902a898934e80f5f0883969662073`.
- Gen 7 planning branch: `feature/gen7-living-character-animation`.
- Gen 7 planning commit: `d83631c28d84dd61c4b4268c69c0927bb4cd05fe`.
- Gen 7 plan: `docs/SPRINT/GEN7_LIVING_CHARACTER_ANIMATION_PLAN.md`.
- Gen 7 remains the preceding generation and must not be replaced by Gen 8.
- The actual Gen 8 implementation branch must be created from the final completed Gen 7 commit, not from the current Gen 6 code or this planning-only commit. Record that exact Gen 7 commit when Gen 7 is delivered.
- Keep Gen 6 PR #6 unchanged. Do not rewrite its history or change its base.
- Preserve project ID `com.pearemichael.godotfrankensteinengine`, Godot 4.8, Compatibility renderer, landscape Android and existing workflow trigger policy.
- Android target remains ARMv7 + ARM64, minimum Android 8.1 / API 27, with Sony Xperia L3 as the physical acceptance device.
- No merge, production signing, release, publication, deployment or installation.

## What the current project provides

Inspected on `feature/gen6-third-person-island` at Gen 6 head `4d869da2cd3902a898934e80f5f0883969662073`:

- `scripts/main.gd` builds deterministic island terrain, surrounding ocean, decorative surface life, a decorative pond and six grabbable physics props.
- `scripts/player.gd` provides a third-person camera ray, touch interaction, and grab/drop/throw behaviour for objects in the `grabbable` group.
- `scripts/touch_hud.gd` provides visible D-pad, jump, grab and throw buttons plus settings.
- `tests/smoke_test.gd` verifies island, camera, humanoid rig, controls, grounding and the six physics props.
- Existing trees are visual decorations and need to be replaced or augmented by a small number of harvestable tree objects with collision and state.
- Add a small established campsite near the player start area: a prebuilt, already-lit campfire with simple low-cost camp details such as a log seat and bedroll/tent silhouette. Keep the camp compact and avoid obstructing movement or the camera.
- The existing pond is decorative; the survival slice should use explicit fishable water spots near the shoreline so the activity is clear and reliably targetable.
- The existing interaction ray and touch action control are useful integration points, but the player controller must dispatch both grabbable-object actions and generic world interactions without breaking existing grab/drop/throw behaviour.

## Reuse-first research and dependency decision

- Prefer Godot 4.8 built-in `StaticBody3D`, `CollisionShape3D`, `RayCast3D`, `Timer`, `MeshInstance3D`, simple materials and GDScript. These cover this vertical slice without native extensions, large assets or external runtime dependencies.
- Existing project reuse register: `docs/UPSTREAM_CANDIDATES.md`.
- Reviewed [CodingQuests Godot Inventory System](https://github.com/CodingQuests/godot-inventory-system): MIT-licensed, GDScript-only slot inventory with UI and save-data separation; the project register records Godot 4.7+ compatibility and Windows-only upstream testing. Its full slot/drag-and-drop UI is unnecessary for this first resource loop. Do not import it in Gen 8; keep a small actor-owned resource ledger and revisit the candidate when a real inventory UI is required. If adopted later, verify the exact commit, licence file, Android 8.1 compatibility and device cost first.
- Reviewed [LimboAI v1.9.0](https://github.com/limbonaut/limboai/releases/tag/v1.9.0): the release notes state Godot 4.8 support and it uses a native GDExtension. It is a possible future AI/behaviour-tree candidate, not a Gen 8 dependency. Defer adoption until the agent architecture is ready and Android ARMv7/ARM64 runtime loading, package size, memory and performance are verified on the Xperia L3.
- No third-party code or assets are approved for import in Gen 8. No licence obligations are introduced.

## Proposed playable design

### Resource ledger

- Add a small reusable actor-owned resource component with bounded integer counts and clear `add`, `has`, `remove` and `get_count` operations.
- Initial tracked resources: `wood`, `raw_fish` and `cooked_fish`.
- Keep inventory data separate from presentation. Do not create a grid, drag-and-drop inventory, equipment, weight or item database in this sprint.
- Resource counts are session-only in Gen 8. Save/load and migration are deferred.

### Fishing

- Place two or more visible, targetable fish spots just off the walkable shoreline. Use a simple low-cost visual cue such as ripples/fish silhouettes and a collision target.
- Interacting from the shore performs a short, bounded catch action and adds one raw fish to the actor's resource ledger.
- Add a short per-spot cooldown so repeated interaction is not an instant unlimited resource exploit.
- No fishing rod, fishing minigame, fish-school AI or water simulation is required for this first slice. The interaction should still be recognisably fishing and should be callable by a future AI actor through the same method.

### Wood gathering

- Replace or augment a small number of existing decorative trees with harvestable tree objects using simple low-cost trunk/canopy meshes and a targetable collision body.
- A tree exposes a `chop` affordance. Three successful chop interactions deplete it and add 2 wood to the actor's ledger; the tree visibly changes/removes when depleted. Wood is gathered as a survival resource for later systems; it is not required to build, light or fuel the ready-made campfire in Gen 8.
- Preserve most existing island vegetation and deterministic placement. Do not make every decorative plant harvestable.
- No tool durability, axe crafting, tree regrowth or complex falling-tree physics in this sprint.

### Established campsite and cooking

- Place a compact, recognisable campsite near the player start area. It includes a campfire that is already built and lit when the world starts, plus a few simple low-cost camp details (for example a log seat and bedroll/tent silhouette).
- The player must be able to use the fire immediately; do not require wood gathering, construction or ignition before the first meal.
- When lit, the campfire accepts raw fish through the same actor/object interaction contract. A short cooking timer (initial target: about 3 seconds) consumes one raw fish and adds one cooked fish to the actor's ledger.
- Prevent cooking when the actor has no raw fish or the fire is already cooking. Expose the campfire's lit/cooking state and available actions in structured interaction observations.
- Keep the fire lit for this generation. Wood gathering is a separate resource activity; do not add fuel decay/refuelling yet.
- No camp construction, fire ignition mechanic, fuel decay, smoke simulation, temperature, hunger, health, shelter system, weather or day/night survival systems. Future generations can add building and fire-starting once the core loop is established.

### Player-facing controls and feedback

- Keep the existing D-pad/swipe movement, camera look, jump, physics grab/drop/throw and settings.
- Reuse the existing touch action button as a context-sensitive `INTERACT` action; it should still grab/drop a grabbable physics prop when the ray targets one.
- Show a short contextual action prompt and a compact resource readout for wood/raw fish/cooked fish. Keep the normal view uncluttered and touch targets large enough for the phone.
- Keep interaction feedback visible: tree depletion, fish catch confirmation, campsite/campfire status and cooking completion.
- Do not require keyboard/mouse controls for Android acceptance.

## 60-minute dependency-ordered workload

Preparation is completed before the sprint clock. The following 60 minutes are implementation time.

1. **00:00–06:00 — Reconfirm the delivered Gen 7 baseline and integration points**
   - Start from the exact completed Gen 7 head and create the Gen 8 implementation branch from it.
   - Inspect the final character controller, animation/visual interface, touch HUD, interaction ray, world bootstrap and tests.
   - Record the baseline commit and verify the previous Android export configuration and PR/manual-only workflow triggers.
   - Backup: if a Gen 7 visual change affects interaction-ray paths, update only the node reference; do not restructure the controller or character scene.

2. **06:00–14:00 — Build the reusable actor resource and world-interaction contract**
   - Add the actor-owned resource ledger.
   - Add a small reusable interactable base/interface with stable ID/kind, `can_interact(actor)`, `get_interaction_prompt(actor)`, `interact(actor)` and a compact structured observation method.
   - Keep the interface independent from HUD, player input and any AI package.
   - Add a single player interaction-dispatch path that handles generic interactables and existing grabbable props without regressing grab/drop/throw.
   - Backup: if a base class causes scene-inheritance friction, use a documented group plus the same method contract on each interactable; do not duplicate interaction rules in the player.

3. **14:00–27:00 — Implement fish catching and wood chopping**
   - Add targetable shoreline fishing spots with visible cues, a short catch delay/cooldown and raw-fish rewards.
   - Add a small set of harvestable trees, bounded chop progress, wood rewards and a depleted visual state.
   - Integrate contextual prompts and touch interaction.
   - Verify the same interaction calls accept an actor argument and do not require a player node or screen input.
   - Backup: reduce to two fish spots and two harvestable trees; preserve both activities rather than expanding vegetation coverage.

4. **27:00–39:00 — Add the established campsite and ready-lit campfire**
   - Place the compact campsite near the player start area, ensuring it is visible, reachable and does not obstruct the camera or movement.
   - Add the prebuilt campfire in its already-lit state with simple logs/flame geometry and one modest light.
   - Add simple camp details (such as a log seat and bedroll/tent silhouette) using low-cost primitive geometry.
   - Make the fire immediately available for cooking; no construction or ignition input/resource cost.
   - Backup: prioritise the ready-lit fire and one campsite prop; defer extra decorative details.

5. **39:00–46:00 — Implement cooking and compact feedback**
   - Allow a lit, idle fire to accept raw fish.
   - Run a short bounded cooking timer; on completion consume one raw fish and add one cooked fish.
   - Add the compact resource readout and contextual action prompt.
   - Verify invalid actions are rejected cleanly and the cooking state resets after completion.
   - Backup: keep cooking to one fish at a time and use a simple visual indicator; do not add multi-slot queues.

6. **46:00–54:00 — Regression tests and Android safety pass**
   - Add headless tests for resource add/remove, generic interaction dispatch, fish catch/cooldown, tree depletion, prebuilt/initially-lit campfire state, cooking state/timer and actor independence.
   - Re-run Gen 6 and Gen 7 regression coverage: island/ocean, grounding, third-person camera, character rig/animation, D-pad/swipe settings, touch HUD, jump and six grabbable physics props.
   - Check no runtime script errors, invalid resource counts, duplicate rewards or unbounded node/physics growth.
   - Backup: prioritise the complete end-to-end survival resource chain plus baseline regressions; defer cosmetic polish.

7. **54:00–60:00 — Validate and start Android delivery**
   - Run Godot 4.8 headless import, main-scene smoke and regression tests.
   - Start the Android debug APK export for ARMv7 + ARM64 and verify the workflow uses the intended Gen 8 output path/name.
   - Ensure every Gen 8 downloadable artifact begins with `Gen8-`, including `Gen8-Godot-Frankenstein-Engine.apk`, `Gen8-Godot-Frankenstein-Engine-Source.zip` and artifact name `Gen8-Godot-Frankenstein-Engine-Android`.
   - Commit to the Gen 8 feature branch and open a draft PR against the completed Gen 7 branch after evidence is available.
   - CI may finish after the 60-minute implementation window. Wait for actual workflow/artifact evidence before claiming APK delivery.
   - If Android export is blocked, preserve a validated source checkpoint, record the exact blocker and leave Gen 7 untouched.

## Acceptance criteria

- The completed Gen 7 character animation, island, ocean, camera, movement, touch controls, settings and physics-object interactions remain functional.
- Player can catch raw fish at visible shoreline spots.
- Player can chop harvestable trees and receive bounded wood.
- Island starts with a recognisable campsite and a campfire that is already built and lit.
- Player can cook a caught raw fish immediately without first gathering wood or constructing/igniting the fire.
- Player can cook raw fish and receive cooked fish.
- Resource counts and interaction states remain consistent; invalid actions do not consume resources.
- All new world objects implement the same actor-oriented interaction contract and expose structured state/available actions suitable for future AI perception.
- The same interaction methods can be called with a non-player actor that owns the resource component; no AI decision-making is required.
- No AI agent, behaviour tree, navigation or AI native extension is introduced.
- Automated Godot 4.8 import, smoke and survival/baseline regression tests pass.
- Android debug APK exports for ARMv7 + ARM64, archive integrity is verified and the artifact name starts with `Gen8-`.
- Xperia L3 / Android 8.1 physical compatibility remains unverified until the owner installs and tests the APK.

## Conservative Android budgets

- Keep the Compatibility renderer and existing low-poly art style.
- Use primitive meshes and simple materials; no imported textures, models, audio packs, particles or native extensions.
- Add only a few interactable static bodies and one campfire light; do not add dynamic rigid bodies for every resource node.
- Keep fishing/tree interaction cooldowns and cooking timers bounded; no per-frame allocations or continuous polling across all world objects.
- Keep the existing 60 FPS target. Treat it as a target, not measured Xperia L3 performance.
- Measure APK size and CI export time; physical memory, frame pacing and thermal acceptance remain owner-device checks.

## Fallbacks and hard exclusions

- If the complete slice threatens stability, preserve the minimum complete loop: one fishing spot, two harvestable trees, one recognisable campsite with a prebuilt lit campfire and one working cooking interaction. Do not ship isolated decorative mechanics with no usable resource chain.
- If generic base-class inheritance complicates integration, use a consistent method contract and group-based discovery.
- If the resource HUD causes layout pressure, use a compact text readout and keep the interaction prompt.
- If campsite decoration threatens performance or time, retain the prebuilt lit campfire and at least one simple camp prop; do not add a build-site state machine.
- No camp construction or fire-starting mechanic in Gen 8; the camp and fire are supplied ready-built and lit. No inventory grid, equipment, tool durability, axe crafting, shelter construction, hunger/thirst/health, weather, time cycle, wildlife simulation, animal AI, fishing minigame, multiplayer, save/load or general building system.
- No AI agent implementation, behaviour trees or AI plugin integration.
- No unrelated world redesign, character redesign or changes to project identity/package ID.
- No merge, production signing, release, publication, deployment or installation.

## Start gate

This is a planning checkpoint only. Gen 8 must wait until Gen 7 is completed. The owner must separately say **Start** or **Go** before Gen 8 implementation begins.
