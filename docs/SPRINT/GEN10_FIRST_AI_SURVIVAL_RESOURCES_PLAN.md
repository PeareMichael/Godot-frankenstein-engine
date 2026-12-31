# Gen 10 — First AI, Survival Resources & Compact Island (20-minute sprint)

## Status
**Prepared only. Not started.** The owner must separately say "Start" or "Go" before implementation.

## Goal
Introduce the first autonomous AI character and make the island's core survival objects into usable, data-defined resources. The AI must experience hunger, recognise that it needs food, seek a nearby food source, collect food through the same actor interaction interface as the player, and eat it. The player must have a fishing rod in their starting inventory and be able to catch fish from a real pond.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 10 branch: `feature/gen10-first-ai-survival-resources`.
- Preparation branch created from Gen 9 source head: `31936ddf252226f007b1a078fb066d25e7f5eeda`.
- Parent work remains isolated: Gen 9 draft PR #10 is open and unmerged; Gen 8 remains unaccepted. Gen 10 does not merge either generation or promote an accepted baseline.
- The successful Gen 9 Android artifact was built from `1a92174b902a2254f5de92c97b014ce00a37337f`. The two commits between that build and current Gen 9 head `31936dd` are documentation-only; no gameplay source changed.
- Preserve Gen 9 joystick, D-pad/swipe fallback, character rig, house/shelter, central campfire, cooking, wood gathering, physics props, island collision, camera and touch controls.
- Android-first: Godot 4.8, Compatibility renderer, Xperia L3 / Android 8.1 API 27 minimum, both ARM ABIs. 1 world unit = 1 metre; keep the player at 1.8 m and do not shrink objects/actors to make the island smaller.

## Current systems found during inspection
- `ActorResources` is already attached to the player, but currently stores only counts for wood, raw fish and cooked fish; it has no item definitions or inventory/equipment model.
- `survival_interactable.gd` already exposes `can_interact`, `get_interaction_prompt`, `get_observation` and `interact(actor)`, specifically designed to be shared by players and future AI.
- Existing harvest trees produce wood; the campfire cooks raw fish.
- Existing shore fishing returns raw fish on a cooldown.
- The current inland pond is visual-only (`DecorativePond`); it has no water interaction, fish stock or catchable fish.
- The current island radius is 60 m (about 120 m across). The shelter, campfire and player use real metre-scale dimensions.
- The existing humanoid visual is a reusable `CharacterVisual` child that can be attached to a separate AI CharacterBody3D.

## Reuse-first research and design decisions
- Reuse the project's existing actor resource ledger and shared interactable contract rather than adding a parallel AI-only resource API.
- Reuse the existing humanoid visual rig for the AI; do not import a second character framework or external art pack.
- Keep the first AI as a small explicit state machine (idle / hungry-seeking / collecting / eating). This is enough for one demonstrable agent and can later be expanded without locking the architecture.
- Godot 4.8's NavigationAgent3D is available, but it requires valid navigation data and only calculates paths; the parent actor still performs movement. A navigation mesh and bake pipeline do not currently exist in this procedural island. For this first single-agent slice, use bounded direct target steering over the small island, with a clear movement/interaction interface that can later be replaced by NavigationAgent3D or a richer planner. Do not claim obstacle-aware pathfinding.
- A third-party MIT finite-state-machine project was considered, but is unnecessary dependency weight for four small states. No external code or assets are required for this sprint; use built-in Godot nodes and procedural low-poly visuals.
- Keep new systems replaceable: resource definitions/catalogue, actor inventory, interactable resource sources and AI decision/movement logic remain separate responsibilities.

## Planned resource model
Introduce a small data-driven resource definition/catalogue for:
- `wood`: stackable crafting/building material.
- `fruit`: stackable edible food with a hunger-restoration value.
- `raw_fish`: stackable food resource from fishing.
- `cooked_fish`: stackable prepared food produced by the existing campfire.
- `fishing_rod`: non-consumable inventory tool; supplied to the player at game start.

The player and AI each receive an actor-owned inventory/resource component. The player starts with one fishing rod. Resource collection, consumption and tool checks go through that component; do not represent the rod as a loose world prop or a fish count.

## 20-minute implementation workload

### 0:00–2:00 — Compact island without changing scale
- Reduce the island radius from 60 m to approximately 42 m (about 84 m across).
- Proportionally reposition terrain hill centres, decorative placement bounds, pond and resource-tree positions, and other island-relative landmarks.
- Keep the central camp clearing, existing house/shelter, campfire, player capsule, trees/props and interaction distances in metre scale. Keep 1 unit = 1 m.
- Preserve collision, coastline wall, water recovery and ocean boundary.
- Minimum check: smaller terrain bounds with the player, house and fire retaining their existing dimensions and collision.

### 2:00–6:00 — Proper item definitions and actor inventory
- Add a lightweight resource-definition/catalogue with IDs, display names, stackability, edible status and hunger value.
- Extend `ActorResources` to own item counts and inventory tools; seed the player's inventory with one fishing rod.
- Keep existing wood/raw-fish/cooked-fish APIs compatible so the campfire, harvest and Gen 8/9 regression tests continue to work.
- Add explicit add/remove/has/consume operations with safe failure for missing items or tools.

### 6:00–10:00 — Fruit source and real fishing pond
- Add a clearly visible fruit-bearing tree with visible fruit and a shared interactable action to collect ripe fruit. Fruit is a real inventory resource and can be depleted/regrown on a simple timer or finite stock.
- Convert the existing decorative inland pond into a gameplay fishing pond with visible fish and bounded fish stock.
- Fishing must require the player's fishing rod, consume one available fish from pond stock, and add one raw-fish resource. Keep the existing shore-fishing interaction working if possible.
- Preserve the campfire's existing raw-fish-to-cooked-fish behaviour.

### 10:00–15:00 — First autonomous hungry AI
- Spawn one visible AI character using the existing humanoid visual and a separate CharacterBody3D/controller; do not attach the player camera or touch HUD.
- Give it a hunger value that decreases over time, with a visible state/hunger indicator for debugging.
- When hunger crosses a threshold, choose the nearest available edible source, move toward it, use the same `can_interact` / `interact(actor)` contract as the player, collect fruit and consume it to restore hunger.
- Include simple idle / seek / collect / eat states, target-loss handling and a no-food fallback (idle/search retry rather than looping or crashing).
- Keep the AI deterministic and low-cost. First-slice movement is direct target steering, not full navmesh pathfinding, social AI or survival simulation.

### 15:00–18:00 — Automated acceptance and regressions
- Verify island radius and metre-scale player/house/fire dimensions.
- Verify the starting fishing rod, item definitions, inventory add/remove and food consumption.
- Verify fruit is visibly present, collectible and depletes/restocks as designed.
- Verify pond fish are visible, catchable only with a rod, and pond stock decreases; verify raw fish still cooks at the campfire.
- Verify AI hunger decreases, selects fruit, reaches the source, uses the shared interaction API and restores hunger by eating.
- Re-run existing Gen 7/8/9 checks: movement/joystick, camera/raycast, island/coast collision and recovery, house/camp collision, wood gathering, fishing, cooking, physics props and touch HUD.

### 18:00–20:00 — Android delivery
- Run Godot 4.8 import/headless smoke validation and Android preset checks.
- Start Android debug APK workflow with generation-first filename: `Gen10-Godot-Frankenstein-Engine.apk`; uploaded artifact name begins `Gen10-`.
- Verify APK archive integrity and artifact upload. CI may finish after the 20-minute implementation window; report its real status.
- Physical Xperia L3 / Android 8.1 installation, visuals, AI movement, touch interaction, frame rate, memory and thermal checks remain owner acceptance.

## Priority and fallbacks
1. Mandatory: resource catalogue/inventory, player starting rod, fruit as edible resource, one hungry AI that finds and eats fruit, and preserved house/fire.
2. Mandatory: pond with visible catchable fish and rod-gated fishing if integration remains stable.
3. Mandatory: smaller island while preserving metre-scale actors and structures.
4. If the clock becomes tight, keep one fruit-bearing tree and one pond with a small fixed fish stock; defer fish animation, complex respawn cycles and extra resource types.
5. If AI navigation around scenery becomes unreliable, keep the AI's target steering simple and document that obstacle-aware navigation is deferred; do not add a navmesh late in the sprint.
6. If the full item-definition asset approach threatens compatibility, use one typed, data-driven catalogue in GDScript while preserving a replaceable definition interface.
7. Never drop baseline regression checks or Android export. Drop optional animation/visual polish first.

## Device/performance budgets
- Keep primitive low-poly fruit/fish meshes, a single additional AI actor, a small number of physics bodies and no new high-resolution textures.
- Keep the existing 60 FPS cap and Compatibility renderer.
- Avoid per-frame world scans: refresh AI food targets on a modest timer and use the existing interaction/resource APIs.
- These are design budgets, not measured Xperia L3 performance claims.

## Delivery and approval boundaries
- Expected: Gen 10 source branch, preparation/sprint documentation, Godot validation evidence, and a debug APK/artifact named with the `Gen10-` prefix.
- Draft PR only if a runnable increment and CI evidence are available.
- No merge, production signing, release, publication, deployment or installation without separate explicit owner approval.
- Gen 8 and Gen 9 acceptance/baselines remain unchanged until the owner explicitly accepts them.
- Report weighted evidence-backed completion, commit, validation/workflow links, APK artifact, known limitations and remaining physical-device checks.
