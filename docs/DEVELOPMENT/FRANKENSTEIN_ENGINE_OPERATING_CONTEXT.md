# Frankenstein Engine — Canonical Operating Context

**Last consolidated:** 2027-01-02  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Current development line:** Gen27, `feature/gen27-simulation-correctness`, draft PR #34.

This file is the durable project handover. Read it at the start of every new work session, then follow the linked source documents. Chat history and model memory are convenience aids, never the sole source of truth.

## 1. Source-of-truth order

When information conflicts, apply this order:
1. The owner's latest explicit decision (current conversation or a decision recorded in GitHub).
2. The active generation's approved plan and acceptance criteria.
3. The latest continuation checkpoint / handover.
4. This canonical operating context.
5. `docs/DEVELOPMENT_STANDARD.md` for the full engineering procedure.
6. `README.md` and older historical notes.

Do not silently resolve a material conflict by guessing. Preserve old decisions as history and record superseding decisions with dates.

## 2. Product and end-state

Build a mobile-first, persistent 3D scientific world simulation in Godot 4.8. Frank is an autonomous inhabitant who discovers, learns about and interacts with a natural world. Treat this as an evolving simulation foundation, not a disposable game prototype.

Work end-state-first: design for the intended long-term capability, then implement the smallest compatible, verifiable vertical slice. Keep systems modular and replaceable behind clear interfaces. Avoid speculative frameworks and unrelated redesigns.

## 3. Non-negotiable simulation invariants

- **Authority:** AI perceives, reasons and proposes. Authoritative simulation systems validate and execute actions. A proposal or intention is never proof of a completed action.
- **Persistence:** Preserve world changes, Frank's identity/personality, memories, experiences, learned knowledge and relevant cognitive state across save/reload. Avoid destructive migrations.
- **Offline core:** Core behaviour must not depend on a hosted process or mandatory cloud model.
- **Offline progression:** Persist world state and a timestamp on close. On reopen, reconcile elapsed time and advance the world (or use a bounded, documented summary) locally. Do not require a continuously hosted simulation.
- **Natural start:** Fresh worlds contain natural/environmental resources only. No starter house, shelter, camp, settlement, campfire, bedroll, storage, starter tools or supplies.
- **Cognition honesty:** Optional local inference remains optional and bounded. Do not claim human-level intelligence, semantic truth or end-to-end model capability without direct evidence.
- **Presentation separation:** Decorative terrain/foliage/scenery must not silently become gameplay, collision, inventory or authoritative saved state.
- **Continuity:** Preserve earlier working systems and accepted behaviour while extending them. Do not replace the engine with disconnected prototypes.

## 4. Platform and technical rules

- Godot 4.8; retain GL Compatibility renderer unless measured evidence supports an approved change.
- Android is the product and acceptance platform. Desktop is a development convenience only.
- Development standard's minimum physical-device target: Sony Xperia L3, Android 8.1 / API 27.
- Keep both `armeabi-v7a` and `arm64-v8a` in debug builds until target ABI is confirmed.
- Package ID: `com.pearemichael.godotfrankensteinengine`.
- Gen25 baseline records min SDK 24 and target SDK 35; verify current export metadata rather than assuming it has not changed.
- Bound rendering, geometry, materials, instances, physics, textures, memory and thermal cost. Estimates are budgets, not measured results.
- CI success is not proof of device performance, installation, visual quality, FPS, memory or thermals.

## 5. Baseline governance

The Gen25 consolidated baseline document explicitly says **Gen16 remains the last owner-accepted baseline**. Gen25 is a working integration candidate, not an accepted production baseline. Later generations do not automatically promote themselves.

Promote a baseline only after the owner tests/reviews the relevant build and explicitly accepts it. Preserve repository history and the existing production signing identity. Never substitute a debug key for a production identity.

## 6. Owner-defined generation sequence

Keep this order unless the owner explicitly changes it:

1. **Gen26 — Authoritative Simulation Persistence:** robust world/save state and offline progression/catch-up.
2. **Gen27 — Simulation Correctness:** authoritative rules, deterministic state transitions, survival integrity, action outcomes and resource conservation.
3. **Gen28 — Autonomous Navigation and Action Reliability:** dependable navigation, action execution and recovery.
4. **Gen29 — Unified Cognition and Learning:** coherent perception, reasoning, memory, learning and decision-making.
5. **Gen30 — Android Runtime and Performance Assurance:** mobile runtime, compatibility, resource and performance hardening.
6. **Gen31 — Expandable Scientific World Foundation:** extensible scientific/world simulation foundations.

Each generation requires its own implementation-ready plan: mission, scope, exclusions, dependencies, acceptance criteria, test plan, evidence and handover. Do not reorder or skip generations without owner direction.

## 7. Sprint contract

The owner's current default is **70 minutes per generation**. This is an engineering timebox, not permission to waive scope, acceptance, regression, deep review or evidence. It supersedes the generic 30-minute default in the development standard while it remains the owner's instruction.

### Preparation — before the clock

Complete the full pre-sprint gate in `docs/DEVELOPMENT_STANDARD.md`: inspect accepted baseline/branch/head/open changes/workflows/regressions; resolve material decisions and blockers; research reuse-first candidates and verify exact code and asset licences, provenance, compatibility and cost; pin revisions; pre-stage only verified dependencies; define interfaces and integration order; plan collision/gameplay consistency; set device budgets; prepare acceptance and regression tests; verify Android build infrastructure; create a dependency-ordered workload with fallback tasks; save a preparation checkpoint in GitHub.

A request to prepare is not a request to start implementation. Wait for the owner's separate Start/Go instruction. The **Smart Development** control is the guided preparation/planning path; it inspects the repository, prepares the next safe work and presents the proposed goal, scope and gates. It must not silently start implementation or imply approval for protected actions.

### Execution

- Work in dependency order within the approved scope; use prepared fallback work rather than wasting the timebox on one blocker.
- Validate continuously and fix root causes, not symptoms.
- Add focused tests for new behaviour and defects.
- Preserve accepted behaviour and save compatibility.
- **No unsolicited progress reports during a sprint.** Report when the owner asks or when the sprint finishes.
- If owner input is essential, identify the exact blocker and provide a clear **Continue Sprint** action.
- Do not claim completion based on elapsed time, commits, or a workflow merely being started.

### Final deep-review and APK gate

For a 70-minute sprint, protect the final 10 minutes for deep review. Inspect the complete diff and runtime behaviour for defects, regressions, incomplete requirements, performance/resource risks, platform compatibility, save hazards and unsafe assumptions. Create a problem/fix checklist; resolve required items and rerun affected tests plus the relevant regression suite.

**Do not start the Android APK workflow until deep review is complete, the checklist is resolved and required validation passes.** If a critical issue remains, block the build and report it. If fixes land after the timebox, rerun required validation before triggering APK packaging. CI may finish after the sprint; wait for evidence.

## 8. Project-wide continuation controls

These controls are **project-level controls, not sprint-only controls**. They apply throughout the life of the project: while a sprint is active, between sprints, after a sprint ends, and whenever work has paused or stopped. The owner must be able to ask to continue at any point and receive the standard actionable controls without having to restart the project or reconstruct its history.

### Canonical controls

- **Smart Continue:** Resume the project from its latest authoritative handover and actual repository state. Continue all already-authorised safe, in-scope work; if a sprint is active, continue that sprint; if between sprints, resume the approved project plan and prepare/continue the next safe work as appropriate. Do not silently expand scope or assume approval for a new protected action.
- **Approve All Remaining Work:** Explicitly authorises all remaining safe, in-scope work in the currently presented project plan/work package, including routine implementation decisions, fixes, tests and verification without repeatedly asking for approval. It is an approval control, not a continue command. It does not authorise work outside the presented scope or any protected action.
- Always present **Smart Continue** and **Approve All Remaining Work** together when offering the owner a way to resume or authorise remaining work. Keep their meanings separate. Never infer that one was selected because the other was selected.
- When work is paused, stopped, between sprints or awaiting the owner's decision, the owner may simply say **"Continue"** or **"Show me the Continue button"**. Respond by presenting the standard controls and use the current project handover to resume accurately.
- Do not require an active sprint for Smart Continue to be useful. Do not make the controls disappear merely because a sprint is inactive or complete.
- These controls are presented as actionable controls in the conversation when needed; do not claim they are permanently pinned in the ChatGPT application or built into GitHub unless such a feature has actually been implemented and verified.
- **Continue Sprint:** Use only when a genuine owner decision/input is blocking an active sprint. State exactly what decision is needed. This is not a replacement for the project-wide Smart Continue control.
- Every displayed control must perform its stated action. Never show decorative, disabled or inert controls, and never claim success before the action is actually initiated/confirmed.
- Keep progress evidence-based: report the weighted acceptance score, percentage and progress bar when progress is requested or the sprint finishes; explain newly discovered blockers briefly. Do not send unsolicited progress reports during an active sprint.

### Protected approval boundaries

Neither Smart Continue nor Approve All Remaining Work authorises **merge, production signing, release, publication, deployment or owner-device installation**. Each of those requires separate explicit owner approval. Preserve all other existing project exclusions and baseline protections.

### Consistent presentation

Use the exact labels **Smart Continue** and **Approve All Remaining Work** across every generation and every development project. The controls must have the same meanings and behaviour regardless of whether a sprint is active. Any proposed change to this contract requires an explicit owner decision and a corresponding repository update.

## 9. Verification and delivery

- Run Godot 4.8 headless import, scene/smoke tests, focused behaviour tests and Android export-preset checks in GitHub Actions.
- Run the complete relevant inherited regression suite before accepting a generation.
- Separate CI verification from owner-device acceptance.
- Build a fresh Android debug APK for each generation; an older artifact never substitutes.
- Start every generation-related downloadable filename with its generation identifier (APK, ZIP, source package and debug/export build).
- Verify artifact belongs to the exact final application-code commit. Independently inspect package/version metadata, signature type, both ABI libraries, required embedded assets/models and artifact upload.
- Physical install, visual review, FPS, memory, thermals and startup acceptance are separate owner-device gates. Never claim them without evidence.

## 10. Approval and safety boundaries

Within approved development scope: inspect/research, create feature branches, edit code/tests/docs, commit, create issues, draft PRs and run CI.

**Explicit owner approval is required before:** merging, production signing, release, publication, deployment or installation on an owner device. Do not perform these actions by implication. Preserve history; avoid destructive operations.

## 11. Reporting and controls

- During active sprint: stay quiet unless owner input is required.
- On request or sprint completion: report actual branch/head, delivered work, weighted evidence score, tests/workflow IDs, artifact exact-head verification, limitations and owner actions.
- Use a weighted acceptance-point score, percentage and progress bar only when reporting progress; points require evidence. Critical acceptance failures block completion regardless of percentage.
- Keep **Smart Continue** and **Approve All Remaining Work** as distinct decisions when those controls are offered. Approval to continue safe in-scope work does not authorise merge/release/sign/install/deploy.
- Never invent progress, test results, artifact links or device acceptance.

## 12. Required session-start checklist

At the beginning of every new session:
1. Read this file and `docs/DEVELOPMENT/README.md`.
2. Read `docs/DEVELOPMENT_STANDARD.md`.
3. Read the active generation plan and latest continuation checkpoint.
4. Inspect the actual GitHub PR head, branch and base; do not trust a stale chat SHA.
5. Inspect current workflow runs for that exact head and determine what passed, failed, is pending or was skipped.
6. Inspect the working diff and temporary diagnostics; do not leave debug-only instrumentation in final delivery.
7. Confirm owner approvals and prohibited actions.
8. Resume from the highest-priority unresolved acceptance item. Do not restart completed work or assume a previous status is still current.

## 13. Key source documents

- [Development documentation index](README.md)
- [Full development standard](../DEVELOPMENT_STANDARD.md)
- [Gen25 consolidated working baseline](../BASELINES/GEN25_CONSOLIDATED_WORKING_BASELINE.md)
- [Gen27 Simulation Correctness plan](../SPRINT/GEN27_SIMULATION_CORRECTNESS_PLAN.md)
- [Current generation handover](../SPRINT/CURRENT_GENERATION_HANDOVER.md)

This document consolidates operating rules; generation plans, baseline records and test evidence remain the detailed technical authorities for their respective subjects.
