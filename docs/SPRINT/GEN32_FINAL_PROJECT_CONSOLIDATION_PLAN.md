# Gen32 — Final Project Consolidation and Forward-Plan Overhaul

**Generation:** Gen32 (after Gen31)  
**Sprint duration:** 70 minutes  
**Type:** Project-wide engineering audit, consolidation and forward-planning generation  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Starting point:** Latest accepted Gen31 head and its verified deliverables  
**Predecessor:** Gen31 — Expandable Scientific World Foundation

## Mission

After Gen31 is accepted, perform one comprehensive end-to-end review of the project as it actually exists. Reconcile all generations and user decisions against shipped code, tests, Android artifacts and device evidence; identify unfinished, missing, duplicated, obsolete, fragile or contradictory work; consolidate architecture and documentation without destabilising working systems; and produce the next implementation-ready long-term roadmap.

Gen32 is not a speculative rewrite and is not permission to silently change the project's purpose. The accepted product direction and owner decisions remain authoritative.

## Objectives

1. Establish an evidence-backed inventory of what the project genuinely implements.
2. Reconcile every generation's promised outcomes with code, tests, CI, APKs and physical-device evidence.
3. Identify gaps, deferred requirements, regressions, technical debt, duplicated systems and architectural inconsistencies.
4. Verify cross-cutting contracts for simulation authority, persistence, offline progression, cognition, actions, world systems, Android lifecycle and performance.
5. Consolidate documentation, architecture maps, test inventories and build/release instructions.
6. Produce a prioritised, dependency-aware roadmap for the next development phase.
7. Establish a new accepted project baseline only through explicit owner acceptance; do not promote it automatically.

## In scope

### A. Full evidence inventory
- Inspect the repository tree, current default/working branches, tags, active and closed PRs relevant to the project, CI workflows and release artifacts.
- Build a generation-by-generation evidence matrix: requirement, implementation location, tests, workflow evidence, APK artifact, device evidence, status and unresolved gap.
- Distinguish implemented, partially implemented, tested, built, device-verified, deferred, superseded and not implemented.
- Verify that documentation reflects actual code rather than treating old sprint reports as current truth.
- Check that every generation's APK is built from its exact accepted generation head and that artifact links/checksums remain traceable.

### B. End-to-end architecture and correctness audit
- Trace authoritative state from world generation through simulation ticks, agent perception/cognition, action validation/execution, persistence, offline catch-up and presentation.
- Review stable identity, event idempotency, deterministic boundaries, tick ordering, save schema/versioning, migration, backup/recovery and process-death behaviour.
- Review navigation/action lifecycle, truthful task status, target validation, bounded recovery and world-effect verification.
- Review cognition, memory provenance, uncertainty, goal persistence, learning feedback and optional inference failure modes.
- Review modular environmental subsystem contracts, units, update cadence, dependencies, reproducibility and persistence.
- Verify separation of authoritative simulation, derived scientific fields, presentation and agent knowledge.
- Identify where abstractions are premature, duplicated or insufficiently enforced.

### C. Android and operational assurance
- Reconcile Android minimum/target SDK, package identity, versioning, ARM64/ARMv7 export, model/plugin packaging, permissions, debug/production signing boundaries and build reproducibility.
- Audit startup, pause/resume, backgrounding, process death, storage failure, save I/O, catch-up budget, memory growth, frame pacing and thermal evidence.
- Separate CI/emulator claims from actual Xperia L3 physical-device results.
- Identify unsupported device claims, unmeasured budgets and any performance regressions.
- Confirm that each generation's fresh APK and its source commit are traceable.

### D. Consolidation and safe fixes
- Remove obsolete or contradictory documentation only where history and current requirements are preserved.
- Consolidate duplicate contracts and update architecture diagrams/indexes where useful.
- Fix low-risk, clearly evidenced documentation/test/diagnostic inconsistencies.
- Implement only small, safe corrections that fit the sprint and do not alter accepted behaviour or save compatibility without migration.
- Create explicit follow-up items for substantial code changes rather than squeezing risky rewrites into this audit.
- Preserve the resource-only new-world invariant: no starter shelter, house, camp, settlement, tools or supplies.
- Preserve simulation authority: AI proposes/selects; validated simulation systems execute.
- Preserve user-visible truthfulness: no feature or performance claim without evidence.

### E. Next-phase roadmap
- Produce a prioritised roadmap based on actual gaps and dependencies, not assumed historical plans.
- For each proposed generation define purpose, objectives, in-scope work, exclusions, prerequisites, acceptance criteria, test strategy, APK/device evidence, risks and 70-minute sprint allocation.
- Identify critical-path work, parallelisable work, optional work and work that should be retired.
- Include migration/compatibility and regression strategy for every proposed architectural change.
- Record explicit owner decisions and unresolved questions without inventing answers.
- Keep roadmap entries descriptive and outcome-based; avoid arbitrary feature inflation.

## Explicit exclusions

- No automatic promotion of a new baseline.
- No merge of protected or draft PRs without explicit owner approval.
- No production signing, release, publication, deployment or owner-device installation without explicit owner approval.
- No destructive cleanup, history rewriting, mass refactor or broad architecture replacement.
- No unverified claim that every past generation succeeded.
- No new gameplay/scientific feature expansion merely to make the project appear more advanced.
- No changes to the product's established direction without owner approval.
- No treating a debug APK or emulator run as a production release or physical-device acceptance.

## Dependencies

- Gen26–Gen31 engineering acceptance gates completed, including exact-head APK artifacts.
- Latest accepted predecessor commit and traceable CI evidence.
- Access to relevant owner decisions and prior generation specifications.
- Physical-device evidence where available; missing evidence must be explicitly labelled.

## 70-minute execution cadence

| Window | Activity | Evidence/output |
|---|---|---|
| 00–08 | Establish audit baseline | exact commit, branches, tags, PRs, workflows and artifacts |
| 08–20 | Reconcile generation history | requirement-to-code/test/artifact matrix |
| 20–35 | Trace cross-system architecture | state/action/cognition/persistence/world/Android maps |
| 35–47 | Risk and gap analysis | prioritised defects, omissions, debt and unsupported claims |
| 47–58 | Safe consolidation | corrected docs/indexes and only low-risk verified fixes |
| 58–70 | Forward plan and closeout | next-phase roadmap, evidence ledger and unresolved owner decisions |

If the full repository audit or validation cannot be completed within 70 minutes, keep the sprint open and continue in a follow-on session. Do not compress the evidence checks or declare a partial inventory comprehensive.

## Acceptance criteria

- [ ] Exact Gen31 accepted source commit and corresponding APK/CI evidence are recorded.
- [ ] Every generation from the project's documented start through Gen31 has a status backed by implementation, test, workflow, artifact and device evidence where applicable.
- [ ] A requirements-to-code/test/artifact traceability matrix exists.
- [ ] All active PRs, branches and release artifacts relevant to the accepted project are inventoried.
- [ ] Core architecture maps cover authoritative state, time/tick order, action lifecycle, cognition, persistence, offline catch-up, world subsystems and presentation.
- [ ] Save compatibility, schema migration, recovery and process-death risks are assessed against tests.
- [ ] Android packaging, ABI, SDK, model/plugin, signing and exact-head artifact traceability are verified.
- [ ] Physical-device evidence is clearly separated from CI/emulator evidence, with missing measurements listed.
- [ ] Duplicated, obsolete, contradictory and missing documentation is reconciled without losing historical decisions.
- [ ] High-risk technical debt and omissions are prioritised with impact, likelihood, dependency and recommended treatment.
- [ ] Only safe, evidence-backed corrections are made; larger work is assigned to follow-up scope.
- [ ] A next-phase roadmap is delivered with detailed, testable 70-minute generation plans and dependency ordering.
- [ ] No unsupported feature, reliability, performance or scientific-validity claim remains in the accepted project documentation.
- [ ] Full inherited regression passes for any code changed; fresh APK is built if runtime code changes.
- [ ] Owner acceptance is requested before any new baseline is promoted.

## Deliverables

1. `docs/PROJECT/GEN32_FINAL_PROJECT_AUDIT.md` — evidence-backed project-wide status and gap report.
2. `docs/PROJECT/GEN32_REQUIREMENT_TRACEABILITY.md` — generation/requirement/code/test/CI/APK/device evidence matrix.
3. `docs/ARCHITECTURE/GEN32_CONSOLIDATED_ARCHITECTURE.md` — authoritative system boundaries and end-to-end data/action flows.
4. `docs/ROADMAP/POST_GEN32_FORWARD_ROADMAP.md` — prioritised next-phase roadmap and implementation-ready generation plans.
5. Updated documentation index and baseline recommendation, clearly marked pending owner acceptance.
6. Regression/CI evidence and a fresh APK only if runtime code changes are made.

## Completion gate

Gen32 is complete only when the evidence inventory, traceability matrix, consolidated architecture, risk register and next-phase roadmap are internally consistent and independently reviewable. A document-only claim is insufficient if it is not linked to source/test/build evidence. If any critical evidence is unavailable, mark the item unverified and keep the relevant acceptance criterion open.

Gen32 closes with a recommendation for owner review. It does not itself authorise merge, release, deployment, installation or baseline promotion.
