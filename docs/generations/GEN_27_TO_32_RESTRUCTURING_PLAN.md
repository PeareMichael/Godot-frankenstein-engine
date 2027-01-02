# Gen 27–32 Generation Restructuring Plan

Status: Planning standard / restructuring directive
Repository: Godot Frankenstein Engine

## Governing rule
Gen 27, Gen 28, Gen 29, Gen 30, Gen 31, and Gen 32 each receive a 70-minute standard sprint allocation under the Generation Sprint Standard. The allocation is not permission to reduce essential quality or claim completion without evidence.

## Gen 27–31
For each of Gen 27, Gen 28, Gen 29, Gen 30, and Gen 31:
- Preserve the generation's original purpose, feature scope, dependencies, regression requirements, and acceptance criteria.
- Prioritise implementation and delivery of working features.
- Produce a working Android APK as a required validation deliverable where applicable.
- Build and verify the APK against the exact final commit for that generation.
- Keep essential correctness, safety/security, compatibility, build integrity, and feature-critical work in that generation.
- Move only unnecessarily time-consuming, nonessential engineering into Gen 32.
- Record any proposed deferral immediately so it cannot disappear between generations; transfer it into the Gen 32 register.

Do not invent or rewrite generation feature specifications during this restructuring. Reconcile the rule against the authoritative existing generation plans and retain their detail.

## Gen 32 — Consolidation and Deferred-Work Generation
Gen 32 is a real generation to be created and prepared, not a placeholder. Its plan must include:
- Purpose: consolidate and close deferred nonessential engineering from Gen 27–31 after evidence-based audits.
- Scope: integrate deferred work, resolve cross-generation inconsistencies, improve maintainability and documentation, and close explicitly tracked technical debt without destabilising accepted functionality.
- Dependencies: completed/evidence-backed audits of Gen 27–31; source commits and test/build evidence; each deferred item’s dependencies and risk assessment.
- Acceptance criteria: every register item is verified closed, explicitly carried forward with rationale/approval, or proven no longer applicable; regression suite passes; integration/build checks pass; Android APK is produced and verified against Gen 32's exact final commit where applicable; final consolidation report records evidence and remaining risks.
- Deliverables: a dedicated Gen 32 plan, scope, dependencies, acceptance criteria, execution checklist, and maintained deferred-work register.

### Gen 32 deferred-work register
Create one entry for every deferral with these required fields:
| Field | Required content |
|---|---|
| ID | Stable unique identifier |
| Origin | Gen 27, 28, 29, 30, or 31 |
| Work item | Specific deferred engineering task |
| Reason | Why it is nonessential to the originating generation |
| Risk/impact | User, technical, compatibility, security, and maintenance impact |
| Dependencies | Required work, commits, or systems |
| Evidence | Links/identifiers for audit and source evidence |
| Acceptance criteria | Observable conditions for closure |
| Status | Proposed, accepted, in progress, blocked, verified closed, or cancelled |
| Closure evidence | Tests, commits, artifacts, and reviewer/owner outcome |

No essential correctness, safety/security, build integrity, compatibility, or feature-critical work may be moved into this register as a way to ship a broken generation.

## Restructuring procedure
1. Read and inventory the authoritative Gen 27–31 plans and current implementation state.
2. Preserve all original scope and acceptance criteria.
3. Apply the 70-minute standard to each generation's sprint definition.
4. Audit proposed time-consuming work item by item; defer only demonstrably nonessential work.
5. Create Gen 32 as a complete planned generation and establish its deferred-work register.
6. Cross-link the standard and generation plans; check that no conflicting 60-minute default remains.
7. Validate each generation's APK/build requirements and protected approval boundaries.
8. Report the exact files and commit changed, unresolved conflicts, and evidence. Do not claim full restructure until authoritative plans have been reconciled.

## Protected boundaries
No merge, production signing, release, publication, deployment, or device installation without explicit user approval. APKs are validation deliverables. Preserve the user's existing project and generation decisions.
