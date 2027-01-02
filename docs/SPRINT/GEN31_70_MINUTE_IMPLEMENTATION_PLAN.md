# Gen 31 — Expandable Scientific World Foundation

**Status:** Gen31 implementation, final review, exact-head Godot 4.8 validation, temporary-debug-key APK build and independent artifact verification complete. Owner-device acceptance remains owner-controlled.  
**Allocation:** 70 minutes total (60-minute implementation/verification block + protected 10-minute final review).  
**Scoring:** 100 evidence-weighted points; the timebox is not a quality waiver.  
**Engine/target:** Godot 4.8, GL Compatibility, Android-first; preserve Android 8.1 / API 24 floor and Xperia L3 compatibility.  
**Branch:** `feature/gen31-expandable-scientific-world-foundation`  
**Base branch:** `feature/gen30-android-runtime-performance-assurance`  
**Base commit:** `d140c291245bfe10ee87910f7589c7d027c254fb`  
**Reviewed application source inherited from Gen30:** `f0590546acf0cf40dbb612662408464b2935a07f`  
**Gen30 status at preparation:** Android CI APK built and verified; owner-controlled physical-device acceptance remains separate. PR #38 remains open/draft/unmerged.

## 1. Mission

Deliver the smallest real, integrated foundation for an expandable scientific world: a data-driven environment/resource definition seam and one complete deterministic resource lifecycle, using the existing world clock and save contract.

The chosen vertical slice is the existing **fruit-tree lifecycle**. It already has finite fruit stock, harvest interaction, visible stock, and a regrowth concept. Gen31 should make that lifecycle authoritative, deterministic, bounded, and persistent rather than introduce a second parallel ecosystem.

Do not turn Gen31 into a full ecology, climate, or world-streaming generation. It must leave Frank's existing cognition, survival, navigation, supported actions, natural-resource-only start, and save compatibility intact.

## 2. Repository audit — observed facts

Reviewed the Gen30 branch at base commit `d140c291245bfe10ee87910f7589c7d027c254fb`, including the current application tree, scripts, tests, project settings, and CI workflow definitions.

### Existing foundation
- `project.godot` targets Godot 4.8 and GL Compatibility, caps the project at 60 FPS, and retains the existing Android project identity.
- `scripts/main.gd` constructs the island, natural resource field, natural interactables, player, resident, navigation region, Gen26 persistence, and Gen30 telemetry. The environment is currently a single deterministic island.
- `scripts/natural_resource_field.gd` uses fixed seed `19019`, bounded placement attempts, stable string IDs, and creates 18 natural wood/stone objects.
- `scripts/survival_interactable.gd` already supports finite fruit stock (capacity 5), harvesting, visible-stock updates, and a 45-second regrowth interval.
- The current fruit regrowth clock is accumulated in per-node `_process(delta)`. The elapsed regrowth clock is not among the fields restored/saved by `scripts/world_state_manager.gd`; only fruit stock is persisted. A reload can therefore reset the remaining regrowth delay. This is the clearest Gen31 vertical-slice gap.
- `scripts/world_state_manager.gd` provides stable-ID interactable persistence and currently stores stock/depletion fields in the legacy world registry. It commits the Gen26 shared snapshot before mirroring registry state; preserve and test this contract rather than casually replacing it.
- `scripts/gen26_world_persistence.gd` owns persisted `_world_time_seconds`, advances it during active simulation, and uses a deliberately conservative offline policy. Offline catch-up advances passive survival only; it does not invent world events. The clock is currently private, so Gen31 needs a narrow read-only accessor rather than a competing clock.
- Existing regression coverage includes Gen19 resource-only world, Gen27 resource transactions/simulation correctness, Gen26 persistence/recovery, Gen28 action/navigation, and Gen29 decision-cycle tests. There is no dedicated Gen31 resource-lifecycle regression yet.
- The current validation workflow has branch-specific push triggers and will need an explicit Gen31 branch entry. The Android APK process must be generation-specific and gated on exact-head validation plus final review.

### Confirmed gap versus hypothesis
**Confirmed:** fruit stock is saved but the fractional/remaining regrowth progress is not; regrowth is frame-driven in each interactable rather than coordinated through an authoritative world-time seam.

**To verify before changing:** harvest/save failure ordering across inventory and resource registry; whether the current fruit-tree scene always supplies enough visual stock nodes; exact startup ordering for a new coordinator; and any additional Gen30 performance limits from its final handover.

Do not treat unverified hypotheses as existing defects.

## 3. Refined scope

### In scope — one complete vertical slice
1. **Authoritative environment time**
   - Expose a read-only `get_world_time_seconds()` accessor from Gen26 persistence.
   - Use this existing simulation clock for lifecycle deadlines.
   - Do not use wall-clock Unix time for fruit regrowth; do not add a competing clock.
   - Preserve Gen26's offline policy: background/offline catch-up does not silently advance ecology or create resources.

2. **Small data-driven definition**
   - Represent the fruit-tree lifecycle parameters as a validated Godot-native Resource definition (or the smallest existing data representation if a custom Resource adds needless burden).
   - Define stable type ID, maximum stock, and regrowth interval in one source of truth.
   - Validate positive interval, non-negative stock, and capacity bounds at load/startup.
   - Do not build a general-purpose plugin, schema framework, or dynamic mod loader.

3. **One bounded environment coordinator**
   - Add a small coordinator that registers only lifecycle-enabled interactables.
   - Evaluate due work on a coarse scheduled tick, not every rendered frame and not by scanning every world entity.
   - Process only due entries; cap catch-up work by the small stock capacity.
   - Keep environment state authoritative and visuals as a projection of that state.

4. **Fruit lifecycle**
   - Harvest one fruit only when inventory capacity and interaction rules permit.
   - Decrement stock and set the next due simulation-time only after a valid harvest.
   - Restore fruit stock, next due time, and visual stock consistently after save/load.
   - Regrow only when the authoritative simulation clock reaches the deadline; retain fractional remaining time through save/load.
   - Never exceed capacity, instantly regrow on load, duplicate stock, or reset the due time on repeated scene initialization.
   - Return a resource to full stock through the same deterministic lifecycle, with bounded processing.

5. **Persistence and compatibility**
   - Extend the existing stable-ID world registry minimally to persist the lifecycle deadline/state.
   - Preserve old Gen19/Gen26 saves and existing schema compatibility; add a migration/default only if required by observed data.
   - Audit inventory/resource write ordering. If the existing path can report a successful harvest when its resource-state commit fails, fix that narrow transaction and test it; do not redesign all persistence.
   - A failed save must not be recorded by Frank as a verified successful world action.

6. **Integration and evidence**
   - Add focused deterministic lifecycle tests and retain the complete inherited Gen10–Gen30 regression suite.
   - Verify fresh-world natural-resource-only start and player/Frank interactions.
   - Build and independently verify a Gen31 Android debug APK from the exact final verified commit.

### Explicitly out of scope
- Full weather, climate, day/night, seasons, soil simulation, water flow, and hydrology.
- Full ecology, food webs, animal populations, reproduction, and population dynamics.
- Large continents, procedural planet expansion, region streaming, chunk loading/unloading, or multiplayer.
- New AI abilities, cognition redesign, survival redesign, or changes to Frank's learning rules.
- Starter house, starter camp, free resources, or starter equipment.
- New telemetry SDKs, external profiling libraries, paid services, cloud services, or network dependencies.
- Renderer, Android minimum API, ABI, package identity, signing identity, or Godot version changes.
- Broad persistence architecture rewrite, speculative ECS adoption, and nonessential cross-generation refactoring.

Record genuinely nonessential discoveries in the Gen32 deferred-work register with evidence, impact, dependencies, and acceptance criteria. Do not defer correctness, data integrity, required compatibility, or anything needed for this fruit lifecycle to work.

## 4. Technology and open-source review

Review performed against the Godot 4.8 documentation and current project dependencies. No third-party runtime dependency is justified for this vertical slice.

| Candidate | Evidence and fit | Decision |
|---|---|---|
| Godot `Resource` / `.tres` definitions | Native typed resource data can hold editable lifecycle parameters and be loaded through Godot's resource system. No third-party code or runtime service. | **Adopt narrowly** for one fruit-tree definition if it remains smaller than a hard-coded schema. |
| Gen26 persisted simulation clock | Already authoritative and persisted; it is the correct source for deterministic lifecycle deadlines. | **Reuse**; expose a read-only accessor. Do not add a clock plugin or wall-clock dependency. |
| Godot `Timer` / SceneTree scheduling | Built-in, low-overhead scheduling suitable for coarse coordinator ticks. | **Adopt** one coordinator timer or equivalent scheduled callback; no per-frame entity scan. |
| `RandomNumberGenerator` | Built-in seeded RNG can reproduce a sequence for a fixed seed/state, but its algorithm is documented as an implementation detail. | **Reuse existing fixed-seed placement only**. Fruit regrowth itself needs no randomness. Do not depend on PCG32 internals for long-term save compatibility. |
| FastNoiseLite / NoiseTexture2D | Already relevant to terrain/graphics work, but not needed to implement a finite resource lifecycle. | **Do not expand use in Gen31**; no terrain rewrite or noise dependency. |
| Third-party ecosystem/simulation framework | Adds licensing, Android compatibility, integration, memory, maintenance, and long-term version risks without a demonstrated need for one resource lifecycle. | **Reject for Gen31**; build the narrow native seam. Reassess only if future measured scope warrants it. |
| Godot low-level Servers / custom scheduler | Godot documents these as lower-level performance tools with extra complexity and manual resource management. Current world scale does not justify them. | **Do not adopt** unless profiling demonstrates a bottleneck. |

### Research sources
- Godot 4.8 ResourceUID: https://docs.godotengine.org/en/4.8/classes/class_resourceuid.html
- Godot 4.8 ResourceLoader: https://docs.godotengine.org/en/4.8/classes/class_resourceloader.html
- Godot 4.8 SceneTreeTimer: https://docs.godotengine.org/en/4.8/classes/class_scenetreetimer.html
- Godot 4.8 SceneTree: https://docs.godotengine.org/en/4.8/tutorials/scripting/scene_tree.html
- Godot 4.8 RandomNumberGenerator: https://docs.godotengine.org/en/4.8/classes/class_randomnumbergenerator.html
- Godot 4.8 Time: https://docs.godotengine.org/en/4.8/classes/class_time.html
- Godot 4.8 performance using Servers: https://docs.godotengine.org/en/4.8/tutorials/performance/using_servers.html
- Godot 4.8 background loading: https://docs.godotengine.org/en/4.8/tutorials/io/background_loading.html

**Licensing/maintenance/compatibility outcome:** use only engine-native facilities shipped with Godot 4.8; no new third-party licence, native binary, Android ABI, network, update, or maintenance burden is introduced. Any new source/resource file remains part of the project's own code and is tested in the existing Android export.

## 5. Proposed implementation sequence

1. Re-fetch Gen30 branch head and verify this plan's base is still current; inspect Gen30 final handover and APK gate.
2. Confirm Gen26 clock semantics and add the narrow getter with a regression assertion.
3. Define the smallest typed resource lifecycle data source and validation test.
4. Add the coordinator and register only the fruit-tree interactable.
5. Replace frame-delta fruit regrowth with due simulation-time and persist the deadline.
6. Audit harvest commit ordering; fix only demonstrated failure/duplication behaviour.
7. Add Gen31 lifecycle tests, including save/load and restart replay.
8. Integrate branch-specific Godot 4.8 validation and a Gen31 exact-head gated Android APK workflow.
9. Run the inherited suite, main-scene smoke, deep review, and exact-head validation.
10. Build the Android debug APK from the exact final source commit; verify package, version, min/target SDK, both ARM ABIs, GL Compatibility, debug certificate, model/native assets, source commit, ZIP integrity and SHA-256.
11. Complete the final 10-minute review, correct findings, rerun affected tests and rebuild if application code changes.

## 6. 70-minute sprint allocation

| Phase | Minutes | Work |
|---|---:|---|
| Repository recheck and contract confirmation | 5 | Re-fetch exact base, inspect Gen30 handover, clock, resource and save contracts |
| Data/clock seam | 10 | Definition validation and read-only authoritative clock API |
| Coordinator and lifecycle | 15 | Bounded scheduler, fruit harvest/regrowth, stable state |
| Persistence and failure safety | 10 | Deadline save/load, schema compatibility, transaction failure handling |
| Focused tests and integration | 10 | Lifecycle matrix and inherited regressions |
| Exact-head build preparation / validation gate | 10 | Branch workflow, exact source validation, gated APK setup |
| Protected final review | 10 | Full diff, security/data integrity/compatibility review, fix findings, rerun affected tests |
| **Total** | **70** | |

If any hard gate remains incomplete, record the actual elapsed time, evidence, blocker and remaining work; request/record a separately authorised continuation block. Do not remove the final review or claim completion from an earlier APK.

## 7. Evidence-weighted acceptance — 100 points

| Work package | Points | Required evidence |
|---|---:|---|
| Existing contracts and data definition | 10 | Godot 4.8 import succeeds; invalid definitions are rejected; no duplicate source of truth |
| Authoritative clock and bounded coordinator | 15 | Coordinator uses Gen26 simulation time; no competing clock; bounded scheduled work; no per-frame whole-world scan |
| Complete fruit lifecycle | 20 | Harvest, finite stock, due-time regrowth, visual projection, capacity cap and stable IDs all work |
| Determinism and persistence | 20 | Fixed seed/time replay; save/reload preserves stock and remaining time; no instant/duplicate regrowth; old saves remain readable |
| Interaction and failure correctness | 10 | Inventory capacity, actor/player/Frank interactions, failed persistence, action verification and rollback/commit paths are tested |
| Inherited regression and Android compatibility | 10 | Gen10–Gen30 suite, main-scene smoke, Gen19 resource-only start, Gen27 transaction/correctness, Gen28 action/navigation, Gen29 cognition, Gen30 telemetry/persistence all pass |
| Exact-final-commit Android APK | 10 | Gated build from exact validated application commit; package/version/SDK/ABI/signature/assets/integrity and checksum independently verified |
| Final review and evidence handover | 5 | Protected final review complete; full diff reviewed; findings fixed/retested; Gen32 handoff and limitations recorded |
| **Total** | **100** | |

**Hard gates (not waivable by points):** no competing clock; no resource duplication or loss; no false verified-success memory; no corrupt/overwritten valid save; no regression of the natural-resource-only start; no unbounded per-frame processing; no Android compatibility regression; APK must match the exact final verified commit.

## 8. Focused test matrix

Create `tests/gen31_environment_lifecycle_test.gd` and add it to the branch's validation workflow.

- Definition: valid fruit-tree definition loads; zero/negative interval, invalid capacity and malformed IDs fail safely.
- Placement: fixed seed produces the same resource set and stable IDs; existing 18-resource baseline remains unchanged.
- Harvest: one valid harvest changes inventory and stock exactly once; full inventory or out-of-range actor changes neither.
- Regrowth boundary: stock does not increase immediately before deadline; increases at/after deadline; never exceeds capacity.
- Clock: pause/resume and large frame delta do not create a second clock or wall-clock jump; background catch-up follows the existing passive-only policy.
- Persistence: save halfway through the interval, reload, and verify the same remaining simulation time; reload repeatedly without resetting or duplicating stock.
- Replay: identical seed, harvest sequence and simulation-time sequence produce identical lifecycle states.
- Failure: injected save/registry failure cannot be learned as successful harvest or produce duplicated inventory/resource stock.
- Bounded work: scheduled coordinator does not scan all world nodes per rendered frame; a large due interval is capped by finite stock.
- Integration: player and Frank retain supported interactions; natural resources, survival, navigation and cognition remain intact.

## 9. Backup tasks (only if primary work is blocked or complete)

Priority order:
1. Add focused compatibility/migration tests for existing Gen19/Gen26 world-state saves.
2. Add deterministic placement replay assertions for the existing 18-object natural resource field.
3. Add a bounded lifecycle diagnostic snapshot (registered resources, due items processed, lifecycle errors) behind test/debug use only.
4. Improve Gen31-to-Gen32 evidence/deferred-work handover and test traceability.

Do not use backup tasks to add weather, new resource types, new AI abilities, or visual redesigns.

## 10. Android package and workflow contract

- Package identity remains `com.pearemichael.godotfrankensteinengine`.
- Expected generation metadata: version `0.31.0`, versionCode `32`.
- Preserve Godot 4.8, GL Compatibility, min SDK 24, target SDK 35, ARMv7 and ARM64 unless a demonstrated compatibility blocker is found and separately approved.
- Use a temporary CI-only Android debug key. Never use production signing credentials.
- Add the Gen31 branch to the Godot validation push triggers and include the new lifecycle test in the inherited suite.
- Create a Gen31-specific gated APK workflow that requires successful exact-head Godot validation and a reviewed gate record; verify no application/test/export inputs changed between validated source and APK gate commit.
- Build from the exact final verified application commit; verify APK package metadata, version, SDKs, both ABIs, signature, embedded model/native assets, archive integrity and SHA-256.
- APK is a validation artifact only. No install on the owner's physical device without separate explicit approval.

## 11. Protected boundaries and completion state

Implementation, protected final review, exact-head Godot 4.8 validation, temporary-debug-key Android APK build and independent verification are complete. The application/test source was validated at `8f9b81eb56f569d04a058901c60401756055714e` (push run `53317427638` and pull-request run `53317431449`). Reviewed gate commit `6232c9ae5f55dcaa1ba3bfdc72eefd71d0614233` passed the APK workflow [53317665960](https://github.com/PeareMichael/Godot-frankenstein-engine/actions/runs/53317665960); its application/test/export inputs were confirmed identical to the validated source. Artifact ID `18473587099` contains the verified Gen31 APK and evidence.

Gen31 CI deliverables are complete. This does not authorise PR merge, production signing, release, publication, deployment, distribution, or physical-device installation. Report CI validation separately from Xperia L3 owner-device acceptance. Owner-device installation, visual/gameplay/performance profiling and acceptance remain owner-controlled. Any nonessential deferral must be recorded in Gen32's deferred-work register; essential defects remain Gen31 work.

## 12. Sprint start and execution checklist

- [x] Owner confirms the Gen31 scope and sprint start.
- [x] Gen30 base branch head re-fetched and verified against `d140c291245bfe10ee87910f7589c7d027c254fb`.
- [x] Gen30 final handover and exact APK evidence reviewed during sprint preparation.
- [x] No competing Gen31 implementation branch was used; work remains on the dedicated branch and draft PR #39.
- [x] Gen31 validation and exact-head gated APK workflows prepared.
- [x] Baseline retry passed before implementation (`53315038790`).
- [x] Protected approval boundaries preserved.

## 13. Final code review record

- Reviewed the complete 18-file PR diff, including runtime integration, Gen26 persistence, stable-ID world registry, tests, Android export settings and both workflows.
- The coordinator uses one 0.5-second Godot Timer and visits only explicitly registered lifecycle resources; each resource processes at most its finite stock capacity per due tick. No per-rendered-frame whole-world scan or third-party runtime dependency was introduced.
- Lifecycle deadlines use the existing Gen26 simulation clock. Offline passive-survival catch-up freezes environment time and the coordinator suspends lifecycle processing during catch-up.
- Gen26 schema 3 remains authoritative for actor inventory and world-object state. The legacy Gen19 registry is a mirror; failed authoritative saves roll back inventory, fruit stock and deadlines.
- The inherited autonomous-resident test exposed a reproducible interaction-distance dead zone. Navigation fallback tolerance was aligned with the actual interaction reach; the existing smoke test now passes without weakening its recovery assertion.
- The Gen27 transaction fixture now supplies the Gen26 clock required by Gen31 fruit harvesting. The Gen31 focused test also covers invalid type/capacity/interval definitions and failed-regrowth persistence rollback.
- Godot 4.8 resource import, main-scene smoke, all inherited regressions, dedicated Gen31 lifecycle, navigation tests and separate-process persistence all passed on the exact final application/test source SHA above.
- Android identity and compatibility settings remain unchanged: package `com.pearemichael.godotfrankensteinengine`, version `0.31.0` / code `32`, min SDK `24`, target SDK `35`, ARMv7 and ARM64, Godot 4.8 GL Compatibility.
- APK workflow review: no manual dispatch; build is triggered only by a reviewed gate-record commit with `[build-gen31-apk]`, checks the successful validation run and exact source SHA, and rejects changes to application/test/export inputs between validation and build. Temporary debug signing only.
- The APK workflow generated only a temporary CI Android Debug signature and independently verified package/version, min/target SDK, both ARM ABIs, embedded model/native assets, archive integrity and SHA-256.
- APK SHA-256: `40cfbe72f0c1bcaf6d6cf049cf7ee906dd002d689e874fe185e7844d073ee091`; artifact ID `18473587099`; expiry 2027-02-01.
- No PR merge, production signing, release, publication, deployment, distribution, or owner-device installation has occurred.
