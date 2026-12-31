# Gen 10 — First AI, Survival Resources & Compact Island (70-minute sprint)

## Status
**Implementation complete; final Godot validation and Android debug export passed at source commit `78d48a32eaf88ed41984f4799f797e8100621616`. Owner physical-device acceptance remains pending.** This 70-minute plan supersedes the earlier 60-minute preparation.

## Goal
Deliver the first small autonomous AI and a reusable resource/inventory foundation. The AI experiences hunger, chooses a nearby edible resource, approaches it, collects it through the same actor interaction contract used by the player, and eats it. The player starts with a fishing rod and can catch fish from a real inland pond. The island becomes more compact without changing the metre scale of the player, buildings, props or interactions.

This is the foundational AI/resource slice required before Gen 11 Frankenstein. It is not the full Frankenstein cognitive system.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 10 branch: `feature/gen10-first-ai-survival-resources`.
- Current preparation branch head before this plan revision: `e133cde236f8e4f705f1561f345fed7f54b53236`.
- Branch originally derives from Gen 9 source head `31936ddf252226f007b1a078fb066d25e7f5eeda`. Gen 9 Android APK was built from `1a92174b902a2254f5de92c97b014ce00a37337f`; the two later Gen 9 commits are documentation-only, so the playable source is equivalent.
- Gen 9 draft PR #10 remains open and unmerged. Gen 8 remains unaccepted. Do not merge either generation or promote an accepted baseline.
- Preserve Gen 9 joystick default, D-pad/swipe fallbacks, character rig, house/shelter, central campfire, cooking, wood gathering, physics props, island collision, camera and touch controls.
- Android-first: Godot 4.8, Compatibility renderer, Xperia L3 / Android 8.1 API 27 minimum, both ARM ABIs. 1 world unit = 1 metre. Keep player height at 1.8 m and retain real-world dimensions of buildings, trees, props and interaction distances.

## Baseline findings before implementation

- At the Gen 9 baseline, `ActorResources` tracked only wood, raw fish and cooked fish; there was no item catalogue or tool model.
- The shared interaction boundary already exposed `can_interact(actor)`, `get_interaction_prompt(actor)`, `get_observation(actor)` and `interact(actor)`.
- The inland pond was visual-only, and the island's nominal radius was 60 m.
- The humanoid `CharacterVisual` rig was reusable; the AI needed to be a separate actor without player camera, input or HUD.

## Delivered implementation

- Island base radius is 39 m. The irregular generated terrain bounds measure approximately 84.3 m × 80.8 m; metre-scale player, camp, trees, props and interaction dimensions were retained.
- The shared data-defined inventory now includes wood, fruit, raw fish, cooked fish and fishing rod. The player starts with exactly one non-stackable rod; existing resource API calls remain compatible.
- A fruit tree at approximately (-1, -10) contains five visible finite-stock fruit meshes. Each collection removes one visible fruit and adds fruit to the actor inventory.
- A real inland pond at approximately (-18, 19) contains six visible fish and six stock units. Fishing requires the rod, grants raw fish, decrements stock and hides one fish visual.
- Shore fishing now also requires the rod. Campfire cooking and wood harvesting remain functional.
- One separate autonomous resident starts hungry, uses its own inventory and shared humanoid visual, seeks the fruit tree, collects through the shared interactable contract and eats fruit to restore hunger. It has no player camera, controls or HUD. Movement is bounded direct steering, not navmesh pathfinding.
- AI target scans are limited to a 1.25-second interval; the status nameplate refreshes at 2 Hz. The resident is one lightweight actor and uses only built-in Godot nodes/GDScript.
- Low-risk optimisation also shares the pond fish and fruit mesh resources, avoids duplicate availability checks in observations, and caches the player reference for the world recovery check.
- CI evidence: Godot validation run [`52971925191`](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52971925191) passed import, main-scene startup and the full Gen 10/9/8/7 regression suite, including autonomous fruit collection/eating, fruit and pond depletion, missing-rod rejection, inventory underflow protection and safe actor removal during cooking.
- Headless CI startup sample: playable core 50 ms, deferred decoration 19 ms, total 73 ms. This is not a physical-device performance measurement.
- Android debug export run [`52971925163`](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52971925163) passed export, APK archive integrity and artifact upload. Artifact ID `18332354219`; APK `Gen10-Godot-Frankenstein-Engine.apk`, 55,564,680 bytes; SHA-256 `20abad6405ef6079738cb1220b5648a8fc211856eccfa4ede7de022d0f29aa0f`.
- Final 10-minute optimisation/verification block completed: bounded AI scans, 2 Hz nameplate refresh, shared mesh resources, cached player reference, interaction-query reduction, fruit/pond depletion, missing-rod rejection, inventory underflow, cooking overlap and actor-removal timer checks.
- Campfire cooking now uses a weak reference to the actor that started the current cooking cycle. If that actor is removed before the timer completes, the timer safely completes without crediting another actor.
- Final Godot validation run [`52971925191`](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52971925191) — SUCCESS, including all expanded edge-case checks and retained Gen 7/8/9 regressions.
- Final Android debug export run [`52971925163`](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52971925163) — SUCCESS; artifact ID `18332354219`, APK 55,564,680 bytes, SHA-256 `20abad6405ef6079738cb1220b5648a8fc211856eccfa4ede7de022d0f29aa0f`.

## Reuse-first decisions and architecture
- No third-party dependencies or assets are needed for this vertical slice. Use built-in Godot 4.8 nodes, GDScript and procedural low-poly meshes. This avoids unverified native extensions and ABI/package risk on Android 8.1.
- Keep LimboAI and third-party inventory projects in the upstream candidate register only; do not import them for this sprint. Four explicit AI states do not justify a framework dependency.
- Reuse the existing actor resource component, shared interactable contract and humanoid visual. Do not create an AI-only resource path.
- Keep responsibilities replaceable: item definitions/catalogue, actor inventory/tools, world resource sources, AI needs/state/decision, and AI movement are separate components or clearly separated script sections.
- The first AI uses a deterministic lightweight state machine: `idle`, `seek_food`, `collect_food`, `eat`. It has a clear controller interface that can later be replaced by a richer planner/navigation system.
- There is no navigation mesh/bake pipeline. Use bounded direct target steering for this one agent; do not claim obstacle-aware pathfinding. Detect invalid/depleted targets, avoid tight retry loops, and retry on a timer.
- The AI must call the same `can_interact` / `interact(actor)` world contract as the player. It must not change inventory or resource stock by bypassing the interactable.

## Resource and inventory design
Provide a small data-defined catalogue (GDScript definitions or lightweight Resources; choose the simplest robust Godot 4.8 implementation) for:
- `wood`: stackable material.
- `fruit`: stackable edible food with a hunger-restoration value.
- `raw_fish`: stackable food.
- `cooked_fish`: stackable prepared food, preserving campfire behaviour.
- `fishing_rod`: non-consumable tool/equipment item.

Extend `ActorResources` with safe add/remove/has/count/consume and tool-check operations. Preserve existing public calls used by current systems/tests (`add`, `has`, `remove`, `get_count`) or provide compatibility wrappers. Seed the player with exactly one fishing rod at spawn. The AI receives its own ActorResources component. The rod is an inventory tool, not a loose prop or fish count.

## World and gameplay design
- Reduce island base radius from 60 m to approximately 39 m, producing irregular measured bounds of about 84 m across, but preserve 1 m = 1 unit and all object/actor dimensions.
- Scale manually authored island-relative X/Z landmark coordinates by approximately 0.70: hill centres, pond centre, resource-tree locations, decorative/resource placement anchors, and any fixed world landmarks/path endpoints outside the central camp. Keep the camp itself centred and its shelter/fire/props unchanged. Audit all hard-coded world coordinates rather than scaling only the coast constant.
- Preserve coastline variation, terrain mesh/collision agreement, cliff wall, deep-water recovery, ocean, shore fishing and reachable camp.
- Turn the existing inland pond into a real fishing source: visible low-cost fish, finite fish stock, a shared interactable, and a rod-gated catch action that adds one raw fish and reduces stock. No expensive water simulation or complex fish AI.
- Add one clearly identifiable fruit-bearing tree with visible fruit and a shared interactable action. Fruit can be depleted; use a simple restock timer or fixed stock with clear behaviour. Existing wood trees continue working independently.
- Keep the campfire's raw-fish-to-cooked-fish flow intact.

## 70-minute implementation workload

### 00:00–05:00 — Integration gate and baseline protection
- Confirm branch head, Gen 9 source equivalence and working directory/project import.
- Inspect current player resource setup, interactable enum/dispatch, scene startup order, terrain coordinate literals, AI visual rig and CI workflow names.
- If the shared resource/interactable contracts or Gen 9 gameplay source differ materially from this preparation, stop the affected feature and report the exact dependency; do not silently build a parallel API.
- Record the actual starting commit and begin changes only on this Gen 10 branch.

### 05:00–13:00 — Compact island, unchanged object scale
- Set island base radius to approximately 39 m and verify the irregular terrain bounds measure about 84 m across.
- Scale all manually authored island-relative X/Z landmarks consistently (target factor about 0.70), including hill centres, pond and resource-source anchors, and any non-central fixed placements/path endpoints.
- Keep central camp layout and all object dimensions, player capsule, physics props, collision shapes and interaction ranges unchanged.
- Preserve procedural terrain/collision, coastal cliff, recovery volume and shore fishing.
- Add/adjust structural checks proving the new radius and confirming player/shelter/fire dimensions remain unchanged.

### 13:00–23:00 — Data-defined items and actor inventory
- Add the small item catalogue and generic actor inventory/tool representation.
- Extend ActorResources while preserving existing wood/raw-fish/cooked-fish method compatibility.
- Give the player one fishing rod at spawn; attach an independent inventory to the AI actor later in the sequence.
- Add deterministic tests for add, count, has, remove, consume, invalid IDs, insufficient stock and tool checks.
- Keep inventory UI out of scope; this sprint needs working data and gameplay, not a redesign of the HUD.

### 23:00–35:00 — Fruit source and functional fishing pond
- Add one visible fruit-bearing tree and fruit meshes. Its shared interactable must check actor inventory, add fruit only on successful interaction, and expose availability/stock through observations.
- Convert DecorativePond into an actual pond source with visible fish and a small finite stock.
- Gate pond fishing on the fishing rod; a successful catch consumes one fish from pond stock and adds one raw fish. Missing rod or empty stock must fail cleanly with a useful prompt.
- Preserve shore fishing and verify the campfire still cooks fish.
- Prefer simple fixed stock/restock behaviour over animation or simulation if time is tight.

### 35:00–47:00 — First autonomous hungry AI
- Spawn exactly one separate AI CharacterBody3D using the existing CharacterVisual. Do not attach player camera, player input, joystick or touch HUD.
- Add its own ActorResources, hunger value that decreases over time, and a small debug-readable state/hunger indicator.
- Implement idle / seek_food / collect_food / eat states. On hunger threshold, observe available edible interactables, choose a nearby valid fruit source, approach it with bounded direct steering, interact through the shared contract, and consume fruit to restore hunger.
- Add grounded movement/gravity and safe arrival/interaction distance. Detect target depletion, failed interaction and no-food conditions; back off and retry rather than looping every frame.
- Keep updates timer-driven/bounded; no per-frame full-world scans, navmesh bake, social AI, planning framework or second AI.

### 47:00–54:00 — Automated acceptance and regressions
- Test island radius, scaled landmark placement, metre-scale player and camp dimensions, terrain/collision and safe spawn.
- Test catalogue, starting rod, inventory compatibility, fruit availability/collection/depletion/restock, pond stock and rod-gated fishing.
- Test AI hunger decay, food selection, approach, shared interaction, inventory collection and hunger restoration; test no-food/target-depleted fallback.
- Re-run Gen 7/8/9 regressions: character rig/animation, joystick forward/lateral/release, D-pad/swipe fallback, camera/raycast, island/coast collision and recovery, camp/shelter collision, wood gathering, shore fishing, cooking, physics props and touch HUD.
- Fix workflow labels/success markers so validation is explicitly Gen 10-aware, not a false Gen 9 marker.

### 54:00–60:00 — Android validation and delivery
- Run Godot 4.8 headless import, main-scene startup, dedicated smoke tests and Android preset checks.
- Confirm both ARMv7 and ARM64 remain selected and Compatibility renderer remains configured.
- Update Android workflow output/artifact names to `Gen10-Godot-Frankenstein-Engine.apk` and `Gen10-Godot-Frankenstein-Engine-Android`; verify APK archive integrity before upload.
- Start the Android debug build workflow. CI may finish after the 60-minute implementation window; report its actual state and wait for evidence rather than claiming an APK prematurely.

### 60:00–70:00 — Optimisation and extended verification
- Measure available startup/import/build timings and record the exact environment; do not claim runtime gains without repeatable measurements.
- Inspect AI update cadence, target-query frequency and scene traversal; remove unnecessary per-frame scans and avoid allocations in hot paths.
- Review procedural mesh/material reuse, physics-body count, collision complexity, render workload and memory-risk additions. Keep changes low-risk and preserve Compatibility renderer.
- Exercise edge cases: empty fruit stock, depleted fruit target, no food, missing fishing rod, empty pond stock, repeated interactions, inventory underflow and actor removal during timers.
- Re-run the broadest practical Gen 7/8/9/10 automated regression suite, Godot import/main-scene smoke and Android preset/ABI checks.
- Verify APK archive integrity and artifact metadata if CI has completed; otherwise report pending workflow status and continue monitoring.
- Produce an evidence-backed sprint report with weighted completion, measured timings, optimisation changes, test outcomes, build/artifact links, unresolved risks and owner-device checks.
- Physical Xperia L3 / Android 8.1 frame-time, memory, thermal, visual and touch acceptance remains owner testing.

## Acceptance criteria
1. Island terrain bounds are approximately 84 m across, with the same 1 m/unit scale and unchanged player/building/prop dimensions.
2. Player starts with one usable fishing rod.
3. Item catalogue and actor inventory handle wood, fruit, raw fish, cooked fish and fishing rod without breaking existing calls.
4. Fruit is visibly present, collectable and represented in inventory.
5. Pond is visibly a pond with fish stock; fishing requires a rod, consumes stock and grants raw fish.
6. Existing shore fishing and campfire cooking still work.
7. One autonomous AI visibly becomes hungry, selects fruit, approaches, collects through the shared interaction interface and eats it to restore hunger.
8. AI has no player camera/input/HUD and no per-frame global scans.
9. Gen 7/8/9 automated regressions pass.
10. Gen 10 Godot validation and Android debug APK export/archive verification succeed, or any blocker is precisely documented. CI success is not physical-device acceptance.

## Priorities and fallbacks
1. Protect Gen 9 movement, touch controls, character rig, camp, physics, fishing and cooking.
2. Mandatory vertical slice: catalogue/inventory, starting rod, one fruit source, one hungry AI that finds and eats fruit.
3. Mandatory world feature: functional pond with visible fish and rod-gated catch, provided integration remains stable.
4. Compact island must retain metre-scale objects; if coordinate scaling destabilises collision or camp access, revert only the risky landmark moves and report the reduced scope rather than shrinking objects.
5. If fruit restock is unstable, use fixed finite stock with explicit depletion.
6. If pond fishing integration is unstable, retain the real pond and fish stock with a simple single catch interaction; defer fish animation, not rod gating or inventory correctness.
7. If direct steering meets obstacles, stop safely and retry/reselect; obstacle-aware navigation is deferred, not simulated.
8. If time tightens, drop animation and visual polish first. Do not drop automated regression coverage or Android export.
9. If a source/API mismatch appears at the integration gate, stop and report it; do not conceal it by implementing an incompatible parallel system.

## Device/performance budgets
- One additional AI actor only; primitive low-poly fruit/fish meshes; small fixed fish stock; few extra physics bodies; no new high-resolution textures.
- Keep Compatibility renderer, current 60 FPS cap and both Android ABIs.
- Refresh AI target observations on a modest timer; no per-frame full-scene scans.
- Avoid native extensions, external models, network services, microphone/audio dependencies and mandatory LLMs.
- These are conservative design budgets, not measured Xperia L3 performance claims.

## Delivery and approval boundaries
- Expected: Gen 10 source changes on the isolated branch, updated sprint documentation, Godot validation evidence and a debug APK artifact with `Gen10-` prefix.
- Open a draft PR only if a coherent runnable increment and CI evidence are available.
- No merge, production signing, release, publication, deployment or installation without separate explicit owner approval.
- Gen 8 and Gen 9 acceptance/baselines remain unchanged until the owner explicitly accepts them.
- Report weighted evidence-backed completion, source commit, branch/PR, test and workflow links, APK artifact, known limitations and remaining physical-device checks.
