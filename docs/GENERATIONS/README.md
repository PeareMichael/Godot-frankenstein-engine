# Generation Plan — Gen 27–32

This directory contains the restructured generation specifications. The governing policy is [Generation Delivery and Consolidation Plan](../GENERATION_DELIVERY_AND_CONSOLIDATION_PLAN.md).

## Mandatory rule

Every generation delivers working, integrated features and an Android validation APK built from the exact final verified commit. Code completion alone is not acceptance. Functional/regression tests, simulation-correctness checks where applicable, APK integrity/readiness verification, evidence, known limitations, and closeout are mandatory.

## Current evidence limitation

At the time this plan was restructured, the repository's tracked tree contains only the project README and the delivery/consolidation policy. The README describes the repository as being bootstrapped from an empty repository, and no existing Gen 27–31 feature specifications or implementation evidence were present. Therefore this plan preserves the known Gen 27 scope and establishes evidence gates for Gen 28–31 rather than inventing feature commitments. Each later generation's concrete feature scope must be filled from repository audits and the preceding generation's verified outputs before that generation starts.

## Sequence

- [Gen 27 — Simulation Correctness](GEN27_SIMULATION_CORRECTNESS.md)
- [Gen 28 — Evidence-led feature generation](GEN28_EVIDENCE_LED_FEATURES.md)
- [Gen 29 — Evidence-led feature generation](GEN29_EVIDENCE_LED_FEATURES.md)
- [Gen 30 — Evidence-led feature generation](GEN30_EVIDENCE_LED_FEATURES.md)
- [Gen 31 — Evidence-led feature generation](GEN31_EVIDENCE_LED_FEATURES.md)
- [Gen 32 — Consolidation](GEN32_CONSOLIDATION.md)

Gen 28–31 are not permission to ship empty generations: each must have a concrete, useful feature set, acceptance criteria, and APK before its sprint begins. Their scope is assigned by the evidence-based planning gate described in each specification.

## Shared sprint closeout checklist

- [ ] Feature behaviour implemented and demonstrably working.
- [ ] Integration with previous accepted generation verified.
- [ ] Relevant functional tests pass.
- [ ] Relevant regression tests pass.
- [ ] Simulation correctness verified where applicable.
- [ ] Android APK built from exact final verified commit.
- [ ] APK integrity and installation readiness checked.
- [ ] Launch/install test performed in an authorised environment when available; limitations stated.
- [ ] Evidence, test results, exact commit, APK identity, known limitations recorded.
- [ ] Deferred work logged with rationale, impact, dependencies, priority, and proposed Gen 32 disposition.
- [ ] Acceptance criteria reviewed and generation closeout completed.

Production signing, release, publication, deployment, merge, and owner-device installation remain protected by the existing approval rules. Validation APK creation does not grant those permissions.
