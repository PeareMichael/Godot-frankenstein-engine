# Development Documentation Index

This directory is the entry point for continuing the Godot Frankenstein Engine consistently across sessions.

## Read first

1. [Canonical Operating Context](FRANKENSTEIN_ENGINE_OPERATING_CONTEXT.md) — project direction, invariants, generation order, sprint contract, approvals and session-start checklist.
2. [Development Standard](../DEVELOPMENT_STANDARD.md) — complete engineering procedure, reuse-first research, Android rules, pre-sprint preparation, deep review and delivery gates.
3. [Current Generation Handover](../SPRINT/CURRENT_GENERATION_HANDOVER.md) — live branch/PR/head, known state, next actions and unresolved verification.

## Technical authority

- [Gen25 Consolidated Working Baseline](../BASELINES/GEN25_CONSOLIDATED_WORKING_BASELINE.md) — inherited foundation, baseline status, invariants and outstanding acceptance gates.
- [Gen27 Simulation Correctness Plan](../SPRINT/GEN27_SIMULATION_CORRECTNESS_PLAN.md) — active generation mission, scope, 100-point acceptance model and test requirements.
- [Repository README](../../README.md) — concise project overview and platform metadata.

## Rules for maintaining these documents

- Update the current handover whenever the active branch/head, workflow state, blocker or next action materially changes.
- Do not rewrite historical baseline records to make later work appear accepted.
- Record owner decisions and date them; update the operating context only when the rule genuinely changes.
- Link evidence to exact commits and workflow runs. A workflow result on another commit is not evidence for the current head.
- Keep detailed implementation plans in generation-specific files; this index should remain short and navigable.

## Standard sprint controls

The project-wide **Smart Continue** and **Approve All Remaining Work** controls remain available whether a sprint is active or not. Their exact meanings, resume behaviour and protected approval boundaries are defined in the [Canonical Operating Context](FRANKENSTEIN_ENGINE_OPERATING_CONTEXT.md#8-project-wide-continuation-controls). Use that contract consistently in every generation and whenever the owner asks to continue the project.
