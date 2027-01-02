# Gen32 — Consolidation, Fruit-Bush Taxonomy and Deferred-Work Closure

**Status:** Prepared for owner review; implementation has NOT started.  
**Recommended timebox:** 70 focused engineering minutes, plus CI completion time; protect the final 10 minutes for deep review. This is a recommendation for the first Gen32 implementation block, not an instruction to start.  
**Engine/target:** Godot 4.8, GL Compatibility, Android-first; retain Android 8.1 / API 24 floor and Xperia L3 compatibility.  
**Repository:** `PeareMichael/Godot-frankenstein-engine`.  
**Branch:** `feature/gen32-consolidation-fruit-bush-migration`.  
**Preparation base:** Gen31 PR branch head `0fbe9953bc904898292846799a5bfbbf19c3c720` (Gen31 application/test source remains `8f9b81eb56f569d04a058901c60401756055714e`).  
**Gen31 protected status:** PR #39 remains open, draft and unmerged. Do not modify its validated application/test source or its APK.  
**Owner acceptance:** no physical-device installation or acceptance is implied.

## 1. Recommended Gen32 goal

Consolidate the Gen26–31 foundations without broad speculative refactoring, correct the world resource taxonomy so fruit-producing plants are low-growing ground bushes and wood resources are separate trees, and close only the highest-value demonstrated maintenance debt while retaining a fresh Android debug APK as the sprint deliverable.

**World-design rule (non-negotiable):**
- Fruit-producing plants are **fruit bushes**: low-growing, visibly rooted at ground level, with fruit borne on the bush. They are not trees and must not have a tall trunk/canopy tree silhouette.
- **Wood trees** are separate, upright trees harvested for wood.
- No fruit-producing trees remain in the world taxonomy. Decorative trees may remain purely decorative and must not be misrepresented as fruit bushes or wood-harvest resources.

Gen32 must make the visual representation, interaction taxonomy, stable type identity, persistence keys, tests and documentation agree with this rule.

## 2. Repository reconnaissance — current evidence

Inspected the current Gen31 PR branch at `c58415dc3e3058b8579477bd0898c88a16ef83fa`, its PR metadata, Gen31 validation/build records, Gen27 state map, Gen28 deferred register, and Gen29/30/31 sprint plans.

### Current Gen31 state
- PR #39: open, draft, unmerged; head `c58415dc3e3058b8579477bd0898c88a16ef83fa`, base `feature/gen30-android-runtime-performance-assurance`.
- Gen31 exact application/test source: `8f9b81eb56f569d04a058901c60401756055714e`.
- Seven later commits are documentation/gate-only; compare evidence shows no project, script, test, add-on, Android source, asset or export-preset changes after the validated source.
- Validation runs `53317427638` and `53317431449`: both passed all 30 steps on the exact source.
- APK run `53317665960`: successful; artifact `18473587099`; APK SHA-256 `40cfbe72f0c1bcaf6d6cf049cf7ee906dd002d689e874fe185e7844d073ee091`. Temporary CI Android debug signing only.
- Gen31 has not been installed or accepted on the owner's physical phone.

### Fruit-bush correction — exact implementation gap
The current source already separates wood harvesting from fruit collection at the interaction level, but the fruit side is still incorrectly represented and named as a tree:
- `scripts/main.gd::_build_fruit_tree()` creates a tall trunk, elevated crown and fruit spheres around 2.8 m above ground.
- `scripts/survival_interactable.gd` uses `interaction_kind = "fruit_tree"`, stable IDs such as `fruit_tree_apple_01`, and `fruit_stock` / `fruit_next_regrow_time`.
- `scripts/gen31_lifecycle_definition.gd` accepts only `stable_type_id == "fruit_tree"`.
- `data/gen31/fruit_tree_lifecycle.tres` declares the same identity.
- `scripts/gen31_environment_lifecycle.gd` registers only the old fruit-tree identity.
- `scripts/world_state_manager.gd` stores state under the interactable's stable-ID key and serialises stock/deadline fields.
- The current test `tests/gen31_environment_lifecycle_test.gd` tests the old tree identity and old save shape.
- The separate wood resource is `interaction_kind = "harvest_tree"`; `main.gd::_new_harvest_tree()` creates proper wood trees. Preserve this separate pathway.

This is not a cosmetic rename. It crosses visuals, interaction dispatch, lifecycle registration, stable IDs and saved-world identity.

### Existing durable foundations to preserve
- Gen26 schema 3 authoritative actor/world snapshot; Gen19 registry is a compatibility mirror.
- Gen27 transactional resource/inventory mutation and failure rollback.
- Gen28 canonical action lifecycle, navigation safety and bounded recovery.
- Gen29 integrated cognition/learning and evidence constraints.
- Gen30 runtime/persistence telemetry and Android compatibility work.
- Gen31 bounded scheduled resource lifecycle using Gen26 simulation time, persistent absolute deadlines and offline ecology freeze.
- Existing Android identity: package `com.pearemichael.godotfrankensteinengine`, Godot 4.8 GL Compatibility, min SDK 24, target SDK 35, ARMv7 + ARM64.

## 3. Research and adopt-versus-build decision

Research completed against the Godot 4.8 documentation and official Godot source:
- Godot's Compatibility renderer is explicitly intended for older/low-end mobile hardware and uses OpenGL; keep it for the Xperia L3 floor. Source: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
- Godot 4.8 lists Android 7.0 as the minimum OS for Compatibility and Android 9.0 for Forward+/Mobile. The exported-project baseline lists Android 7.0 for Compatibility. The project-specific Android 8.1 floor remains stricter than the engine minimum and must be retained. Source: https://docs.godotengine.org/en/4.8/about/system_requirements.html
- Godot's save-game guidance uses explicit persistent object identity and serialised dictionaries/JSON with FileAccess; the project already has a more developed schema-3 transactional system, so use the existing Gen26/Gen27 contract rather than introducing a parallel framework. Source: https://docs.godotengine.org/en/4.8/tutorials/io/saving_games.html
- Godot-native Resources and ResourceLoader/ResourceSaver are already used by Gen31 for the lifecycle definition. Reuse this small native contract; no new package is required. Source: https://docs.godotengine.org/en/4.8/classes/class_resourceloader.html
- Godot Engine is MIT-licensed; no third-party runtime library is proposed. Source: https://github.com/godotengine/godot

### Candidate assessment

| Candidate | Licence/maintenance/version | Android/performance/integration risk | Decision |
|---|---|---|---|
| Godot 4.8 built-in Resource, Timer, SceneTree, FileAccess and JSON | Engine-native; pinned engine already used | Lowest integration and package burden; existing tests and runtime already depend on these APIs | **Adopt/reuse** |
| Existing Gen26 schema-3 persistence + Gen27 transaction boundary | Project-owned, already regression-tested | Lowest migration risk if old IDs and state are migrated at the boundary and transaction rollback is preserved | **Extend; do not replace** |
| Third-party ecology/vegetation simulation framework | No specific candidate solves this narrow task; would require separate licence, maintenance, Godot 4.8 and Android review | Unnecessary dependency, binary/package/memory and migration risk | **Reject for Gen32** |
| Third-party save/migration library | Existing project system already provides schema validation, backup/recovery and separate-process tests | Parallel authority would risk save divergence and compatibility | **Reject** |
| New vegetation asset pack | Would require per-asset licence/attribution and mobile texture/mesh budget review; current bush can be built from primitive meshes | Asset pipeline and memory burden not justified for this taxonomy correction | **Build with native low-poly primitives** |

No external runtime dependency, paid API, network service, or new native extension is justified. Prototype the fruit bush with low-cost Godot primitive meshes in the project branch and compare against the old silhouette through scene smoke/structural tests; do not import a third-party pack.

## 4. Implementation design and ordered workload

### P0 — Taxonomy and persistence-safe migration (critical path)
1. Introduce the canonical fruit identity `fruit_bush` for lifecycle definitions and interactable dispatch. Rename the data asset and lifecycle symbols from fruit-tree wording to fruit-bush wording where practical.
2. Keep a narrow compatibility alias for legacy `fruit_tree` saves and old scene/config records. Convert the legacy identity to `fruit_bush` at load/restore boundaries; never create new fruit-tree identities.
3. Preserve stable object identity: map legacy stable IDs such as `fruit_tree_apple_01` to the canonical bush identity without creating a duplicate object or losing the old world-state registry entry. If a stable ID is retained for backward compatibility, document that it is a legacy identifier, not the current type taxonomy.
4. Preserve `fruit_stock`, `fruit_next_regrow_time`, maximum stock, absolute Gen26 simulation deadline and rollback semantics exactly. Do not reset regrowth clocks or replenish stock during migration.
5. Preserve Gen26 schema 3 as authority and Gen19 registry as mirror. A migration must be idempotent and safe if the process exits after the authoritative snapshot commits but before the mirror is updated.
6. Keep `harvest_tree` as the distinct wood-harvesting interaction; test that fruit-bush migration cannot turn a wood tree into a fruit source or vice versa.

### P1 — Correct visible world representation
1. Replace `_build_fruit_tree()` with `_build_fruit_bush()` and rename the scene node/group identifiers.
2. Build a compact, low-growing bush rooted at the terrain surface using a small cluster of low-cost primitive foliage/branch meshes. Place visible fruit within/around the bush canopy at reachable height, not high in a tree crown.
3. Remove the tall fruit trunk and elevated crown. The fruit bush must read visually as a bush from the current player camera and be clearly distinct from wood trees.
4. Preserve the existing fruit stock visibility/depletion synchronisation and interaction reach. Do not change island layout, world scale, or unrelated decorative vegetation.

### P2 — Regression and evidence
- Update Gen31 lifecycle tests to canonical fruit-bush identity while retaining legacy-save migration fixtures.
- Add tests for: old `fruit_tree` save migration; migration idempotency; preserved stock and absolute deadline; no duplicate stable IDs; legacy registry mirror recovery; canonical bush registration; rejection of fruit lifecycle on `harvest_tree`; wood harvesting remains functional; bush visual height/ground anchoring/absence of tree trunk; harvest/regrowth rollback; offline catch-up freeze.
- Run all inherited Gen10–Gen31 regressions, especially Gen26 separate-process persistence, Gen27 transaction rollback, Gen28 action/navigation, Gen29 cognition and Gen30 runtime/persistence tests.
- Run clean Godot 4.8 import, main-scene startup/smoke, focused lifecycle/migration tests and exact-head Android export validation.
- Produce a fresh `Gen32-Godot-Frankenstein-Engine.apk` and source archive `Gen32-Godot-Frankenstein-Engine-Source.zip` if the source/build gates pass. Temporary CI debug signing only.
- Physical-device acceptance remains owner-controlled.

### P3 — Deferred maintenance closure, only if time remains
Use the linked deferred-work register. Start with demonstrated warnings that can be resolved safely without destabilising the playable deliverable. Do not allow toolchain upgrades, broad refactors or cosmetic cleanups to displace the fruit-bush migration, regression integrity or APK delivery.

## 5. Recommended 70-minute schedule

| Time | Work | Exit evidence |
|---|---|---|
| 0–6 min | Confirm branch/base, PR #39 unchanged, baseline workflow and source hashes; run targeted pre-change inspection | Exact Gen31 baseline and test evidence recorded |
| 6–14 min | Implement canonical identity and compatibility migration in persistence/registration boundary | Old save maps once to canonical bush without stock/deadline loss |
| 14–28 min | Replace fruit-tree geometry with low-growing fruit bush; preserve separate wood trees | Scene smoke/structural assertions prove ground-level bush and distinct wood trees |
| 28–40 min | Update lifecycle registration and focused migration/transaction tests | New bush lifecycle and old-save migration tests pass |
| 40–50 min | Run focused Gen26/27/31 persistence/transaction regressions plus world smoke | No state loss, duplicate resources or failed rollback |
| 50–60 min | Integration, full inherited validation and APK gate readiness; resolve critical failures | Exact-head validation green; no unresolved P0/P1 defect |
| 60–70 min | Protected deep review: inspect full diff, migration failure paths, visual/interaction distinction, compatibility and performance; fix and rerun affected tests | Signed-off review checklist; only then allow reviewed debug APK gate |
| After timebox | CI APK export, independent verification and artifact upload | Fresh Gen32 artifact tied to the exact reviewed source; if CI fails, sprint remains open |

This schedule is a prioritisation guide, not a waiver. If the migration or validation takes longer, stop optional maintenance work first. Do not cut persistence tests or the final review.

## 6. Acceptance criteria — 100 evidence-weighted points

| Area | Points | Required evidence |
|---|---:|---|
| Correct fruit-bush taxonomy and visuals | 20 | Fruit source is a low-growing ground bush, no fruit tree silhouette; separate wood trees remain visibly distinct |
| Stable identity and legacy migration | 20 | Old fruit-tree save/registry records migrate idempotently; no lost stock/deadline and no duplicate object |
| Lifecycle and transaction correctness | 15 | Harvest, regrowth, inventory, stock and deadline retain atomic rollback and Gen26 time authority |
| Wood-tree separation and gameplay regressions | 10 | Wood harvesting remains independent; no type confusion |
| Persistence/restart/offline regressions | 15 | Gen26 schema 3, Gen19 mirror, separate-process restart, offline freeze and backup/recovery pass |
| Integration and inherited regressions | 10 | Godot 4.8 import, smoke, Gen27–31 and relevant earlier suites pass |
| Android package and artifact verification | 5 | Exact-head APK package/version/SDK/ABIs/signature/checksum/artifact verified |
| Deep review and documentation | 5 | Review checklist resolved; deferred register and evidence updated |
| **Total** | **100** | |

No points for physical-device acceptance can be claimed from CI. Device checks are a separate owner decision.

## 7. Test matrix

| Test group | Cases |
|---|---|
| Taxonomy | Canonical `fruit_bush` accepted; new `fruit_tree` creation rejected; `harvest_tree` remains wood-only |
| Migration | Old stable type and old stable IDs migrate; migration is idempotent; schema-3 state and Gen19 mirror both restore consistently |
| Data integrity | Fruit stock, due time and object identity unchanged; no double-counting; no duplicate stable IDs |
| Lifecycle | Harvest reduces stock once; due-time regrowth restores one unit; stock cap enforced; offline catch-up pauses ecology |
| Failure injection | Failed harvest save, failed regrowth save, and mirror-write failure preserve authoritative state and recover correctly |
| Visual structure | Bush anchored to ground, low height, fruit within bush canopy, no tall trunk/crown; wood trees remain upright |
| Interaction | Player and resident can identify/collect fruit from bush; wood tree still requires/channels wood harvest |
| Regression | Gen26 separate-process persistence; Gen27 inventory/world transaction; Gen28 action/navigation; Gen29 cognition; Gen30 telemetry/runtime; Gen31 lifecycle |
| Android | Clean Godot 4.8 import, min SDK 24, target SDK 35, ARMv7 + ARM64, GL Compatibility, APK archive/signature/checksum/artifact |

## 8. Backup tasks and stop rules

Backup tasks, in order:
1. Improve migration failure-injection coverage if the primary migration is already complete.
2. Add explicit visual classification/structural assertions for the fruit bush and wood tree.
3. Close one low-risk Gen32 deferred item with reproducible evidence.
4. Improve lifecycle test diagnostics and cleanup without changing runtime semantics.
5. Add concise world-resource taxonomy documentation and a small automated scene inventory assertion.

Stop/defer:
- Do not rewrite the Gen26 persistence manager or change schema 3 unless a demonstrated migration defect requires a minimal versioned migration.
- Do not replace the resource registry, action lifecycle, cognition core or renderer.
- Do not add climate, seasons, pollination, procedural ecology, new resource families, world streaming or LOD.
- Do not update Gradle/Kotlin/Android action majors merely to silence warnings without a separate compatibility branch and green end-to-end build.
- Do not change Android min SDK, package identity, production signing, release or deployment settings.
- No merge, production signing, release, publication, deployment, distribution or owner-device installation without separate explicit approval.

## 9. Start gate and owner decision

Preparation is complete when the owner has reviewed this plan and its deferred register. **No Gen32 implementation or APK build has started.** The next explicit owner instruction must be `Start Gen32` / `Go Gen32` or equivalent. Approval of safe remaining work can be given separately; it does not authorise protected actions.

