# Pre-Implementation Overhaul — Gen26–Gen31 Readiness Audit

**Status:** Preparation checkpoint; repository evidence inspected on 2027-01-01.  
**Accepted forward baseline:** Gen25 consolidated working baseline.  
**Active generation:** Gen26 — Authoritative Simulation Persistence.  
**Planning branch:** `docs/gen25-accepted-baseline-and-generation-plans`  
**Related PRs:** [Gen26 PR #32](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/32) · [Forward-plan PR #33](https://github.com/PeareMichael/Godot-frankenstein-engine/pull/33)

## 1. Purpose and boundary

This checkpoint is the pre-implementation overhaul agreed before continuing the remaining Gen26–Gen31 sequence. It reconciles the accepted baseline, the active Gen26 implementation, the existing forward-generation contracts, known gaps, dependencies and delivery rules.

It does **not** renumber, replace, recreate or restart Gen26. Its active branch and PR remain authoritative. It does not merge either PR or authorise production signing, release, publication, deployment or owner-device installation.

This is an evidence-led planning audit, not a claim that every historical commit or every source file in the repository has been exhaustively re-reviewed. Findings below are limited to the inspected PR metadata, generation plans, sprint specification, implementation files, tests and workflow evidence. Each later generation must repeat targeted code-level reconnaissance before changing its subsystem.

## 2. Repository and workflow evidence inspected

- PR #32 is open, draft and unmerged. It targets `feature/gen25-consolidated-working-baseline`, uses `feature/gen26-persistent-world`, and has 75 commits / 14 changed files at the inspected head.
- PR #33 is open, draft and unmerged. It targets the same Gen25 consolidated working candidate and contains the forward plan and Gen25 baseline/README updates.
- The planning branch head at inspection was `4171d5a32b2d5b8b5b6d63ac31f1db633e4c8f9f`.
- Gen26's own sprint plan reports 90/100 evidence points at its recorded checkpoint. It explicitly says the latest full Godot validation passed at commit `81d0d3b8d5e37337ffa79c02af22e2ec0e6646af`, while a fresh APK for that exact head was still pending at that checkpoint. Do not treat the prior APK as the final current-head deliverable.
- Gen26 persistence tests cover snapshot/schema validation, interrupted temporary writes, backup recovery, corrupt-save fail-closed behaviour, elapsed-time rollback, chunk equivalence, bounded catch-up debt, manager recreation, process restart simulation and Android pause/resume accounting.
- Gen26's implementation currently advances only the existing passive survival model during offline catch-up. It does not simulate autonomous decisions, movement, gathering, learning, memories, regrowth or arbitrary world events. This is an explicit current limitation, not a missing feature to fake.
- The Gen26 Android workflow defines a fresh APK build, model integrity checks, package/version checks, APK signature verification and artifact upload. The exact latest-head run/artifact must still be checked at completion.

## 3. Confirmed readiness findings

### Strengths to preserve

1. Gen25 has been explicitly promoted by the owner as the accepted forward baseline. Preserve the consolidated working foundation as the starting point for subsequent work.
2. Gen26 already has a substantive implementation and test suite. Continue it in place; do not duplicate persistence or create a competing branch.
3. The project has explicit authority boundaries: simulation state is authoritative; cognition proposes/selects; validated simulation systems execute world changes.
4. The resource-only fresh-world invariant is explicit: no starter shelter, house, camp, settlement, tools or supplies.
5. The generation plan already separates correctness, navigation/action reliability, cognition, Android assurance and extensible scientific-world architecture.
6. Fresh exact-head Android APK evidence is a generation deliverable, distinct from owner physical-device acceptance.

### Corrections and risks identified

1. **Baseline wording drift:** the Gen26 sprint specification still contains stale protected-boundary wording that says Gen16 is the accepted baseline. This conflicts with the owner's Gen25 promotion and the active PR's Gen25 base. Correct the wording to Gen25; do not alter the inherited Gen16–Gen25 regression requirement.
2. **Timebox heading drift:** the forward plan had 70-minute execution content but retained headings and labels referring to 60-minute plans. Standardise all labels to 70 minutes. The actual cadence totals 70 minutes; the 60-minute references are documentation errors.
3. **Gen26 completion remains conditional:** a previous-head APK is not an acceptable substitute for the fresh APK from the exact final Gen26 head. Complete the pending current-head build and independently verify metadata, model, signature type, ABIs and artifact.
4. **Physical-device evidence remains separate:** CI/emulator evidence does not establish real Xperia L3 usability, lifecycle reliability, performance, memory or thermal behaviour. Record owner-device acceptance separately when the owner performs it.
5. **Offline simulation scope is intentionally limited:** later work must not imply that Frank or the world autonomously evolved while offline beyond the passive survival model currently implemented. Gen27 must define correctness and safe policies before adding more offline subsystems.
6. **Cross-generation coupling risk:** Gen28 depends on reliable state/action contracts; Gen29 depends on both verified action outcomes and persistence; Gen30 depends on representative workloads from earlier systems; Gen31 depends on stable contracts and measured mobile budgets. Keep these gates in order.
7. **Scientific validity risk:** Gen31 should establish extensible contracts and one real subsystem, not claim a scientifically complete climate/ecology simulator.
8. **70-minute overrun risk:** build pipelines and device tests may exceed the engineering window. Timebox implementation, not evidence quality. Carry incomplete verification forward transparently.

## 4. Updated execution sequence

The agreed identities and order remain unchanged:

- Gen26 — Authoritative Simulation Persistence (already active; preserve branch and PR).
- Gen27 — Simulation Correctness.
- Gen28 — Autonomous Navigation and Action Reliability.
- Gen29 — Unified Cognition and Learning.
- Gen30 — Android Runtime and Performance Assurance.
- Gen31 — Expandable Scientific World Foundation.
- Gen32 — Final Project Consolidation and Forward-Plan Overhaul (after Gen31).

Every generation is a 70-minute sprint window. If its acceptance gates cannot be met in that window, continue in a clearly labelled follow-on session; do not mark it complete early.

## 5. Required gates before advancing

### Gen26 closeout
- Finish current-head Godot validation and the fresh exact-head Android APK.
- Independently verify package identity, version/version code, min/target SDK, ARM64 and ARMv7, temporary debug signature, embedded model hash and artifact checksum.
- Preserve all passing persistence/catch-up tests and explicitly list the offline simulation limitations.
- Keep owner-device acceptance separate.
- Do not start Gen27 until the Gen26 engineering closeout and APK gate are evidenced.

### Gen27–Gen31 shared rules
- Inspect the actual predecessor code and tests at the start of each generation.
- Add tests before or alongside changes; no acceptance by documentation or UI label alone.
- Preserve save compatibility with explicit migrations.
- Keep all world mutations behind authoritative simulation validation.
- Keep the natural-resource-only new-world invariant.
- Run focused tests, inherited regressions and exact-head Android packaging.
- Report code, tests, CI, APK and physical-device evidence as separate categories.
- No merge/release/install/deployment action without explicit owner approval.

## 6. Dependency and risk map

| Workstream | Must be established first | Main risk if skipped | Required control |
|---|---|---|---|
| Persistent state / offline progression | Gen25 baseline; Gen26 active implementation | lost, duplicated or fabricated progression | crash-safe snapshot, debt accounting, interruption tests |
| Simulation correctness | Gen26 persistence contracts | invalid state and non-repeatable updates | executable invariants, tick-order tests, deterministic fixtures |
| Navigation/action reliability | correctness + persistence | false task completion, endless retries | canonical action lifecycle, bounded recovery, world-effect verification |
| Cognition/learning | verified perception/action outcomes | unsupported claims become world facts | provenance, uncertainty, validated action interface |
| Android assurance | representative workloads from Gen27–29 | hidden memory, thermal or lifecycle failures | physical-device measurements and bounded resource use |
| Scientific world foundation | stable state/time/action contracts + mobile budgets | brittle abstractions or unscientific claims | versioned subsystem contracts, units, one end-to-end example |

## 7. Completion checklist for this checkpoint

- [x] Confirm Gen25 accepted forward baseline and current planning branch.
- [x] Inspect Gen26 PR state, base/head and changed-file scope.
- [x] Inspect Gen26 sprint specification, persistence tests and Android packaging workflow.
- [x] Confirm existing Gen27–Gen31 names, order and acceptance-gate structure.
- [x] Identify stale Gen16 baseline wording and 60-minute heading drift.
- [x] Preserve Gen26 active branch/PR; do not renumber.
- [x] Add Gen32 as a separate post-Gen31 consolidation generation.
- [x] Set the common sprint duration to 70 minutes.
- [ ] Gen26 current-head APK and final engineering closeout (active generation gate; not part of planning completion).

## 8. Outcome

The forward sequence is prepared to continue once Gen26's own closeout gate is satisfied. This audit does not certify Gen26 complete and does not replace future implementation-time code review. Gen32 remains a distinct post-Gen31 reconciliation and forward-planning generation.
