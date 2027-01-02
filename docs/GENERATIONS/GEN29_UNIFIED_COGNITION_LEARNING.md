[Shared rules and approvals are governed by the [Development Constitution](../DEVELOPMENT_CONSTITUTION.md). This file defines only Gen 29-specific scope and acceptance criteria.]

# Gen 29 — Unified Cognition & Learning
**Duration:** 70-minute focused sprint.

## Objective
Connect Frank's cognition, memory, evidence, goal selection and verified action outcomes into one coherent decision cycle.

## Scope
- Orchestrated cycle: observe/context → retrieve → score/select → validate → execute → verify → record outcome/update confidence.
- Consume needs, environment observations, affordances, relevant memories and trusted facts.
- Distinguish observation, inference, hypothesis and confirmed outcome with provenance, confidence and timestamps.
- Use existing supported actions only; no invented physical capabilities.
- Feed Gen 28 verified success/failure/cancellation into experience and causal learning.
- Suppress repeated failed actions with bounded cooldown/replanning.
- Keep retrieval and prompt context relevant, reproducible and bounded.
- Language generation may explain/propose but cannot mutate world state, bypass affordance checks or promote unverified facts.
- Persist required continuity state through the existing save contract.

## Execution
Audit cognitive core, retrieval, prompt context, goal selector and Gen 28 outcome contract; define decision-cycle data; implement one end-to-end cycle; test evidence, failures, repeated learning and retrieval; run cognition/action/persistence regressions; review memory and CPU cost.

## Acceptance
- [ ] One traceable cycle connects context, retrieval, selection, verified outcome and memory update.
- [ ] Success is recorded only after world confirmation.
- [ ] Provenance distinguishes observation, inference and hypothesis.
- [ ] Repeated failures trigger deterministic suppression or replanning.
- [ ] Relevant retrieval is bounded and reproducible for fixed state.
- [ ] Language provider cannot bypass action validation or mutate world directly.
- [ ] Cognitive evidence/state survives save/load.
- [ ] Gen 27–28 and inherited cognition regressions pass.
- [ ] Exact-final-commit Android APK built; integrity/readiness verified.
- [ ] Evidence and Gen 30 handoff recorded.

**Hard gates:** no false success memory, unverified fact promotion or provider bypass of physical constraints.

**Defer to Gen 32:** on-device model training, mandatory large models, general-intelligence claims, new physical abilities, multi-agent society, wholesale cognitive rewrite, cloud dependency, heavyweight agent frameworks and broad memory architecture refactoring.
