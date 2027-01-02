> **SUPERSEDED — HISTORICAL REFERENCE ONLY.** The single authoritative source for shared development rules is [docs/DEVELOPMENT_CONSTITUTION.md](../DEVELOPMENT_CONSTITUTION.md). This file is retained for traceability; do not use it as an independent or competing policy. Generation-specific scope and acceptance criteria remain in the relevant generation plan.

# Generation Sprint Standard

This former standalone sprint policy has been consolidated into the Development Constitution. The original text below is retained as historical context only.

---

Status: Active project rule
Applies to: Every Godot Frankenstein Engine generation, including Gen 27–32 and later generations.

## Standard allocation
- Each generation receives a standard **70-minute sprint allocation**.
- The 70 minutes are a planning and execution allocation, not a hard cap that permits incomplete or unsafe delivery.
- Record sprint start, elapsed time, remaining allocation, evidence-backed completion, blockers, and any approved continuation.
- Do not silently reset, extend, or misreport sprint time. If the generation cannot meet its acceptance criteria within the allocation, report the remaining work and use the established continuation/approval controls.

## Delivery priorities
1. Deliver the generation's working, user-visible features.
2. Preserve the generation's full approved scope and acceptance criteria.
3. Produce a working Android APK for each generation where an APK is a required/applicable deliverable.
4. Validate the APK built from the exact final commit; retain build, test, artifact, and verification evidence.
5. Complete regression coverage and required integration checks.

An APK is a validation deliverable unless separately authorised otherwise. Do not use production signing credentials or perform release, publication, deployment, installation, or merge actions without the user's explicit approval.

## Work sequencing and deferrals
- Keep essential correctness, safety/security, build integrity, compatibility, regression protection, and work required for the generation's features to function in the generation where they are needed.
- Move unnecessarily time-consuming, nonessential engineering out of Gen 27–31 and into Gen 32's dedicated consolidation/deferred-work scope.
- Do not defer work merely because it is difficult if it is essential to a working, safe, compatible generation.
- Every deferral must be recorded explicitly in Gen 32's deferred-work register, with originating generation, description, rationale, impact/risk, dependencies, evidence, and completion/acceptance criteria.
- A deferral is not completion. Keep it visible until verified closed.

## Progress and reporting
- Calculate progress from weighted, evidence-backed acceptance points; exclude already-completed work from the remaining denominator.
- Do not claim a pass without recorded evidence. Distinguish passed, failed, blocked, not run, and deferred.
- During an active sprint, follow the user's reporting preference: avoid unsolicited narrative reports; provide concise progress/status when requested and surface blockers that require user input.
- Keep the persistent project-level Smart Continue and Approve All Remaining Work controls available when work is paused or between sprints. Smart Continue resumes already-authorised safe in-scope work. Approve All Remaining Work applies only within the user's stated project/sprint boundaries and never overrides protected actions requiring explicit approval.

## Protected boundaries
No production signing, release, publication, deployment, merge, or device installation without explicit user approval. Preserve signing identity and existing project decisions. Do not treat an APK build as permission for any of those actions.

## Acceptance closeout
A generation is complete only when its approved acceptance criteria are met or each unmet item is clearly identified as blocked/deferred with explicit authority and tracking. For applicable generations, verify the APK corresponds to the exact final source commit and that the artifact is present and installable in the intended validation context. Record commit, artifact identity/hash where available, build result, test results, regressions, and unresolved risks.
