# Godot Frankenstein Engine — Development Constitution

**Status:** Proposed authoritative project standard, pending review through this pull request  
**Authority:** This is the single source of truth for shared development, planning, execution, verification and approval rules in this repository.  
**Applies to:** All contributors, assistants, tools, branches, features, generations and future development unless the owner explicitly changes it.

> If another repository document, conversation summary, sprint note or handover conflicts with this Constitution, this Constitution governs shared process and approval rules. Generation-specific plans govern only their own feature scope and acceptance criteria. Historical documents are evidence/history, not active competing policy.

## 1. Purpose and governing principles

1. Build toward the approved long-term engine/world capability while implementing the smallest useful, compatible, verifiable increment.
2. Deliver working integrated functionality, not placeholders, plans presented as implementation, or scaffolding presented as a feature.
3. Preserve approved scope and acceptance criteria. Do not silently narrow, replace, reinterpret or expand them.
4. Prefer evidence, reproducibility, clear ownership and reversible decisions over assumptions.
5. Keep the simulation deterministic and authoritative. Systems that own world state validate and execute changes; cognition proposes/selects actions but is never the source of world truth.
6. Protect existing working functionality, project identity, user decisions and approval boundaries.
7. Minimise unnecessary engineering overhead in delivery generations; defer only demonstrably nonessential work under the Gen 32 rules below.

## 2. Authority and document hierarchy

The active hierarchy is:

1. **This Development Constitution** — sole authority for shared engineering rules, research gates, controls, sprint workflow, evidence, delivery, deferrals and approvals.
2. **Current generation specifications** in `docs/GENERATIONS/` — authoritative only for that generation's purpose, feature scope, dependencies, technical constraints and acceptance criteria. They must follow this Constitution.
3. **Current execution record / handover** — records actual branch, commit, work state, evidence, blockers and next actions; it cannot change policy or acceptance criteria.
4. **Historical and superseded documents** — retain traceability only; they must link here and must not be used as active policy.

No second active general development standard is permitted. If a new shared rule is needed, update this Constitution and its change history rather than creating another competing standard. Generation-specific detail belongs in that generation's plan.

## 3. Persistent project controls

Two project-level controls must remain available whenever development is paused, between sprints, awaiting a decision, or ready to resume. They are not limited to an active sprint.

### 3.1 Smart Continue

**Purpose:** Resume and continue work that the owner has already authorised.

Behaviour:
- Resume the current authorised project/generation/sprint from its recorded checkpoint.
- Continue safe, in-scope work autonomously, including implementation, research already required by the plan, tests, review, documentation and validation.
- Apply the approved scope, acceptance criteria, evidence rules, time allocation and protected boundaries.
- Do not ask again for decisions or approvals already granted and still valid.
- If blocked by missing owner input or a protected action, pause only that action, explain the precise blocker and continue other safe independent work where possible.
- Never interpret Smart Continue as approval to expand scope, change a protected decision, merge, production-sign, release, publish, deploy or install on the owner's device.

### 3.2 Approve All Remaining Work

**Purpose:** Give standing approval for all remaining safe, in-scope work within the clearly identified project/generation/sprint.

Behaviour:
- Authorise all remaining tasks that are within the approved scope and acceptance criteria, including ordinary implementation choices, required research, testing, review, documentation and non-production validation.
- Apply this approval to the current defined work package; it does not silently approve future generations or an undefined project-wide expansion.
- Preserve all exclusions and protected approval boundaries.
- Do not ask for repeated approval for routine safe work already covered by this approval.
- If a task crosses a protected boundary or changes an owner-controlled decision, stop that task and request explicit approval; other authorised tasks may continue.

### 3.3 Control presentation and consistency

- Use the exact, consistent labels **Smart Continue** and **Approve All Remaining Work** wherever these project controls are presented.
- Keep both controls independently available; one must not be hidden merely because the other was used.
- Make each control's action and scope clear before activation. Never make a decorative or inert control appear actionable.
- Preserve the user's approval state and scope in the current project record so a new session can resume accurately.
- A control is a workflow instruction, not a capability to bypass repository permissions, external tool confirmation, or protected approvals.
- **Continue Sprint** may be presented separately only when the sprint is paused and explicit owner input is required to proceed. Do not use it as a substitute for either persistent project-level control.

## 4. Mandatory technology and open-source research gate

Before planning or finalising any new feature or generation, perform and record an evidence-based technology review. This is a planning gate, not permission to expand scope.

Review as relevant:
- Godot-native engine features and official documentation for the pinned project version.
- Maintained open-source projects, libraries, plugins, frameworks and proven implementation techniques.
- External developer tools, build/test tools, profiling tools and platform facilities.
- Build-versus-adopt options, including a minimal in-house implementation where that is safer or simpler.

Evaluate each material candidate for:
1. Licence and obligations, including redistribution and commercial-use compatibility.
2. Maintenance, release activity, issue health, community adoption and project longevity.
3. Exact Godot-version and language/API compatibility.
4. Android support, minimum API compatibility, target-device support and ABI implications.
5. Build, native-extension, export, CI and integration burden.
6. Runtime performance, CPU/GPU cost, memory, storage, startup and thermal impact.
7. Security, privacy, supply-chain exposure and permission requirements.
8. Dependency lock-in, upgrade/migration cost, replaceability and long-term maintenance.
9. Fit to the generation's actual acceptance criteria and measurable net benefit.

For promising candidates, run a small requirement-led prototype or compatibility check when useful. Compare it against a minimal native/in-house approach. Adopt only when evidence demonstrates a net benefit. Do not add a dependency, framework, architecture layer or tool merely because it exists.

Record source links, review date, version/commit, findings, trials, comparison, decision, rejected alternatives, residual risks and deferred opportunities in the relevant generation plan or linked engineering record. Carry valid nonessential deferred opportunities into Gen 32's register. Never let research silently expand the approved generation scope.

### 4.1 Mandatory research during every sprint preparation

The technology/open-source review above applies not only when a generation or feature is first planned, but also when **each individual sprint is prepared**. Every sprint preparation must include a fresh, scope-relevant review of Godot-native capabilities, maintained open-source projects/libraries, proven techniques and wider web resources that could materially improve that sprint's delivery.

For each sprint:
- Recheck whether the current implementation or newly discovered evidence changes the best technical approach; do not blindly reuse an earlier generation-level decision.
- Search beyond the repository where external knowledge, tools, libraries, platform documentation or proven techniques could materially affect the outcome.
- Evaluate candidates against the sprint's actual requirements, pinned Godot version, Android minimum/target APIs and target device, licence, maintenance, integration/build burden, runtime and memory cost, security/supply-chain risk and long-term dependency cost.
- Compare adopt-versus-build and native-versus-third-party options. Prototype or run a compatibility check for promising candidates when it can materially reduce uncertainty.
- Record the review date, search/source links, versions, findings, candidate comparison, decision, rejected alternatives, unresolved questions and risks in the sprint plan or linked engineering record.
- State explicitly when no external candidate is justified and explain why. Research is not a reason to expand scope or add dependencies.
- Carry forward relevant deferred opportunities to Gen 32's register where appropriate.

A sprint is not considered fully prepared until this research step, the repository/code/test audit, weighted acceptance breakdown, validation plan, delivery requirements, exclusions and protected boundaries are recorded. **Preparing a sprint does not start or authorise its execution.**

## 5. Feature and generation planning

Every feature/generation plan must define:
- User-visible or engine-level outcome and reason it matters.
- Included scope and explicit exclusions.
- Dependencies, interfaces, authoritative state owners and compatibility constraints.
- Technology/open-source review and build-versus-adopt decision.
- Ordered implementation approach sized around a working vertical slice.
- Observable acceptance criteria and hard correctness/safety gates.
- Focused scenarios, regression coverage and required Android validation.
- Evidence to retain, known risks and owner-only acceptance steps.
- Work that is genuinely nonessential and may be proposed for Gen 32.

Planning rules:
- Plan end-state-first, implement progressively: establish compatible seams early, then deliver the smallest functioning increment.
- Preserve the original approved scope and acceptance criteria unless the owner explicitly changes them.
- Do not invent capabilities or mark planned work complete.
- Do not defer a dependency that the generation's feature needs to work.
- Use the repository's actual code, test, CI and device evidence; do not plan from stale assumptions.
- Record owner decisions and unresolved questions. Do not silently substitute a different product direction.

## 6. Generation sequence and project invariants

The current approved Gen 27–32 sequence is:
- **Gen 27 — Simulation Correctness**
- **Gen 28 — Autonomous Navigation & Action Reliability**
- **Gen 29 — Unified Cognition & Learning**
- **Gen 30 — Android Runtime & Performance Assurance**
- **Gen 31 — Expandable Scientific World Foundation**
- **Gen 32 — Consolidation, Integration & Deferred Engineering**

The individual generation plans define the detailed feature scopes and acceptance criteria. Changes to this sequence or its approved scope require an explicit owner decision.

Project invariants to preserve unless explicitly changed by the owner:
- Godot 4.8 and Android-first delivery; GL Compatibility is the current renderer baseline.
- Sony Xperia L3 (I3312), Android 8.1, is the current low-end physical-device compatibility target for the relevant Android assurance work. Do not claim device acceptance without actual device evidence.
- The starting world contains natural/environmental resources only: no starter house, shelter, camp, settlement, tools or supplies.
- Simulation systems alone validate and execute world changes. Cognition/AI may observe, propose, rank or select actions, but cannot create world truth or bypass validation.
- Keep engine/world/save/AI boundaries replaceable where already specified; avoid unnecessary architecture replacement.
- Never silently change package identity, minimum Android API, target API, ABI, renderer, engine version, signing identity or export/build assumptions.

## 7. Sprint preparation and execution

### 7.1 Preparation

Before starting a sprint:
- Confirm the active repository, branch, base commit, generation plan and current working tree/PR state.
- Read this Constitution and the applicable generation specification.
- Inspect actual implementation and prior evidence; distinguish completed work from assumptions.
- Convert acceptance criteria into weighted, observable work points. Weights must reflect importance and effort, with critical criteria retained as hard gates.
- Identify dependencies, risks, validation environments, APK workflow and owner-only checkpoints.
- Record planned sprint duration, start condition, exclusions and approval state.
- Confirm the technology research gate has been satisfied for the planned feature/generation.

### 7.2 Standard allocation

The standard allocation for Gen 27–32 is **70 minutes per sprint block**. It is a planning timebox, not a waiver of quality or permission to declare incomplete work complete.

- Record actual start, elapsed time, remaining allocation and continuation blocks.
- Do not silently reset, extend or misreport elapsed time.
- If acceptance remains incomplete, report the evidence and remaining points; continue only under the existing authorisation or obtain the necessary approval.
- Additional blocks must be explicitly recorded. Gen 32 may require multiple blocks based on its audit and register.

### 7.3 Execution order

Prioritise:
1. Essential correctness, safety/security, data integrity and feature-critical dependencies.
2. A working integrated feature slice.
3. Focused functional and regression tests.
4. Full relevant regression and integration checks.
5. Deep review of the complete diff and critical findings.
6. Exact-final-commit Android APK build and artifact verification.
7. Documentation, evidence and handover.

Routine implementation decisions within the approved scope may be made autonomously. Do not pause for permission on every ordinary engineering choice.

## 8. Progress measurement and reporting

- Use weighted acceptance points supported by inspectable evidence.
- Calculate percentage as verified completed weight divided by the total remaining applicable weight, excluding work already completed before the current sprint from the remaining denominator. State the denominator and weighting method when reporting.
- Do not count a task as complete merely because code was written, a commit exists, a test was added or a workflow was started.
- Distinguish **passed**, **failed**, **blocked**, **not run**, **in progress** and **deferred**.
- A critical hard gate cannot be averaged away by unrelated completed points.
- Never fabricate elapsed time, remaining time, progress, test results, APK identity or device acceptance.
- Keep reporting concise. During active work, do not send unsolicited narrative reports; report when asked, at completion, or when a genuine blocker requires owner input.
- When asked for progress, show the current percentage and progress bar, completed/remaining weighted points, elapsed/remaining sprint allocation, blockers and the evidence/commit that supports the status.
- Do not repeatedly restate unchanged status or create reports that do not help the owner make a decision.

## 9. Testing, review and evidence

Required verification is determined by the generation plan and affected systems. At minimum:
- Add focused deterministic tests for new/changed behaviour, including success, failure and relevant interruption/boundary cases.
- Run affected tests and the required inherited regression suite.
- Validate simulation invariants and authoritative state transitions wherever world behaviour changes.
- Review the full diff, including generated/configuration/workflow changes; resolve critical findings and rerun affected checks.
- Record exact commands/workflows, results, environment, commit SHA and limitations.
- Treat unavailable tests as not run/unverified, not passed.
- Treat CI/headless success as evidence only for what it actually exercised; it is not proof of physical-device runtime behaviour.
- Do not conceal failures or downgrade a hard gate to make a sprint appear complete.

## 10. Android APK and generation delivery

For every generation where specified as applicable, produce a non-production Android validation APK from the **exact final verified application-code commit**.

Record and verify:
- Source commit SHA and relationship between source and packaging commit.
- Workflow/run identity and successful build evidence.
- APK artifact presence, filename, size and SHA-256 where available.
- Package/application identity, version/version code, min/target SDK, ABIs, renderer and signing certificate identity.
- APK integrity and installation readiness; perform authorised install/launch checks only in the permitted environment.
- Test/regression results, limitations and any environment not covered.

An APK built from an earlier or different source commit does not satisfy the exact-final-commit requirement. A successful build does not prove successful installation, launch, performance or owner-device acceptance.

APK production is a validation deliverable only. Use the permitted non-production validation signing process. Do not use production signing credentials or change signing identity without explicit approval.

## 11. Gen 27–31 delivery-first rule and Gen 32 deferrals

Gen 27–31 prioritise delivering their own working features and verified Android APKs. Move unnecessarily time-consuming, demonstrably nonessential engineering to Gen 32 where this does not undermine the originating generation.

Potential deferrals include broad refactoring, speculative architecture/framework adoption, premature optimisation without measurements, duplicate documentation, optional expansion and cross-generation cleanup that does not block current functionality.

Never defer:
- Essential correctness or simulation integrity.
- Safety, security, privacy or data integrity.
- Required compatibility or integration.
- Build integrity, reproducible export or required APK production.
- Regression prevention for existing working functionality.
- Dependencies or work required for the generation's feature to function.
- Any hard acceptance criterion or defect that makes a claimed feature unusable.

Every deferral must be recorded immediately in `docs/GENERATIONS/GEN32_DEFERRED_WORK_REGISTER.md`, with stable ID, origin, exact work item, reason it is nonessential to the originating generation, evidence/current impact, priority/risk, dependencies, proposed action, observable acceptance criteria and status. A deferral is not completion. Gen 32 must audit the actual Gen 27–31 diffs and closeouts to reconcile the register.

Gen 32 is a full planned generation, not a placeholder. It must conduct evidence-based audits of Gen 27–31 and maintain its own scope, dependencies, acceptance criteria, implementation/verification plan, register, Android APK and closeout. Each register item must be verified closed, explicitly carried forward with rationale, or rejected as unnecessary. Gen 32 is not a dumping ground for known broken features.

## 12. Protected approval boundaries

The following require explicit owner approval and are never authorised by Smart Continue or Approve All Remaining Work:
- Repository merge or promotion of a candidate branch/PR.
- Production signing, access to or use of production signing credentials, key replacement or signing-identity changes.
- Release, publication, distribution or deployment.
- Installation on the owner's physical device or actions that alter the owner's device.
- Changes to package identity, product direction, approved generation scope, protected platform baselines or other owner-reserved decisions.
- Any external action with material irreversible impact not already explicitly authorised.

Keep draft/unmerged states as directed. Building an APK, opening a PR, passing CI or completing engineering acceptance does not grant any of the above permissions. Where a protected action is needed, pause that action, state exactly what approval is required and continue other authorised safe work if possible.

## 13. Checkpoints, records and handovers

At each meaningful checkpoint and sprint closeout, preserve:
- Repository and branch; PR state and base/head relationship.
- Exact commit SHA(s), including application-code head and documentation-only commits where relevant.
- Current generation/sprint, weighted acceptance points and status per criterion.
- Commands, CI workflow/run IDs, test results and artifact IDs/hashes.
- Decisions, research sources, rejected options and unresolved risks.
- Deferrals and their register IDs.
- Protected actions still awaiting owner approval.
- Exact next safe action and any owner-only checkpoint.

Keep records in GitHub so continuity does not depend on chat memory. Handover documents report state; they do not create a competing ruleset. Update the applicable generation plan or execution record rather than creating parallel status documents unnecessarily.

## 14. Change control and conflict resolution

- The owner may explicitly amend this Constitution.
- Proposed amendments must be reviewed for impact on existing generation plans, acceptance criteria, active sprint commitments and protected boundaries.
- Do not silently reinterpret earlier owner decisions.
- When a conflict is found, follow this Constitution for shared process, preserve the generation-specific acceptance criteria, and document the conflict and required reconciliation.
- Mark replaced policy documents as **Superseded — see the Development Constitution** and preserve their history. Do not delete historical evidence.
- A new active shared rule must be added here; no separate shared policy may be treated as authoritative.

## 15. Change history

- 2027-01-02 — Initial consolidation of shared development rules, persistent controls, technology research gate, sprint/progress standards, Android delivery, Gen 32 deferral policy, protected boundaries and recordkeeping into one proposed source of truth.
