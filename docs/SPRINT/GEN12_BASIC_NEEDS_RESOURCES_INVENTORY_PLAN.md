# Gen 12 — Frank's Basic Needs, Resources & Inventory (60-minute advanced sprint)

## Status
**IMPLEMENTATION COMPLETE — AWAITING OWNER-DEVICE ACCEPTANCE.** Owner started the 60-minute sprint and clarified the survival state rules. Gen 12 implementation, protected deep review, final validation and Android debug APK export have completed on the isolated branch. Physical Xperia L3 testing remains outstanding.

## Goal
Turn the existing FRANKENSTEIN resident into a basic autonomous survival agent. He must monitor hunger, hydration and stamina; understand the consequences of neglecting them; discover and use real world resources; collect and consume food through his own inventory; drink from the freshwater pond; and rest at the camp bedroll. His needs and inventory must persist locally.

This is a focused survival vertical slice, not an island redesign or a crafting/building generation.

## Owner intent
Frank is no longer only a character who talks. He must look after himself:
- Hunger becomes critical and causes death if ignored.
- Hydration becomes critical and causes death if ignored.
- Stamina becomes critical and causes him to pass out.
- He should recognise warning levels and choose the correct action before reaching a critical state.
- He must find resources, collect and carry them in his own inventory, and use them to fulfil his needs.
- He should operate autonomously and offline, without requiring the player to tell him what to do.

## Starting point and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 11 source branch: `feature/gen11-frankenstein-offline-ai`.
- Exact Gen 11 starting head: `44e6bd4ecd12321ab9f6695dc89f7ff45cf3b7db` (PR #13 head).
- Gen 12 branch: `feature/gen12-basic-needs-resources-inventory`, created directly from that exact Gen 11 head.
- Gen 11 PR #13 remains open, draft and unmerged, based on Gen 10. Physical Xperia L3 owner acceptance of Gen 11 is still outstanding. Do not claim Gen 11 or Gen 12 is owner-accepted.
- Preserve all Gen 11 identity, avatar, nameplate, speech bubble, text chat, local memory, perception, autonomous movement and offline behaviour.
- Preserve the Gen 10 shared ActorResources inventory and survival_interactable contract; extend them rather than creating parallel systems.
- Preserve Gen 8 island/camp, Gen 7 animation and shared interactions, touch joystick/D-pad/swipe controls, camera, physics props and cooking/fishing/harvesting.
- Godot 4.8, GDScript, Compatibility renderer, Android landscape, API 27 minimum, Sony Xperia L3 / Android 8.1 / 3 GB RAM target. Keep both configured ARM ABIs.
- No third-party AI models, network services, native plugins or new runtime dependencies.

## Repository inspection findings
- `scripts/actor_resources.gd` already defines a shared item catalogue and inventory methods: add, has, remove, consume, has_tool, get_count and inventory snapshot. Current items include wood, fruit, raw fish, cooked fish and fishing rod.
- `scripts/autonomous_resident.gd` is the existing Frank controller. It already has hunger, energy (to be evolved into stamina without losing saved values), fruit seeking/eating, rest state, bounded perception, deterministic decisions, speech, episodic memory and ConfigFile persistence.
- `scripts/survival_interactable.gd` is the shared player/AI interaction contract. Fruit collection already adds fruit to the interacting actor's own ActorResources; fishing and cooking use the same inventory contract.
- `scripts/main.gd` creates the fruit tree, the fish-stock inland pond, the central camp and a CampBedroll. The pond currently supports fishing only; the bedroll is currently scenery with collision rather than an AI rest interaction.
- The existing Gen 11 memory file is `user://frankenstein_memory.cfg`, schema version 1. It stores hunger, energy, curiosity, traits and bounded episodes, but does not yet persist inventory or hydration.

## Design decisions
1. **One source of truth:** Frank continues to use his existing child `ActorResources`; never create an AI-only inventory or bypass resource interactions.
2. **Food:** retain the existing fruit-tree interaction. Frank collects fruit into his inventory, then consumes it to restore hunger. Keep raw/cooked fish item definitions and player cooking/fishing unchanged; autonomous fishing is optional only if it fits after the core loop.
3. **Hydration:** extend the existing inland freshwater pond with a distinct drink action while preserving its existing fish-stock and rod-gated fishing behaviour. Drinking restores hydration directly at the pond; no canteen/water-container crafting is introduced in this basic slice.
4. **Stamina:** evolve Gen 11's energy need into the user-facing stamina need. Add a real rest interaction at the existing CampBedroll. Preserve/migrate existing saved energy values as stamina.
5. **Consequences:** at a configurable critical stamina threshold, Frank enters an unconscious/pass-out state and cannot move or perform actions until recovery allows him to wake. At a configurable critical hunger or hydration threshold, he enters a persistent dead state and stops autonomous actions. Do not queue_free the resident or silently reset him.
6. **Decision making:** use a small deterministic priority/utility selector based on urgency, time-to-critical, resource availability and distance. Frank should seek food, seek freshwater or seek rest as appropriate, interrupt lower-priority goals when a more urgent need appears, and retry safely when a target is unavailable.
7. **Persistence:** bump the existing ConfigFile schema and migrate schema v1 saves safely. Preserve actor identity, traits and episodes; persist hunger, hydration, stamina, terminal state and inventory counts. Validate/clamp loaded values and tolerate missing/corrupt/old save data.
8. **Presentation:** preserve the exact two-line nameplate (`FRANKENSTEIN` then `"Frank"`) and existing speech/chat. Add concise contextual speech for hungry, thirsty, tired, drinking, eating, resting, passing out and death. Do not redesign the HUD or add a third nameplate line.
9. **No fake capability:** only add a need if a real action/source can satisfy it. Do not add crafting, farming, construction, advanced ecology, complex pathfinding or a new AI framework.

## 60-minute workload
The first 50 minutes are implementation and continuous testing. Minutes 50–60 are protected exclusively for deep review, the explicit problem/fix checklist, required fixes and verification. The Android APK workflow must not start until this gate is complete.

### 00–05 — Baseline and integration gate
- Confirm branch head is the exact Gen 11 source above and inspect the current project/import/workflows.
- Run the existing Godot 4.8 import/main-scene smoke test and capture the Gen 11/10/9/8/7 regression baseline.
- Trace the real Frank ActorResources node, fruit-tree, pond and CampBedroll nodes before editing.
- Stop and report any unexpected source/API mismatch rather than inventing a second system.

### 05–15 — Three needs and survival consequences
- Implement hunger, hydration and stamina as bounded 0–100 needs with central configurable drain/restore/threshold values.
- Migrate existing Gen 11 energy to stamina; retain compatibility where needed by existing scripts/tests.
- Add warning/critical state evaluation and clear decision-readable need urgency.
- Implement pass-out/unconscious behaviour at critical stamina and terminal death at critical hunger or hydration.
- Ensure needs continue to update while Frank is unconscious, so critical hunger/thirst can still cause death.

### 15–27 — Real resource actions for water and rest
- Add a freshwater drink action to the existing inland pond without breaking fish stock, fishing-rod gating, fish visuals or existing fishing tests.
- Add a shared rest interaction to the existing CampBedroll; only a valid actor in range may rest, and rest restores stamina over time.
- Keep the existing fruit tree as Frank's food source.
- Expose semantic observations/affordances so Frank can distinguish edible food, drinkable water and rest points.
- Keep collision and interaction range consistent with the existing world scale.

### 27–37 — Frank's inventory and persistence
- Keep the existing ActorResources child as Frank's own inventory.
- Add safe inventory snapshot/restore support if required; preserve all existing public methods and item IDs.
- Persist inventory counts together with needs in the existing local save file.
- Migrate schema v1 saves (energy becomes stamina; existing hunger, curiosity, traits and episodes remain intact) to the new schema without data loss.
- Test inventory add/consume, insufficient stock, invalid item IDs, save/reload and corrupted/missing save fallback.
- Do not add an inventory screen unless the core loop is complete early; a small debug-readable inventory snapshot is sufficient.

### 37–48 — Autonomous survival decision loop
- Replace the hunger-only goal choice with a deterministic selector for food, water and rest.
- Prioritise the need most at risk, considering urgency, depletion rate, distance and source availability.
- Food loop: perceive fruit tree → approach → collect into ActorResources → consume from inventory → restore hunger.
- Water loop: perceive inland pond → approach → perform drink interaction → restore hydration.
- Rest loop: perceive CampBedroll → approach → perform rest interaction → recover stamina → wake/continue.
- Add target-loss, depleted/unavailable-source, blocked-movement, retry cooldown and interruption handling to avoid loops.
- Frank must decide and act without player prompts and with no network access.

### 48–50 — Focused acceptance checks before review
- Add/run targeted tests for each need's drain, warning and critical consequence.
- Test food collection/consumption, water drinking, rest interaction, autonomous priority switching and inventory/need persistence.
- Confirm player fishing, rod checks, fruit collection, campfire cooking, joystick/touch controls and Frank's Gen 11 communication still work.

### 50–60 — Protected deep review, checklist and fixes
- Inspect the complete Gen 12 diff and runtime behaviour, including need thresholds, action reachability, inventory underflow, save migration, death/pass-out state transitions, timers, target validity and retry loops.
- Review performance and memory: no per-frame world-wide scans, unbounded arrays, unnecessary allocations, heavy assets or new native dependencies.
- Explicitly list every defect, incomplete requirement and regression risk found.
- Fix all required issues and rerun directly affected tests plus the broad Gen 11/10/9/8/7 regression suite.
- Confirm Godot 4.8 import, main-scene startup, Android export preset, API 27 minimum and both ARM ABIs.
- Only after the checklist is resolved and validation passes may the Android debug APK workflow be started. If a critical issue remains, block the APK and report it accurately.

## Acceptance criteria
1. Frank has hunger, hydration and stamina values that change over simulated time and remain within 0–100.
2. Frank recognises low and critical needs and selects actions before critical failure where resources are available.
3. Hunger can be restored by collecting fruit into his own inventory and consuming it.
4. Hydration can be restored by interacting with the inland freshwater pond; pond fishing remains functional.
5. Stamina can be restored by resting at the camp bedroll.
6. Critical stamina causes a visible/logically testable pass-out state; Frank later wakes after recovery.
7. Critical hunger or hydration causes a persistent dead state; Frank does not continue acting or silently respawn.
8. Frank's inventory and needs survive save/reload; existing schema v1 saves migrate safely.
9. The agent uses existing shared inventory/interactable contracts and does not bypass resource stock or interaction range.
10. Existing Gen 11 identity, avatar, nameplate, speech/chat, memory and autonomy remain intact.
11. Existing Gen 10/9/8/7 gameplay and regression tests pass.
12. Godot 4.8 validation passes and a generation-first Android debug APK is built and archive-verified after the review gate. Physical-device acceptance remains owner testing.

## Time-box priorities and fallbacks
1. Mandatory: three needs, consequences, persistent Frank inventory, fruit collection/consumption, autonomous food seeking.
2. Mandatory: drinkable pond interaction and autonomous hydration seeking.
3. Mandatory: bedroll rest interaction and autonomous stamina recovery/pass-out handling.
4. If the full utility selector proves too large, use a deterministic urgency-ranked priority selector; do not hard-code hunger as the only need.
5. If schema migration is risky, preserve schema v1 read support and write schema v2 only after validated load; never discard the old save.
6. If an interaction cannot be made safe within the timebox, retain the resource/source and clearly report the blocked action; do not fake a successful restore.
7. Drop optional inventory UI, fish-seeking AI, animations and polish before dropping survival tests or regressions.
8. No new third-party dependency is required; built-in Godot/GDScript is the fallback and preferred implementation.

## Validation and delivery
- Godot 4.8 headless import, main-scene startup and expanded smoke tests.
- Gen 11/10/9/8/7 regression suite, especially avatar isolation, dialogue/chat, memory, player joystick/touch controls, island/camp collision, fruit stock, pond fishing, cooking, inventory safety and shared interactions.
- Android export preset must retain API 27 compatibility and both ARM ABIs; preserve Compatibility renderer.
- Generation-first artifact names: `Gen12-Godot-Frankenstein-Engine.apk` and `Gen12-Godot-Frankenstein-Engine-Android`.
- The APK is a debug build, not a production release. CI success is not owner-device acceptance.
- No merge, production signing/release, publication, deployment or owner-device installation without separate explicit approval.
- PR #13 (Gen 11) remains open, draft and unmerged. Gen 12 work should be proposed in a separate draft PR targeting `feature/gen11-frankenstein-offline-ai`.


## Preparation checkpoint
- Preparation branch was created from the exact Gen 11 PR #13 head `44e6bd4ecd12321ab9f6695dc89f7ff45cf3b7db`.
- The preparation plan is committed at `f39bf34e2af4d8fb474c84e285852fc614ee8980`.
- Android export configuration was pre-staged without running a build: export preset now targets `Gen12-Godot-Frankenstein-Engine.apk`, version name `0.12.0`, version code `12`; both `armeabi-v7a` and `arm64-v8a` remain enabled.
- The Gen 12 Android APK workflow is manual-dispatch-only and uses the Gen 12 artifact name. It has no push or pull-request trigger, so implementation commits cannot accidentally build an APK before the protected review.
- Current preparation branch head after documentation and export-pipeline staging: `b0f711054f8b74112f57d35a9bf654e50482b61c`.
- No gameplay source, scene or test implementation has been changed. No validation workflow or APK workflow has been started.


## Owner clarification and implementation checkpoint (2026-12-31)
- Hunger or hydration reaching the low/critical threshold causes temporary unconsciousness; Frank wakes after the short pass-out interval. If hunger OR hydration reaches exactly zero, he dies permanently.
- Stamina does not cause deprivation death or the hunger/thirst pass-out. Initially Frank only seeks sleep at a near-critical stamina threshold. After his first two-second sleep cycle he recovers exactly 5 percentage points, wakes, and records the experience as learned knowledge. That learned rule is persisted; on later cycles he proactively seeks sleep at the higher warning threshold, repeating short five-point sleep cycles until recovered.
- Food and collected freshwater are consumable resources in Frank's own ActorResources inventory. Fresh water is an inventory item; he collects it at the inland pond and consumes it to hydrate.
- Implementation begun on the Gen 12 branch: needs drain, temporary pass-out/death transitions, five-point sleep recovery, fruit/food inventory use, pond water collection/consumption, bedroll discovery, schema v1-to-v2 save migration and inventory restore validation.
- Expanded smoke tests now cover Gen 12 needs, inventory water definition, bedroll/pond discovery, five-point sleep recovery, pass-out/wake, death at zero, and the existing autonomous fruit loop.
- Still required: execute Godot 4.8 CI validation, inspect/fix every failure, complete protected deep review, and only then dispatch the manual Android debug build. No APK build has been started.


## Deep-review checklist (in progress)
- [x] Godot 4.8 project import and main-scene startup passed on the reviewed candidate.
- [x] Gen 12 package version metadata advanced to 0.12.0 / version code 12; both Android ARM ABIs remain enabled.
- [x] Smoke test verifies needs, inventory resources, sleep learning, pass-out/wake, death at zero and previous-generation controls/world/interaction regressions.
- [x] Review caught and fixed a smoke-test parse error and stale Gen 11 Android version assertion; subsequent validation passed.
- [x] Review added renewable fruit stock and in-world need warnings.
- [x] Review caught a missing inventory-chat response due to a source replacement mismatch; added the inventory and full survival-status response explicitly.
- [x] Final post-review Godot 4.8 validation passed: workflow run 52983544356 at commit 699e8c6f700dd0d99c36340f078eae787eff62e0.
- [x] Final Android export configuration verified: Gen12 filename, version 0.12.0/code 12, Compatibility renderer retained, both ARM ABIs enabled.
- [x] Android artifact workflow verified to upload only the generation-first Gen12 debug APK after its protected gate.
- [x] Reran Godot 4.8 import/startup and full regression smoke test against the final post-review code; all passed.
- [x] Inspected final workflow/artifact naming and Android export preset.
- [x] Ran the post-review Android debug export; APK archive integrity and artifact upload passed.
- [x] Downloaded the workflow artifact and independently rechecked the APK ZIP structure; both ARM libraries are present.


## Final review result
- Review and code/test fixes are complete. The final post-review validation run passed.
- Remaining delivery gate: produce and archive-verify the Gen12 Android debug APK. No merge, production release, publication, deployment or owner-device installation is authorized by this sprint.


## Final Gen 12 build and delivery
- Controlled post-review build trigger commit: `b356671b3ee6260b3f7423951b2451821722043d`. The connected GitHub actions interface did not expose manual workflow dispatch, so the workflow was given a narrowly gated push marker `[build-gen12-apk]`; ordinary pushes and pull requests cannot export APKs.
- Android build workflow run: `52983733469` — success.
- Artifact: `Gen12-Godot-Frankenstein-Engine-Android`, artifact ID `18337247341`, uploaded 2026-12-31, expires 2027-01-07.
- APK: `Gen12-Godot-Frankenstein-Engine.apk`, 55,593,757 bytes.
- APK SHA-256: `de307bb0fc2c06f77eb8c68246746f4db10f2e42c39a6009e29ca703923afb1f`.
- APK ZIP integrity: passed; no compressed archive errors.
- APK contains both `lib/armeabi-v7a` and `lib/arm64-v8a` native libraries.
- Android version name/code: `0.12.0` / `12`.
- This is an Android debug build, not a production release. Owner-device install, survival-loop play test, battery/performance behaviour and save migration on the Xperia L3 remain untested.
- PR #14 remains draft and unmerged. Gen 11 PR #13 remains separate, open and unmerged. No production signing/release, publication, deployment or installation occurred.
