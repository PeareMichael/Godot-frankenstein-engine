# Gen 26–31 Forward Development Plan

**Status:** Planning complete; Gen26 implementation is already active.  
**Accepted baseline:** Gen25 consolidated working foundation.  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Engine:** Godot 4.8, GL Compatibility, Android-first.  
**Physical compatibility target:** Sony Xperia L3 (I3312), Android 8.1.  
**Plan branch:** `docs/gen25-accepted-baseline-and-generation-plans`

## Baseline and execution rules

Gen25 is the accepted forward baseline for all work from Gen26 onward. The Gen26 implementation branch already exists and must continue from its existing work; do not create a replacement branch or duplicate PR. The Gen26 sprint specification remains the authoritative implementation brief for that active sprint.

Every generation:
- starts from the latest accepted/consolidated predecessor, not an obsolete historical baseline;
- preserves all existing working systems and save compatibility;
- uses the smallest coherent implementation that establishes the planned end-state architecture;
- adds automated regression tests and evidence for every acceptance criterion;
- produces a fresh Android APK from the exact generation head, with package/version, signature type, ARM64 and ARMv7 ABIs, and artifact upload verified;
- treats physical-device visual, functional, performance and thermal checks as a separate owner acceptance gate;
- never merges, production-signs, releases, publishes, deploys or installs to the owner's device without explicit approval;
- does not claim a capability merely because a data model, UI label or placeholder exists.

**World invariant:** a new world begins with natural/environmental resources only. Do not add a starter house, shelter, camp, settlement, starter tools or supplies.

**Authority invariant:** AI proposes or selects actions; authoritative simulation systems validate and execute them. Presentation, optional language models and UI must not become sources of world truth.

## Sprint duration and 70-minute execution plans

**Timebox policy:** Gen26 onward: every generation is planned as one 70-minute implementation sprint. The 70 minutes is a focused engineering window, not permission to waive acceptance criteria: if tests, exact-head APK verification or evidence are incomplete at minute 60, report the verified score and remaining work honestly, then continue in a clearly labelled follow-on session. Do not compress or skip safety, regression or artifact checks to force a 100% result.

**Gen26 exception:** the already-running Gen26 sprint was explicitly recorded as a 70-minute sprint. Its actual record is retained; it will not be retrospectively relabelled as 60 minutes. Gen26 remains the active implementation and delivery gate before Gen27 begins.

Each 70-minute generation uses this common execution cadence, adapted to its technical focus:
- **00–05 min — Orient and protect:** confirm predecessor commit, inspect existing implementation/tests, identify risks and preserve working behaviour.
- **05–15 min — Contract and test design:** settle the smallest coherent implementation slice, define test cases and map acceptance evidence.
- **15–48 min — Implement:** make focused code changes and add/extend automated tests; keep the project buildable.
- **48–60 min — Verify and harden:** run focused tests, fix defects, then run the relevant inherited regression subset.
- **60–70 min — Delivery evidence:** run full validation/build where feasible, verify the fresh exact-head APK and record commit, CI, artifact and remaining gaps. If the full build takes longer, continue verification after the timebox without claiming the sprint fully complete.

### Per-generation 70-minute focus

| Generation | 00–05 orientation | 05–15 contract | 15–48 implementation focus | 48–60 verification focus | 60–70 delivery focus |
|---|---|---|---|---|---|
| Gen27 | Map authoritative state owners and Gen26 interfaces | Tick order, clock and invariant contracts | Add executable invariants, stable event identity/idempotency and bounded-step fixes | Seeded repeatability, save/load, catch-up chunk/interruption and invalid-value tests | Full regression/build evidence; fresh Gen27 APK verification |
| Gen28 | Trace one existing autonomous task end to end | Canonical action record and bounded retry/recovery rules | Connect target validation, navigation progress/stuck detection and authoritative interaction completion | Reachable/blocked/removed/depleted target scenarios; cancellation and interruption tests | Full regression/build evidence; fresh Gen28 APK verification |
| Gen29 | Map existing perception, memory, dialogue and goal pathways | Canonical cognition-cycle and knowledge provenance contracts | Unify one grounded cognition loop, provenance/uncertainty and bounded goal selection | Observation→memory→goal→action→verified outcome loop; contradiction/offline tests | Full regression/build evidence; fresh Gen29 APK verification |
| Gen30 | Capture repeatable baseline workload on Xperia L3 | Define measurement method and provisional budgets from observed data | Instrument lifecycle/resource metrics and fix the highest evidenced bottleneck | Suspend/resume, process recovery, save/catch-up and bounded-growth tests | Build/ABI/package checks and device evidence; fresh Gen30 APK verification |
| Gen31 | Map world state, generation, resources and presentation boundaries | Define subsystem registration, units, cadence and persistence contracts | Implement the modular registry/contracts and one real end-to-end environmental subsystem | Seed/config reproducibility, validation, migration and subsystem isolation tests | Full regression/build evidence; fresh Gen31 APK verification |

The technical scope, exclusions, dependencies, acceptance criteria and completion gates below remain authoritative. A 70-minute plan prioritises a coherent vertical slice; it does not guarantee every criterion can be completed in that window.

---

## Generation sequence

| Generation | Name | Primary outcome |
|---|---|---|
| Gen26 | Authoritative Simulation Persistence | A recoverable persistent world with bounded offline catch-up. |
| Gen27 | Simulation Correctness | A deterministic, testable simulation core with explicit time, state and action invariants. |
| Gen28 | Autonomous Navigation and Action Reliability | Frank can plan, navigate, execute, recover and complete supported world tasks reliably. |
| Gen29 | Unified Cognition and Learning | One coherent cognitive loop connects perception, memory, reasoning, learning and action. |
| Gen30 | Android Runtime and Performance Assurance | The simulation runs reliably within measured mobile CPU, memory, storage, thermal and lifecycle budgets. |
| Gen31 | Expandable Scientific World Foundation | A data-driven, extensible world model supports richer environmental systems and scientific experimentation. |\n| Gen32 | Final Project Consolidation and Forward-Plan Overhaul | A verified project-wide audit, consolidated architecture and next-phase roadmap. |

---

# Gen27 — Simulation Correctness

**Purpose:** Turn the existing simulation into a predictable, internally consistent system before increasing Frank's autonomous capabilities.

### Objectives
1. Establish one authoritative simulation clock and documented tick order.
2. Make simulation state transitions deterministic where the current systems permit.
3. Eliminate duplicated or contradictory ownership of needs, resources, tasks and world state.
4. Ensure save/load and offline catch-up cannot produce impossible or duplicated outcomes.
5. Provide diagnostics that explain why an action or state transition occurred.

### In scope
- Inventory every active simulation subsystem and identify its authoritative owner, inputs, outputs, tick frequency and persistence contract.
- Define a central simulation-step contract: input snapshot, perception/update, decision, action validation, world mutation, needs/environment update, event recording and persistence checkpoint. Adapt ordering to the actual existing architecture; document any intentionally separate schedules.
- Use fixed or bounded simulation steps for stateful systems where appropriate; avoid large unbounded frame-delta updates.
- Add stable simulation event IDs and idempotency protection for committed world mutations.
- Define invariants for needs, health, inventory quantities, resource depletion, object identity, action state and simulation time.
- Add deterministic seeded test fixtures and reproducibility tests for systems that claim deterministic behaviour.
- Test pause/resume, long frames, catch-up chunk boundaries, save/reload and interrupted updates.
- Add structured diagnostics for rejected actions, invalid state, duplicate events and invariant violations.
- Correct existing bugs uncovered by tests without changing intended game design unnecessarily.

### Explicit exclusions
- Do not add new survival mechanics, resources, crafting trees, weather, seasons or new agent capabilities merely to make tests interesting.
- Do not redesign Frank's cognition or navigation; those are later generations.
- Do not replace the engine or renderer.
- Do not weaken validation to make failing tests pass.

### Dependencies
- Gen25 accepted baseline.
- Gen26 authoritative snapshot and offline catch-up must be completed and verified before Gen27 is considered complete.
- Existing Gen16–25 regressions remain mandatory.

### Acceptance criteria
- [ ] A documented authoritative ownership map exists for all live simulation state.
- [ ] Simulation tick order and clock semantics are explicit and covered by tests.
- [ ] Core invariants are executable tests, not documentation alone.
- [ ] Repeating a committed event or retrying a failed save cannot duplicate world mutations.
- [ ] Same seeded fixture and same inputs produce equivalent results for every subsystem declared deterministic.
- [ ] Save/load and offline catch-up preserve invariants across chunk sizes, interruption and resume.
- [ ] No negative, NaN, infinite or out-of-range values can silently enter authoritative state.
- [ ] Full inherited regression passes.
- [ ] Fresh exact-head Android APK is built and independently checked.

### Deliverables
- Simulation ownership and tick-contract documentation.
- Invariant and deterministic regression suite.
- Fixes to existing simulation correctness defects.
- Fresh Gen27 Android APK and CI evidence.

### Completion gate
Do not start Gen28 implementation until the correctness suite is green and the Gen27 APK artifact is verified. Unresolved non-deterministic subsystems must be labelled honestly and bounded by explicit tests.

---

# Gen28 — Autonomous Navigation and Action Reliability

**Purpose:** Make Frank reliably translate an intention into a feasible, observable, completed action in the actual world.

### Objectives
1. Connect perception, target selection, path planning, movement and interaction through one traceable action lifecycle.
2. Ensure Frank can reach valid targets using the real world geometry.
3. Detect blocked, unreachable, invalid or stale goals and recover without endless repetition.
4. Complete supported tasks only when their world effects have actually occurred.
5. Preserve action progress and safely resume or cancel actions across saves and offline transitions.

### In scope
- Audit existing movement, collision, navigation, interaction range, resource targeting and action execution before adding systems.
- Define a canonical action record: action ID, goal, target stable ID, preconditions, status, phase, start time, timeout/retry budget, result and cancellation reason.
- Build or improve navigation using the existing Godot-compatible navigation/physics architecture; avoid introducing heavyweight dependencies without measured need.
- Validate targets against current world state and reachability before committing to a goal.
- Add stuck detection using actual displacement/progress, not arbitrary timers alone.
- Add bounded recovery: re-path, select a safe alternate approach, abandon stale target, or report blocked/failed.
- Ensure interaction checks use authoritative distance, line-of-sight or other relevant preconditions where implemented.
- Prevent two incompatible actions from controlling movement or mutating the same target concurrently.
- Make resource gathering and other existing supported actions complete only after validated world mutation and inventory/state updates.
- Expose truthful current action, target, phase, failure and completion information to the HUD/diagnostics.
- Persist action state safely; on restore, validate target and preconditions before resuming, otherwise cancel with a recorded reason.
- Add deterministic navigation/action scenarios with obstacles, removed targets, depleted resources, unreachable goals and interruptions.

### Explicit exclusions
- Do not add new crafting, building, combat, social or scientific actions.
- Do not invent animation-driven success when simulation state has not changed.
- Do not make Frank omniscient or allow navigation to bypass collisions/world constraints.
- Do not add multiplayer or remote pathfinding services.

### Dependencies
- Gen27 simulation correctness and authoritative action/state contracts.
- Gen26 persistence for save/resume of action lifecycle.
- Existing world collision, resource identity and interaction systems.

### Acceptance criteria
- [ ] A single canonical action lifecycle is used by supported autonomous tasks.
- [ ] Valid reachable targets are approached and interacted with in repeatable test scenarios.
- [ ] Unreachable, removed, depleted or stale targets terminate or recover within bounded retries.
- [ ] Stuck detection distinguishes no progress from legitimate waiting/slow movement.
- [ ] Failed or cancelled actions do not falsely consume resources or report completion.
- [ ] Successful actions produce the expected authoritative world and inventory changes exactly once.
- [ ] Movement respects collision and interaction constraints.
- [ ] Save/load during each supported action phase safely resumes or cancels with a reason.
- [ ] HUD activity labels always match the real action lifecycle.
- [ ] Full inherited regression and fresh exact-head Android APK verification pass.

### Deliverables
- Canonical action lifecycle and navigation/recovery implementation.
- Automated navigation and action reliability scenarios.
- Failure diagnostics and action-state HUD integration.
- Fresh Gen28 Android APK and CI evidence.

### Completion gate
Every supported action included in the generation must have a success test, failure test and interruption/recovery test. Unsupported actions must not be represented as working.

---

# Gen29 — Unified Cognition and Learning

**Purpose:** Consolidate Frank's perception, intent formation, memory, reasoning, learning and action selection into one grounded cognitive cycle.

### Objectives
1. Ensure Frank reasons from the world he can actually perceive and the information he has actually learned.
2. Connect dialogue, memory retrieval, causal learning, goals and autonomous action without parallel contradictory pathways.
3. Distinguish observation, remembered fact, inference, hypothesis and uncertainty.
4. Make learning durable, useful and testable rather than merely accumulating text.
5. Keep optional local language-model inference optional and subordinate to simulation truth.

### In scope
- Map existing Gen25 conversation/retrieval, experience, working memory, long-term memory, learned facts, traits, goals and autonomous decision systems.
- Define a canonical cognition cycle: perceive current observations → retrieve relevant memory → interpret intent/context → form or revise goal → reason/select candidate action → validate against capability and world state → execute through Gen28 action interface → observe outcome → learn/update memory.
- Use provenance for every stored or retrieved knowledge item: direct observation, dialogue assertion, external/source evidence, inferred relation or hypothesis.
- Track confidence/uncertainty and time/context where relevant; allow correction and forgetting/decay policies only where justified.
- Prevent unsupported language-model claims from becoming authoritative world facts or executable actions.
- Connect player dialogue to the same memory and world-grounded knowledge used by autonomous reasoning.
- Add goal persistence, priority and interruption rules that avoid thrashing between competing goals.
- Define bounded context/retrieval budgets for Android and graceful behaviour when optional model inference is unavailable.
- Add memory consolidation/deduplication and relevance controls to avoid unbounded growth.
- Provide explainability diagnostics: what observation/memory influenced a goal, why an action was selected/rejected and what outcome changed the agent's knowledge.
- Add tests for follow-up dialogue, compound questions, conflicting evidence, uncertain answers, false assumptions, learning from success/failure and save/reload continuity.

### Explicit exclusions
- Do not claim human-level general intelligence, consciousness or scientifically validated cognition.
- Do not require cloud access or a large on-device model for core simulation.
- Do not let generated text directly mutate authoritative world state.
- Do not add arbitrary personality traits or memory volume without a measurable purpose.

### Dependencies
- Gen27 deterministic/consistent simulation and state ownership.
- Gen28 reliable perception-to-action and action outcome reporting.
- Gen26 persistence and migration for durable cognition state.
- Gen25 grounded conversation/retrieval foundation retained and extended.

### Acceptance criteria
- [ ] One documented cognition cycle is used by dialogue and autonomous goal/action selection.
- [ ] Memory items retain provenance and uncertainty metadata.
- [ ] The system distinguishes observed facts from inferred or hypothesised claims.
- [ ] Contradictory evidence can be represented and resolved without silently overwriting provenance.
- [ ] Goal selection is bounded, explainable and resistant to rapid oscillation.
- [ ] Action selection passes through authoritative capability/precondition validation.
- [ ] Outcomes feed back into experience/learning only when verified by simulation.
- [ ] Core cognition continues offline without optional model/network availability.
- [ ] Memory/context growth has documented and tested bounds.
- [ ] Dialogue and autonomous behaviour share relevant memory without leaking irrelevant context.
- [ ] Save/load preserves cognitive continuity and migrations are tested.
- [ ] Full inherited regression and fresh exact-head Android APK verification pass.

### Deliverables
- Unified cognition-cycle architecture and decision trace.
- Provenance-aware memory/learning integration.
- Goal management and cognition regression suite.
- Fresh Gen29 Android APK and CI evidence.

### Completion gate
Demonstrate a closed loop in automated scenarios: Frank observes a fact, stores/retrieves it, uses it to select a feasible action, performs that action, verifies the outcome and updates knowledge. Include a scenario where evidence is uncertain or contradictory.

---

# Gen30 — Android Runtime and Performance Assurance

**Purpose:** Establish measured, repeatable mobile runtime reliability on the actual Android target, including lifecycle, resource budgets and long-running simulation stability.

### Objectives
1. Measure and control CPU, memory, rendering, storage and thermal pressure.
2. Make startup, pause/resume, backgrounding, process death and recovery reliable.
3. Keep the world responsive during simulation, cognition and catch-up.
4. Ensure the target Android device can run the supported experience without avoidable crashes or resource exhaustion.
5. Provide repeatable profiling and release-candidate evidence rather than relying on assumptions from desktop CI.

### In scope
- Establish repeatable performance scenes and workload profiles based on actual Gen29/28/27 gameplay.
- Measure startup time, frame pacing, CPU time, memory/RSS where available, scene/object counts, save duration/size, catch-up throughput and battery/thermal behaviour.
- Profile on Xperia L3 (I3312, Android 8.1) as the compatibility target; use other devices only as additional evidence, not substitutes.
- Set realistic budgets after baseline measurements; record methodology, device state, build type and workload.
- Optimise measured bottlenecks in rendering, physics, navigation, cognition, memory retrieval, allocations and persistence.
- Add distance/visibility-based presentation management or LOD only where profiling demonstrates value and visual correctness can be preserved.
- Ensure backgrounding saves a consistent checkpoint, pauses or limits expensive foreground work and resumes without duplicated progression.
- Handle low-memory process death, storage-full, corrupt-save and interrupted-write paths safely.
- Bound offline catch-up work per frame/launch and provide user-visible progress or status when needed.
- Test long sessions, repeated suspend/resume, repeated world loads and save growth.
- Verify both ARM ABIs, package metadata, Android permissions, signing type and embedded assets/models.
- Keep optional inference resource usage isolated and gracefully disable it when memory/thermal budgets require.

### Explicit exclusions
- Do not chase arbitrary FPS targets without reproducible measurements.
- Do not remove simulation correctness or world detail simply to improve a single benchmark.
- Do not change the minimum Android version without a documented compatibility decision.
- Do not production-sign, publish, deploy or install to the owner's phone without explicit approval.
- Do not treat emulator results as physical-device performance evidence.

### Dependencies
- Gen27 stable simulation timing.
- Gen28 bounded navigation/action workloads.
- Gen29 bounded cognition/memory workloads.
- Gen26 persistence and offline catch-up.
- Physical Xperia L3 access for device-level acceptance.

### Acceptance criteria
- [ ] Reproducible performance workload and measurement methodology are documented.
- [ ] Baseline and post-optimisation CPU, memory, frame pacing, startup and save/catch-up metrics are recorded.
- [ ] Agreed device budgets are met or deviations are explicitly documented with mitigation.
- [ ] No unbounded growth in memory, object count, queues, logs or save size during the defined soak test.
- [ ] Repeated pause/resume and process-death recovery preserve world consistency.
- [ ] Low-storage and failed-save scenarios do not destroy the last valid save.
- [ ] Catch-up remains bounded and responsive under the agreed workload.
- [ ] Physical-device smoke and soak tests are recorded on Xperia L3.
- [ ] Both ARM ABIs and APK metadata are verified.
- [ ] Full inherited regression and fresh exact-head Android APK verification pass.

### Deliverables
- Android profiling report and performance budgets.
- Measured optimisation changes and regression guardrails.
- Lifecycle/soak/device test evidence.
- Fresh Gen30 Android APK and CI evidence.

### Completion gate
No performance claim is accepted without device, build, workload and measurement evidence. If the Xperia L3 cannot meet a target, record the measured limitation and a practical reduced-load policy rather than hiding the failure.

---

# Gen31 — Expandable Scientific World Foundation

**Purpose:** Establish a modular, data-driven world architecture that can grow into a richer scientific environment without coupling simulation truth to graphics or requiring a rewrite for every new system.

### Objectives
1. Define extensible world/environment data contracts and subsystem boundaries.
2. Support interacting environmental systems through explicit state, rules, units and time scales.
3. Separate world generation, simulation, presentation and agent perception.
4. Make scientific parameters inspectable, reproducible and testable.
5. Provide a safe foundation for future expansion into climate, hydrology, ecology, geology and more complex agents.

### In scope
- Audit the existing terrain, resource registry, world seed, natural-resource-only starting world, environment variables and presentation systems.
- Define modular world subsystem interfaces with explicit ownership, update cadence, persistence, units, bounds and dependency relationships.
- Introduce a data-driven registry/configuration approach for environmental materials, resources and parameters; avoid hard-coded cross-system references.
- Preserve deterministic world generation from a recorded seed and versioned generation parameters.
- Define spatial query/region interfaces that can scale beyond a single small scene without requiring every decorative object to become a simulation entity.
- Establish a clear distinction between:
  - authoritative simulated entities and environmental state;
  - derived scientific fields/aggregates;
  - decorative rendering and visual effects;
  - agent observations and remembered knowledge.
- Provide a minimal environmental-system integration example using only data and mechanics already supported by the project; do not fabricate a full climate/ecology simulator.
- Add unit-aware parameter definitions, validation ranges and documented conversion rules for quantities that will participate in scientific calculations.
- Add reproducibility fixtures: same seed/configuration produces equivalent world structure and initial state.
- Add subsystem registration/versioning and migration rules so later environmental modules can be added without breaking old saves.
- Provide developer diagnostics/inspection for world parameters and subsystem state, with no requirement for a full player-facing editor.
- Preserve Android memory/performance budgets established in Gen30.
- Document extension contracts for future climate, water, soil, plant ecology, geology, seasons and multi-agent systems without claiming those systems are implemented.

### Explicit exclusions
- Do not attempt to implement every scientific domain in Gen31.
- Do not add large-scale world streaming or massive agent populations without profiling and a separate scope.
- Do not turn decorative foliage or terrain textures into authoritative scientific state.
- Do not add starter buildings, tools or supplies to fresh worlds.
- Do not claim scientific validity without validated equations, units, data sources and test evidence.
- Do not sacrifice mobile performance or save compatibility for architectural abstraction.

### Dependencies
- Gen27 simulation correctness and clock.
- Gen28 reliable world interaction and spatial queries.
- Gen29 agent perception, provenance and learning interfaces.
- Gen30 measured Android budgets and lifecycle guarantees.
- Gen26 versioned persistence and migration.

### Acceptance criteria
- [ ] World subsystem contracts define state ownership, update cadence, units, persistence and dependencies.
- [ ] World generation inputs are versioned and reproducible from seed/configuration.
- [ ] Authoritative state, derived fields, presentation and agent observations are distinct.
- [ ] At least one minimal modular environmental subsystem is registered, persisted, updated and tested end to end using real supported project data.
- [ ] Adding a second test subsystem does not require editing unrelated core systems beyond documented registration/interfaces.
- [ ] Invalid units, out-of-range parameters and dependency cycles are rejected with diagnostics.
- [ ] Existing natural-resource-only world start and save migration remain intact.
- [ ] New subsystem state survives save/load and offline catch-up according to its declared policy.
- [ ] Reproducibility tests pass for supported deterministic world-generation paths.
- [ ] Android performance budgets and inherited regressions remain satisfied.
- [ ] Fresh exact-head Android APK is built and independently verified.

### Deliverables
- Expandable world/environment architecture and extension guide.
- Versioned data/configuration contracts and one end-to-end subsystem example.
- Deterministic world-generation and migration tests.
- Fresh Gen31 Android APK and CI evidence.

### Completion gate
Gen31 is complete when the architecture demonstrates a genuinely extensible subsystem contract and one working example, not when a long list of future scientific features has merely been stubbed.

---

## Cross-generation regression and delivery checklist

For every generation, the completion report must distinguish:
1. implemented code;
2. automated tests passed;
3. exact commit SHA and CI run;
4. fresh APK artifact and verification details;
5. physical-device evidence, if performed;
6. known limitations and remaining work.

A generation is not complete solely because its planned time elapsed or its branch contains code. A fresh exact-head APK is a required deliverable. Owner-device acceptance is reported separately.

## Forward sequencing rule

Gen26 remains active until its own acceptance gates are satisfied. Gen27 starts only after Gen26's persistence/offline foundation and APK deliverable are verified. Each later generation starts from the latest accepted predecessor and must not overlap changes that would undermine the active generation's authoritative contracts.

No later-generation work should be pulled into an earlier sprint merely because it is convenient. Record discoveries as follow-up scope and keep each generation's acceptance criteria measurable.


---

## Pre-implementation overhaul checkpoint

Before continuing Gen26–Gen31 beyond the current active work, use the separate readiness audit:
[`docs/SPRINT/PRE_IMPLEMENTATION_OVERHAUL_GEN26_31_READINESS_AUDIT.md`](PRE_IMPLEMENTATION_OVERHAUL_GEN26_31_READINESS_AUDIT.md).

This checkpoint reconciles the accepted Gen25 baseline, active Gen26 work, dependencies, risks and documentation drift. It does not renumber or replace Gen26. The audit is evidence-bounded and requires each generation to repeat targeted code-level reconnaissance before implementation.

## Gen32 — Final Project Consolidation and Forward-Plan Overhaul

Gen32 runs **after Gen31** and is deliberately separate from the pre-implementation checkpoint. Its detailed implementation-ready specification is:
[`docs/SPRINT/GEN32_FINAL_PROJECT_CONSOLIDATION_PLAN.md`](GEN32_FINAL_PROJECT_CONSOLIDATION_PLAN.md).

Gen32 is a 70-minute evidence-led audit/consolidation sprint. It reconciles every generation's actual code, tests, CI, APK and device evidence; audits end-to-end architecture and technical debt; safely consolidates documentation; and produces the next dependency-aware development roadmap. It does not automatically promote a new baseline or authorise merge, release, deployment or installation.

## Audit corrections and authoritative planning rules

- Gen25 consolidated working foundation is the accepted forward baseline, as explicitly promoted by the owner on 2027-01-01.
- Gen26 remains active on its existing branch and PR #32; its identity and work are preserved.
- All generations, including Gen32 and future generations, use a 70-minute sprint window.
- The 70-minute timebox never waives tests, inherited regressions, exact-head APK verification or evidence. Incomplete gates remain open and continue in a follow-on session.
- A previous-generation or previous-head APK is never a substitute for the fresh APK required from the current generation's exact final head.
- Physical-device acceptance is separate from CI/emulator evidence.
- No merge, production signing, release, publication, deployment or owner-device installation without explicit owner approval.
- Gen32's baseline recommendation requires explicit owner acceptance before promotion.
