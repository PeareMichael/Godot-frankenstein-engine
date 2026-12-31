# Gen 15 — Autonomous World Foundations

## Purpose

Gen 15 is the first implementation generation guided by **Frank's Vision**: an autonomous inhabitant who can discover, manipulate and transform a persistent physical environment, eventually developing from solitary survival into a village and civilisation.

This sprint is a first practical step, not an attempt to implement civilisation in one generation.

## Sprint parameters

- Timebox: 60 minutes, advanced sprint.
- Working branch: `feature/gen15-autonomous-world-foundations`.
- Base: `feature/gen14-curiosity-social-learning`.
- Source-only: do not build an APK.
- Preserve Godot 4.8, Compatibility renderer, Android API/device support, offline operation, existing survival behaviours and save compatibility.
- Do not merge, sign, release, publish, deploy or install without separate explicit approval.
- Keep the player as an observer/communicator in the intended product direction; Frank must not depend on player commands to act.

## Current baseline observations

- Gen 14 already has an autonomous resident, needs prioritisation, world scanning through the `survival_interactables` group, inventory, player-name memory, teaching facts and item transfer.
- `actor_resources.gd` currently provides a small data-defined inventory.
- `autonomous_resident.gd` already scans observations and has a `held_body` field, but does not yet expose a reusable autonomous physical-object manipulation loop.
- `main.gd` creates six generic physics props in the `grabbable` group; most surface trees, bushes and rocks are currently decorative rather than manipulatable resources.
- The existing player controller contains physical carrying behaviour. Avoid coupling Frank's future capabilities to player-only control code.
- The Gen 14 branch's latest documentation commit is `92acf78224290b0a7d423a8b85979b4a1e1858d1`; its push and pull-request validation runs both completed successfully.

## Sprint objective

Create the smallest reusable, testable foundation that lets Frank independently perceive and physically manipulate a suitable world object, remember the result, and make that capability extensible to future tools, material processing and construction.

## Planned work, in priority order

1. **Inspect and protect the baseline**
   - Trace current interactable contracts, Frank's state machine, physics props, inventory persistence and smoke tests.
   - Preserve existing survival, chat, memory migration and Android controls.

2. **Define reusable world-object affordances**
   - Give interactable objects explicit, queryable properties and supported actions (for example material/type, mass or size, availability, and pickup/move/drop capability).
   - Keep object actions validated by the object/world rather than hard-coding player input into Frank.
   - Decorative scenery must not become falsely manipulatable merely because it is visible.

3. **Add one autonomous manipulation vertical slice**
   - Frank identifies a suitable nearby object, chooses it for a meaningful goal or curiosity-driven investigation, approaches it, picks it up, carries it and places/drops it safely.
   - Include distance, validity, capacity/weight and physics-state checks as appropriate.
   - Ensure the behaviour does not interrupt urgent hunger, hydration or stamina needs.
   - Avoid endless chasing, repeated failed attempts or physics jitter.

4. **Connect action outcomes to learning**
   - Record what Frank attempted, what happened and the useful object properties/outcome.
   - Persist bounded, version-compatible memories.
   - Do not claim generalised reasoning or open-ended invention from a scripted proof of concept.

5. **Test and document**
   - Add deterministic smoke/regression tests for affordances, approach, pickup, carry/release, invalid targets, persistence where relevant and retained Gen 14/13/12 behaviour.
   - Run Godot 4.8 import/resource validation, main-scene startup and the complete smoke/regression suite.
   - Document limitations and the next dependency clearly.

## Success criteria

- Frank can independently select and manipulate at least one suitable physical world object without player commands.
- The object remains a real physics object and its state is coherent after pickup/release.
- The interaction uses a reusable object capability contract rather than a player-only input path.
- Frank can retain a bounded memory of the interaction/outcome.
- Existing survival and Gen 14 functionality remains regression-tested.
- CI passes, or any failure is explicitly reported with evidence.

## Explicitly out of scope for this 60-minute sprint

- Full terrain deformation or voxel digging.
- General-purpose open-ended crafting or arbitrary material chemistry.
- A complete sharpening/weapon system.
- Full cave generation, ecosystems, weather or day/night simulation.
- Workers, village management, civilisation systems or population simulation.
- General intelligence, unrestricted learning or claims of human-level reasoning.
- Replacing the entire world renderer or major visual redesign.
- APK export/build, signing, installation, merge, release or deployment.

## Important architectural direction

The object interaction layer should be reusable by future AI inhabitants and world systems. Frank's intelligence should select goals and actions; shared world objects should enforce what is physically possible. The player remains an observer and communication partner in the overall vision, not the operator who must make Frank act.

## Sprint completion report format

Report:
- Evidence-backed completion percentage.
- Implemented capabilities and changed files.
- CI/test results and exact commit.
- Remaining limitations and known risks.
- Recommended next step towards environmental manipulation, material transformation and independent learning.


## Initial sprint implementation report

### Delivered

- Added `scripts/world_object_affordance.gd`, a reusable capability contract for loose physical materials. It exposes a stable object ID, material type, mass, pickup eligibility and supported inspect/pick-up/move/drop actions.
- Registered the six existing loose physics props as manipulatable world objects, alternating their material metadata between wood and stone.
- Extended Frank's autonomous decision loop to occasionally select a nearby suitable object when urgent survival needs do not take priority.
- Added approach, pickup, short carry and release behaviour. Carried objects follow Frank; on release they return to the physics simulation.
- Added a memory of the material Frank picked up and the fact that he moved/rearranged it.
- Survival priorities interrupt object handling safely and clear an abandoned approach target.
- Added smoke/regression assertions for affordances, selection at a distance, approach, pickup, carry-follow, release and memory persistence.

### Validation evidence

- Godot 4.8 project import/resource validation: passed.
- Main-scene startup smoke test: passed.
- Full regression suite, including Gen 15 object handling and retained earlier-generation checks: passed.
- Push workflow run: [52996920019](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52996920019) — success.
- Pull-request workflow run: [52996929398](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52996929398) — success.
- Validated source commit: `b83f2dfe6e979df5ffea61403e85d71419cf665d`.

### Limitations and next dependencies

- The current manipulatable examples are the six existing simple physics props; their wood/stone labels are data metadata, not yet detailed natural stick/rock assets.
- Frank can move an object, but does not yet dig terrain, sharpen sticks, break or combine materials, craft tools, or use tools to affect other objects.
- World-object position changes are not yet saved as persistent world state across application restarts.
- The carry interaction is a deliberately small proof of concept, not yet a general-purpose manipulation/physics solver.
- No owner-device acceptance was performed and no APK was built.

### Sprint boundary

No merge, signing, release, publication, deployment or installation was performed. PR #17 remains a draft and unmerged.


## Persistent world-state extension

A further Gen 15 increment added `scripts/world_state_manager.gd`:

- Frank's released manipulatable objects are saved by stable object ID, position and rotation to `user://frankenstein_world.cfg`.
- The world-state manager loads this data during startup and restores saved positions as the loose world objects are created.
- Added a regression test that creates a fresh manager, reloads the saved state and verifies that the moved object returns to its saved position.

Latest validated code commit: `bd5d5bd9a5759a6ee8543f9c097048fd9c14d6bc`.

Validation after this extension:
- Push run [52997215121](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52997215121) — success.
- Pull-request run [52997223373](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/52997223373) — success.

The persistence is intentionally limited to the registered movable props and their transforms. It is not yet a complete world-state system for terrain deformation, resource regrowth, construction or all simulation entities.
