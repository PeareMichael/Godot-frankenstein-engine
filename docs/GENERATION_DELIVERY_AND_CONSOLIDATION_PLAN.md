# Godot Frankenstein Engine — Generation Delivery and Consolidation Plan

**Status:** Authoritative planning rule set for Gen 27–32 restructuring  
**Applies to:** Gen 27, Gen 28, Gen 29, Gen 30, Gen 31, and Gen 32

## 1. Core delivery principle

Every generation from Gen 27 onward must deliver working, integrated features and an Android APK. A generation is not complete merely because code has been written, tests have been added, or changes have been merged.

Each generation must leave the project in a demonstrably usable state and provide a verified APK representing that generation's completed work.

## 2. Standard sprint allocation

Each generation from Gen 27 through Gen 32 receives a **70-minute standard sprint allocation**, governed by `docs/development/GENERATION_SPRINT_STANDARD.md`. The allocation is a planning and execution timebox, not a quality waiver. If essential acceptance criteria remain incomplete at 70 minutes, record the evidence and continue through an explicitly authorised follow-on block; never mark incomplete work complete or defer essential correctness, safety/security, compatibility, build integrity, or feature-critical work. Gen 32 may require multiple 70-minute blocks based on its evidence-based audit and deferred-work register.

## 3. Mandatory generation closeout

Every generation must:

1. Implement the generation's approved features as working functionality, not placeholders or unfinished scaffolding.
2. Integrate those features with the existing engine and previously completed generations.
3. Run relevant functional tests and regression tests.
4. Validate simulation correctness wherever the generation changes simulation behaviour.
5. Build an Android APK from the exact final verified commit.
6. Verify build integrity and installation readiness; perform launch/install checks in the authorised environment when available.
7. Record test results, build identity, evidence, known limitations, and any explicitly deferred work.
8. Check every acceptance criterion and provide a generation closeout before declaring completion.

An APK built from an earlier or different commit does not satisfy the exact-final-commit requirement. If a required verification cannot be performed, report it honestly as unverified; do not claim a pass.

## 4. Delivery-first scope control for Gen 27–31

Gen 27–31 must prioritise delivering their own working features and verified Android APKs. Avoid allowing nonessential engineering overhead to delay those deliverables.

Move unnecessarily time-consuming and nonessential work into Gen 32 where it can be handled coherently. Examples include:
- broad refactoring that is not required for the current feature to work;
- architectural polishing beyond the minimum compatible foundation;
- duplicate or excessive documentation work;
- premature optimisation without evidence of a current need;
- cross-generation cleanup that does not block a current generation's functionality or verification.

Do not defer work that is essential to:
- correctness of the generation's features or simulation behaviour;
- safety, security, or data integrity;
- build integrity or APK production;
- required compatibility and integration;
- regression prevention for existing working functionality;
- meeting the generation's acceptance criteria.

Deferrals must be deliberate, justified, and recorded with their rationale, impact, dependencies, and intended resolution in Gen 32's deferred-work register. A deferred item must not be represented as a completed feature.

## 5. Gen 32 — dedicated consolidation generation

Gen 32 must be actively created and prepared as a full generation deliverable. It is not merely a placeholder or an informal reserve for later work.

Gen 32 begins with evidence-based audits of the actual delivered state of Gen 27–31. It must have its own:
- generation plan and defined scope;
- acceptance criteria;
- dependencies and entry conditions;
- evidence-based audit results;
- tracked deferred-work register, including priority, rationale, impact, dependencies, and disposition;
- implementation and verification plan;
- Android APK built from its exact final verified commit;
- generation closeout.

Gen 32's consolidation scope includes, as justified by the audits:
1. Cross-generation integration and consolidation.
2. Resolution of integration defects and compatibility gaps.
3. Deferred refactoring and architectural improvements.
4. Technical-debt reduction.
5. Documentation improvements needed for maintainability and future development.
6. Evidence-led performance and resource optimisation.
7. Cross-generation regression and compatibility audits.
8. Resolution or explicit disposition of outstanding nonessential engineering work.

Gen 32 is not a dumping ground for broken or incomplete features. Essential functionality, correctness, security, compatibility, build integrity, and acceptance requirements must be completed in the generation that needs them. Gen 32 may address cross-generation defects discovered by its audits, but earlier generations must not knowingly ship broken features as completed.

## 6. Evidence and truthfulness rules

- Acceptance is based on observed evidence, not assumed completion.
- Distinguish implemented, tested, verified, and owner-device-accepted states.
- Record the exact source commit associated with each APK.
- Report unavailable tests and environmental limitations explicitly.
- Never infer successful installation or runtime behaviour solely from a successful build.
- Keep a traceable record of deferred work so it is not lost between generations.

## 7. Protected approval boundaries

This plan does not grant permission for production signing, release, publication, deployment, repository merging, or device installation. Those actions remain subject to the existing project approval rules and require explicit authorisation where applicable. APK production for generation validation must use the permitted non-production validation process and must not expose or use production signing credentials without approval.

## 8. Restructuring work required

The generation-plan restructuring must:
1. Review and define the deliverable scope and acceptance criteria for Gen 27–31.
2. Ensure each generation's scope is sized around a working feature set and its APK delivery.
3. Identify essential dependencies and validation requirements that cannot be deferred.
4. Move nonessential, disproportionately time-consuming work into Gen 32's tracked consolidation scope.
5. Create Gen 32 itself as a complete planned generation, including its audits, scope, dependencies, acceptance criteria, and deferred-work register.
6. Preserve the established sprint workflow, evidence standards, and approval boundaries.

This document establishes the mandatory delivery and deferral rules. Detailed feature scopes for each generation must be grounded in the repository's actual implementation and evidence-based audits; they must not be invented or marked complete in advance.


## Detailed Gen 27–32 sequence

The current detailed sequence is maintained in [docs/GENERATIONS/README.md](GENERATIONS/README.md):
- Gen 27 — Simulation Correctness
- Gen 28 — Autonomous Navigation & Action Reliability
- Gen 29 — Unified Cognition & Learning
- Gen 30 — Android Runtime & Performance Assurance
- Gen 31 — Expandable Scientific World Foundation
- Gen 32 — Consolidation, Integration & Deferred Engineering

This sequence supersedes earlier draft ordering that placed persistence consolidation in Gen 27 and simulation correctness in Gen 28. Gen 27's active approved scope is Simulation Correctness. Gen 26 persistence remains its starting foundation; only essential persistence corrections belong in Gen 27, while nonessential broad redesign is tracked for Gen 32.

Every generation now requires a working feature set and an Android validation APK built from its exact final verified commit, with functional/regression evidence and honest verification status. Gen 32 is explicitly reserved for evidence-based audits of Gen 27–31, consolidation and tracked deferred work.
