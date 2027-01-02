# Godot Frankenstein Engine — Restructured Gen 27–32 Plan

**Status:** Restructured specifications; planned work is not evidence of completion. **Engine:** Godot 4.8, GL Compatibility, Android-first.

| Generation | Focus | Required outcome |
|---|---|---|
| Gen 27 | Simulation Correctness | Correct deterministic simulation/state transitions, Frank/resources/world consistency, needs/survival/environment consistency, duplicate/impossible-action prevention and save/load determinism. |
| Gen 28 | Autonomous Navigation & Action Reliability | Reliable path following and verified interaction outcomes, or bounded honest failure. |
| Gen 29 | Unified Cognition & Learning | Traceable observe–retrieve–decide–act–verify–learn cycle; learn only from confirmed outcomes. |
| Gen 30 | Android Runtime & Performance Assurance | Repeatable Android-focused diagnostics, realistic budgets and evidence-led optimisation. |
| Gen 31 | Expandable Scientific World Foundation | Deterministic data-driven environment/resource lifecycle foundation. |
| Gen 32 | Consolidation, Integration & Deferred Engineering | Evidence-based audits of Gen 27–31, integration fixes and nonessential time-consuming work deferred from earlier generations. |

## Sequence adjustment
The earlier planning branch placed authoritative persistence in Gen 27, simulation correctness in Gen 28 and the expandable world foundation in Gen 32. The active Gen 27 sprint was subsequently defined as **Simulation Correctness**. This plan preserves that current commitment and moves the remaining feature generations forward: navigation becomes Gen 28, cognition Gen 29, Android assurance Gen 30, and the expandable world foundation Gen 31. Gen 32 is reserved for the dedicated consolidation generation requested by the owner.

Gen 26 persistence is the starting foundation. Gen 27 validates and corrects persistence interactions where essential to simulation correctness; broad nonessential persistence redesign is tracked for Gen 32. Data-loss or state-integrity defects that make Gen 27 incorrect are not deferrable.

## Mandatory delivery for every generation
Every generation from Gen 27 onward must deliver:
1. Working, integrated features—not placeholders or code-only scaffolding.
2. Focused functional tests and relevant regression tests.
3. Simulation-correctness checks wherever simulation behaviour changes.
4. An Android APK built from the exact final verified commit.
5. APK integrity, package/version/ABI and installation-readiness verification.
6. Launch/install checks in an authorised environment when available; owner-device acceptance remains separately labelled until actually performed.
7. Evidence, exact commit, APK identity, known limitations and deferred-work record.
8. Acceptance-criteria closeout.

A successful compile alone is not completion. Unavailable runtime/device checks are marked unverified, never passed. APK production does not authorise production signing, release, publication, deployment, merge or owner-device installation.

## Delivery-first scope control
Gen 27–31 prioritise a useful working vertical slice and its APK. Move unnecessarily time-consuming, nonessential work to Gen 32: broad refactoring not needed for functionality, speculative architecture/frameworks, duplicate documentation, premature optimisation, cross-generation cleanup that does not block current work, and optional expansion beyond acceptance criteria.

Never defer correctness, security, data integrity, essential compatibility/integration, build integrity, regression prevention, or a defect that makes a claimed feature unusable. Track every deferral with origin, rationale, impact, priority, dependencies, evidence and proposed disposition.

## Dependencies
Gen 27 establishes trustworthy state transitions on Gen 26 persistence. Gen 28 relies on correct actor/world state. Gen 29 consumes verified Gen 28 action outcomes. Gen 30 measures the integrated systems; performance checks still apply progressively in every generation. Gen 31 consumes the shared clock/state contracts and performance budgets. Gen 32 independently audits the actual results of Gen 27–31.

## Sprint rules
- Gen 27 uses a 70-minute accelerated sprint and retains its original scope/acceptance criteria.
- Gen 28–31 each use a 70-minute focused sprint, preserving their original scope and acceptance criteria.
- Gen 32 is prepared as a real 70-minute generation sprint, with additional 70-minute blocks scheduled if its evidence-based audits/register require them; do not force consolidation into an arbitrary short timebox.
- Use evidence-weighted acceptance points; critical criteria remain hard gates.
- Follow the deep-review rule: inspect the full diff, fix critical findings, rerun affected and inherited tests, then build from the exact final verified commit.
- No unsolicited in-sprint reports; report when asked, at completion, or when input is genuinely required.
- Keep project-level Smart Continue and Approve All Remaining Work controls available. Show Continue Sprint only when user input is needed.

## Protected boundaries
Preserve the accepted baseline and project invariants. No production signing, release, publication, deployment, repository merge or owner-device installation without explicit approval. Do not expose/substitute production signing credentials or silently change Godot, renderer, package identity, Android minimum, ABI or signing identity.

## Specifications
- [Gen 27 — Simulation Correctness](GEN27_SIMULATION_CORRECTNESS.md)
- [Gen 28 — Autonomous Navigation & Action Reliability](GEN28_AUTONOMOUS_NAVIGATION_ACTION_RELIABILITY.md)
- [Gen 29 — Unified Cognition & Learning](GEN29_UNIFIED_COGNITION_LEARNING.md)
- [Gen 30 — Android Runtime & Performance Assurance](GEN30_ANDROID_RUNTIME_PERFORMANCE_ASSURANCE.md)
- [Gen 31 — Expandable Scientific World Foundation](GEN31_EXPANDABLE_SCIENTIFIC_WORLD_FOUNDATION.md)
- [Gen 32 — Consolidation & Deferred Engineering](GEN32_CONSOLIDATION.md)
- [Gen 32 — Deferred-Work Register](GEN32_DEFERRED_WORK_REGISTER.md)
