# Gen30 — Unified Cognition & Learning

**Duration:** 60 minutes.  
**Primary objective:** Connect Frank's existing cognition, memory, evidence, goal selection and action outcomes into one coherent decision cycle, so learning reflects what actually happened.

## Why this generation exists

The project already has working memory, experiences, causal relations, provenance-labelled facts, retrieval and survival-driven action selection. The next step is integration and reliability, not importing a large AI framework or pretending a language model is a complete autonomous brain.

## 60-minute execution

| Time | Work |
|---|---|
| 0–6 | Inspect cognitive core, prompt context, goal selector, experience/causal stores and Gen29 action outcome contract. |
| 6–12 | Define the decision-cycle data contract and evidence/provenance rules. |
| 12–34 | Implement one end-to-end cycle: observe/context → retrieve → score/select → execute → verify → record outcome/update confidence. |
| 34–45 | Add deterministic tests for evidence, failed actions, repeated learning and memory retrieval. |
| 45–55 | Run cognition + action + persistence regressions; review bounded memory and CPU cost. |
| 55–60 | Record evidence and Gen31 instrumentation needs. |

## In scope

- A single orchestrated decision cycle that consumes current needs, environment observations, available affordances, memories and trusted facts.
- Separate observation, inference, hypothesis and confirmed outcome. Preserve provenance, confidence and timestamps.
- Select among existing supported actions using transparent scoring; do not invent capabilities Frank cannot physically perform.
- Feed Gen29 verified success/failure/cancellation results back into episodic experience and causal learning.
- Prevent repeated identical failed actions from being selected indefinitely; add a bounded cooldown or failure penalty with decay.
- Retrieve relevant memories by context/relevance and keep prompt/working-memory size bounded.
- Keep language generation as a communication interface. It may explain or propose, but it must not bypass action validation or directly assert unverified world facts.
- Persist the minimum state needed for deterministic continuity through Gen27's authoritative persistence contract.
- Add a concise diagnostic trace for why a goal was selected and which evidence influenced it.

## Out of scope

- Training neural networks on-device or adding a large mandatory model.
- Claiming general intelligence, self-awareness or unlimited learning.
- New physical abilities, tools, crafting systems or multi-agent society.
- Replacing the entire cognitive core or language provider.
- Cloud-hosted AI dependency.
- APK build/install/release.

## Critical acceptance criteria

1. One traceable decision cycle connects context, retrieval, action selection, verified execution outcome and memory update.
2. Frank cannot record a successful experience until the world confirms the action succeeded.
3. Facts retain source/provenance and distinguish direct observation from inference/hypothesis.
4. Repeated failed actions are suppressed or reconsidered through a deterministic, tested mechanism.
5. Relevant memory retrieval is bounded and reproducible for a fixed test state.
6. Language-provider output cannot directly mutate world state or bypass physical affordance checks.
7. Cognitive state round-trips through Gen27 persistence and inherited Gen16–Gen29 regressions pass.

## Automated tests

- Same state/seed produces same action score and selection under deterministic mode.
- Direct observation, inference and hypothesis retain distinct provenance.
- Failed/cancelled action creates a failure experience, not a success memory.
- Repeated failure triggers cooldown/replanning and later recovers when conditions change.
- Relevant memory is retrieved; irrelevant/low-confidence memory is not promoted to fact.
- Prompt/context size remains within a fixed budget as memories grow.
- Provider hallucinated action or fact is rejected by the action/knowledge validation boundary.
- Cognitive state save/load preserves evidence and confidence.

## Device validation

Later, after APK approval, measure local inference startup, response latency, memory use, cancellation and fallback on the minimum Android device. The simulation must remain functional if the optional language provider is unavailable or fails.

## Open-source/reuse decision

Reuse the current project-owned cognitive core and provider interfaces first. Do not add LangChain, a vector database or a heavyweight agent framework for a single local resident. If semantic retrieval later needs an external library, compare licence, Android ABI support, binary size and memory against a small deterministic project-owned retrieval index.

## 100-point evidence ledger

- 10 pts: current cognition/data-flow audit.
- 20 pts: unified decision-cycle orchestration.
- 15 pts: evidence/provenance and confidence discipline.
- 20 pts: verified action-outcome learning and failure recovery.
- 15 pts: bounded relevant memory retrieval.
- 10 pts: language-provider safety boundary and diagnostics.
- 10 pts: persistence/regression, review and evidence.

**Hard gate:** no false success memory, no unverified fact promotion, no provider bypass of physical action constraints.

## Risks and fallback

- Risk: existing cognitive stores have incompatible shapes. Fallback: add a narrow adapter and migrate only the fields needed for this cycle; avoid a wholesale rewrite.
- Risk: scoring weights are not yet evidence-based. Fallback: keep transparent deterministic defaults and log scores; do not claim learned optimal behaviour.
- Risk: context growth harms mobile performance. Fallback: strict retrieval/prompt budgets and a simple bounded index.

## Handoff to Gen31

Gen31 instruments decision latency, retrieval cost, memory growth and fallback reliability using the diagnostic events introduced here.
