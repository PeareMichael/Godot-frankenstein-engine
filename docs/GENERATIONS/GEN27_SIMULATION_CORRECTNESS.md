[Shared rules and approvals are governed by the [Development Constitution](../DEVELOPMENT_CONSTITUTION.md). This file defines only Gen 27-specific scope and acceptance criteria.]

# Gen 27 — Simulation Correctness
**Duration:** 70-minute accelerated sprint. **Status:** Prepared; not complete until evidence and APK verification pass.

## Objective and scope
Preserve the approved Gen 27 scope: deterministic simulation/state transitions; Frank, resources and world-state consistency; needs, survival and environmental consistency; prevention of duplicate, impossible or contradictory actions; save/load determinism on the Gen 26 persistence foundation; and regression preservation of Gen 16–26 behaviour.

Inspect the active branch and implementation first. Fix underlying sources of inconsistency, not superficial symptoms or duplicate systems. Keep Gen 26 persistence architecture unless a correctness defect requires a narrow repair. Broad nonessential persistence redesign moves to Gen 32; data loss or state-integrity defects do not.

## Execution
Audit relevant simulation systems/tests/CI; define state invariants; implement dependency-ordered fixes; add focused regression tests; exercise repeated updates, interrupted transitions, invalid targets, depletion, survival boundaries, save/reload and repeated launch; deep-review full diff; run focused and inherited regressions; build APK from exact final verified commit and verify artifact.

## Acceptance
- [ ] Each affected simulation transition has one authoritative outcome.
- [ ] Frank's needs/survival cannot contradict authoritative world state.
- [ ] Resource/world mutations occur once; duplicate/impossible actions are rejected safely.
- [ ] Save/load preserves relevant state without replay or duplication.
- [ ] Equivalent deterministic scenarios produce equivalent expected state.
- [ ] Gen 16–26 inherited behaviour remains intact.
- [ ] Focused and inherited regression tests pass.
- [ ] Android APK built from exact final verified commit.
- [ ] APK integrity, package/version/ABI and installation readiness checked; available launch checks recorded.
- [ ] Evidence, commit SHA, APK identity, limitations and Gen 28 handoff recorded.

**Hard gates:** no known data loss, duplicate world mutation, false action success, impossible survival transition or critical regression. Elapsed sprint time never overrides these gates.

**Defer to Gen 32:** broad save-system replacement, nonessential refactoring, speculative frameworks, unrelated AI/navigation, duplicate documentation and premature optimisation. Essential correctness defects remain in Gen 27.
