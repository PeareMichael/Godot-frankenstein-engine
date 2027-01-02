[Shared rules and approvals are governed by the [Development Constitution](../DEVELOPMENT_CONSTITUTION.md). This file defines only Gen 32-specific scope and acceptance criteria.]

# Gen 32 — Consolidation, Integration & Deferred Engineering
**Status:** Dedicated planned generation; this is a full deliverable, not a placeholder. **Duration:** One 70-minute standard sprint allocation, with additional explicitly planned 70-minute blocks if the evidence-based audit/register demonstrates more work is required; never force incomplete consolidation to fit one block.

## Objective
Consolidate actual working results from Gen 27–31, resolve cross-generation integration issues and complete nonessential, disproportionately time-consuming work deliberately deferred from earlier generations.

## Dependencies / entry conditions
- Gen 27–31 final commits and closeouts are available.
- APK identities and verification evidence are collected for all five generations.
- Functional/regression results, limitations, compatibility notes and deferral records are assembled.
- Missing evidence is an audit gap, not assumed success.
- Essential defects that make features incorrect or unusable are identified; never relabel them as optional debt.

## Mandatory audits
For each of Gen 27–31:
1. Inspect exact final commit and relation to previous generation.
2. Verify claimed features exist, work and are integrated.
3. Review functional, regression and simulation-correctness evidence.
4. Verify APK matches exact final commit and inspect integrity/readiness evidence.
5. Review compatibility, Android cost, performance, known defects and limitations.
6. Rerun targeted tests where evidence is missing or unreliable.
7. Classify findings: essential defect, integration/compatibility gap, deferred technical debt, nonessential improvement or accepted limitation.

## Consolidation scope
- Cross-generation integration and consolidation.
- Remove duplicated/fragmented implementations and competing authorities.
- Complete safe nonessential persistence architecture improvements deferred from Gen 27.
- Deferred refactoring, architecture improvements and technical-debt reduction.
- Documentation consolidation and removal of stale/conflicting plans.
- Evidence-led performance, memory, startup and thermal optimisation.
- Cross-generation regression/compatibility audits.
- Resolve or explicitly disposition outstanding nonessential engineering tasks.

Do not undertake speculative rewrites or optimisation without evidence and acceptance criteria. Gen 32 is not a dumping ground for broken features. Essential correctness, security, data integrity, compatibility and build-integrity defects must be resolved before the affected feature can be called delivered.

## Deferred-work register
The live register is maintained in [GEN32_DEFERRED_WORK_REGISTER.md](GEN32_DEFERRED_WORK_REGISTER.md). Every deferral must have: unique ID; originating generation; description/reason; evidence/current impact; priority/risk; dependencies/affected systems; proposed Gen 32 action; final disposition (completed, deferred beyond Gen 32 with rationale, or rejected as unnecessary); verification evidence. No deferral may disappear. Incomplete features cannot be reclassified as harmless technical debt.

## Acceptance
- [ ] Evidence-based audits completed for Gen 27, 28, 29, 30 and 31.
- [ ] Every delivered feature verified in integrated engine.
- [ ] Integration/compatibility gaps resolved or explicitly dispositioned.
- [ ] Duplicated implementations/competing authorities consolidated where justified.
- [ ] Every deferred item has a documented disposition.
- [ ] Essential defects and blocking gaps resolved.
- [ ] Relevant full regression and simulation-correctness suites pass.
- [ ] Refactoring/docs/performance work is evidence-based and regression-tested.
- [ ] Exact-final-commit Android APK built.
- [ ] APK integrity, package/version/ABI and installation readiness verified; authorised launch/device checks honestly recorded.
- [ ] Final evidence pack, commit/APK identity and remaining limitations documented.
- [ ] Gen 32 closeout completed.

**Protected boundaries:** APK is a validation deliverable. No production signing, release, publication, deployment, repository merge or owner-device installation without explicit approval.
