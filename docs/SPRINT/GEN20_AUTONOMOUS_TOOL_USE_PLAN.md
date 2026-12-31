# Gen 20 — Autonomous Tool Use & Practical Experimentation

## Sprint definition
- Planned duration: **80 minutes** (70-minute advanced sprint plus 10 additional minutes).
- Status: Prepared; implementation has not started.
- Branch: `feature/gen20-autonomous-tool-use`.
- Base branch: `feature/gen16-integrated-survival-discovery`.
- Base commit: `76f08089468bfa69d448502b27a5a34ec9cf3120`.
- Gen 16 remains the development baseline. No owner-device acceptance is implied.

## Objective
Advance Frank from discovering natural materials and completing one fixed sharpening experiment to independently recognising, creating, evaluating and practically using a simple tool. Build a reusable, data-driven foundation rather than adding a collection of unrelated scripted behaviours.

The sprint must preserve Frank's existing survival simulation, observation-gated knowledge, inventory, memory, world persistence and earlier-generation behaviour.

## End-of-sprint demonstration target
Where supported by the existing world and safely achievable within this sprint, demonstrate a complete autonomous loop:
1. Frank observes relevant natural materials and their affordances.
2. He identifies a plausible experiment or tool-making opportunity from what he has actually observed.
3. He performs a material operation and produces or improves a tool.
4. He recognises a practical use for the resulting tool and attempts one meaningful world interaction.
5. He evaluates the outcome, remembers what worked or failed, and can use that experience to inform a later decision.

The practical interaction must be real and testable, not dialogue claiming success. Choose the smallest useful interaction supported by the existing world architecture. Do not fake unsupported digging, terrain deformation, resource yields or physical effects. If a robust practical use cannot be completed within the sprint, deliver the reusable tool-use interface and a clearly bounded demonstrable interaction, recording the limitation.

## Advanced sprint work packages — 80 minutes

| Work package | Time | Intended outcome |
|---|---:|---|
| Baseline inspection and design | 10 min | Review Gen 16 material experiment, natural-resource affordances, inventory, AI decision loop, memory and world-state persistence. Identify the smallest coherent extension. |
| Tool capability and affordance model | 12 min | Add or refine data-driven tool/material capabilities so tools describe what they can do, rather than relying on item-name conditionals. |
| Reusable experimentation | 15 min | Generalise the Gen 16 sharpening proof of concept into validated, extensible experiment/action definitions with preconditions, outcomes and failure reasons. |
| Practical tool interaction | 15 min | Give the created sharpened stick one real, bounded, observable use in the existing world. Keep effects authoritative and testable. |
| Autonomous choice and evaluation | 10 min | Frank selects actions based on observed materials, needs, goals and known affordances; avoids repeating futile attempts and learns from outcomes. |
| Memory and world persistence | 8 min | Persist relevant tool state, transformations, outcomes and learned practical knowledge; verify save/load continuity and migration safety. |
| Tests and regression | 7 min | Add focused tests for affordances, experiment success/failure, practical use, autonomy, persistence and earlier-generation regression. |
| Documentation and CI readiness | 3 min | Record implemented behaviour, test evidence, limitations and next steps; ensure the validation workflow covers the new tests. |
| **Total** | **80 min** | |

## Engineering requirements
- Inspect the actual Gen 16 implementation before changing architecture; reuse sound components.
- Prefer capability/affordance data and generic action contracts over hard-coded item-specific branches.
- Keep Frank's knowledge observation-based. Do not grant hidden global knowledge of resources or world state.
- Keep survival needs active during experimentation and tool use; actions must account for hunger, hydration, stamina and safety.
- Ensure every claimed world effect is backed by a real state change and test.
- Persist stable identities and state safely; retain existing save-schema migrations.
- Keep Android compatibility in view: Godot 4.8, Compatibility renderer, ARMv7 and ARM64, offline operation, touch-first/mobile resource constraints.
- Avoid broad visual redesign or unrelated features.

## Acceptance criteria
- [ ] Gen 16 baseline and existing systems reviewed; implementation plan adjusted to actual code.
- [ ] Tool capabilities/affordances are data-driven and extensible.
- [ ] Experimentation supports validated preconditions, outcomes and understandable failures.
- [ ] Frank can autonomously decide to attempt a relevant experiment using only observed information.
- [ ] At least one produced tool has a real, bounded, testable practical use, or the documented fallback described above is delivered.
- [ ] Frank evaluates and remembers meaningful outcomes without falsely claiming success.
- [ ] Tool/material/world state survives save and load; earlier save migrations remain valid.
- [ ] Focused Gen 20 tests and existing regression suite pass.
- [ ] CI validation evidence and a concise sprint closeout are recorded.
- [ ] No owner-device acceptance is claimed without the user's Xperia L3 test.

## Explicit exclusions
- No terrain deformation or full digging system.
- No advanced crafting, shelter construction, camp building or village/civilisation systems.
- No additional workers.
- No general human-level reasoning or unrestricted physics-based crafting solver.
- No sacrifice-worker / temporary-immortality mode; retain it as a future idea only.
- No APK build unless separately requested.
- No merge, production signing, release, publication, deployment or installation without explicit user approval. Preserve the existing signing identity and do not replace it.

## Sprint controls
- This document prepares the sprint only; it does not start implementation.
- During execution, report evidence-backed progress against the 80-minute weighted work packages, not elapsed time alone.
- Keep **Smart Continue** and **Approve All Remaining Work** as separate controls in the development workflow. Approval does not override the explicit exclusions above.
- If a blocker requires a scope change, explain the impact and preserve working Gen 16 behaviour.
