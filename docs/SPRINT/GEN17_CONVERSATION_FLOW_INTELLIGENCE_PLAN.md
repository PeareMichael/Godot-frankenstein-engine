# Gen 17 — Unified Cognitive Foundation

## Generation definition
- Status: Initial implementation completed; automated validation passed; debug APK built and signature-verified; awaiting owner-device testing.
- Sprint duration: **70 minutes**.
- Branch: `feature/gen17-conversation-intelligence`.
- Base branch: `feature/gen16-integrated-survival-discovery`.
- Base commit: `76f08089468bfa69d448502b27a5a34ec9cf3120`.
- Gen 16 remains the development baseline.
- Gen 20 remains reserved for Autonomous Tool Use & Practical Experimentation.
- This plan supersedes the earlier conversation-only framing. Conversation is one output of Frank's shared intelligence, not a separate brain.

## Objective
Deliver the smallest coherent, testable foundation of Frank's unified cognitive architecture within a 70-minute implementation sprint. Frank must begin to use shared, grounded knowledge to interpret his world, maintain a current working understanding, evaluate goals/actions, learn from outcomes, and communicate from the same information.

This sprint is a foundation, not a claim that a complete human-like brain or general intelligence can be delivered in 70 minutes. The architecture must be designed for progressive expansion, while the sprint must produce demonstrable behavioural improvement.

## Unified architecture direction
Build one modular cognitive cycle, informed by (but not dependent on) the following open-source research:
- **Soar:** working memory, decision cycle, semantic/episodic memory and learning principles.
- **OpenCog Hyperon:** structured knowledge, relationships and explicit reasoning concepts; research reference only while maturity/integration suitability is uncertain.
- **MicroPsi:** needs, motivation, attention and curiosity as influences on priorities.
- **GOAP:** goal-oriented action selection and bounded multi-step planning.
- **Cognee / mnem:** memory organisation, retrieval and knowledge-graph research; do not add heavyweight runtime dependencies without target-device evidence.
- **LimboAI:** optional Godot behaviour organisation/debugging comparison, not a second competing decision-maker.
- **llama.cpp:** optional future language-model experiment only; not a Gen17 dependency.

The implementation should favour lightweight native Godot/GDScript contracts and reuse of existing code. No framework is adopted solely because it appears in this research list.

## 70-minute sprint allocation

| Work package | Time | Required outcome |
|---|---:|---|
| 1. Gen16 audit and integration decision | 8 min | Inspect current cognition, memory, needs, world observations, autonomous decisions and dialogue. Identify the smallest safe integration seam. Record why external frameworks are or are not suitable; no dependency added without evidence. |
| 2. Shared cognitive cycle and working context | 12 min | Establish a lightweight central cognitive coordinator/context contract that gathers current observations, needs, active goal, relevant knowledge and pending interaction. Keep it bounded and testable. |
| 3. Grounded world knowledge and belief state | 12 min | Represent known facts with source/provenance (observed, experienced, taught or predefined), confidence/status and update rules. Distinguish known, suspected and unknown; update or invalidate beliefs when contradicted. No hidden global knowledge. |
| 4. Experience and outcome learning | 10 min | Capture a bounded action/experience record with intention, expected outcome, actual outcome and result classification (success, failure, interrupted or inconclusive). Demonstrate at least one learned result changing a later choice. |
| 5. Bounded goal evaluation and planning | 10 min | Connect current needs/knowledge/capabilities to a small candidate-goal/action evaluation. Reuse existing actions; support feasibility, priority, goal persistence and reconsideration. Avoid unbounded search and do not implement Gen20 tool-use expansion. |
| 6. Shared intelligence in conversation | 6 min | Make dialogue retrieve from the same grounded knowledge, current state and recent context. Improve one or more verified chat-flow failure modes; never invent observations, memories or completed actions. |
| 7. Tests, regression and closeout | 12 min | Add focused tests for provenance/unknowns, belief correction, outcome learning changing a decision, bounded planning, grounded follow-up dialogue and persistence. Run relevant and full available regression checks; document actual evidence and limitations. |
| **Total** | **70 min** | |

## Minimum demonstrable end state
A focused test scenario should show Frank:
1. Receives an observation or teaching input.
2. Adds a grounded item to his shared knowledge with its source.
3. Uses that knowledge with his current needs/capabilities to evaluate a feasible goal or action.
4. Records an outcome from an existing supported action or a controlled test fixture.
5. Updates a belief or preference based on that outcome.
6. Uses the updated knowledge to make a measurably different later choice.
7. Answers a related player question using the same knowledge, while admitting what remains unknown.
8. Retains the supported learned information through save/load.

Where existing architecture cannot safely support a real-world action in this sprint, use a clearly labelled deterministic test fixture; do not claim a physical effect that did not occur.

## Engineering and device requirements
- Godot 4.8 Compatibility renderer; Xperia L3, Android 8.1/API 27, 3 GB RAM.
- ARMv7 and ARM64 compatibility; fully offline operation.
- No mandatory cloud services, network access, API keys, external LLM or heavyweight Python runtime.
- Prefer native GDScript and compact data structures; profile before adopting native libraries or large databases.
- Keep cognitive processing bounded per update; avoid unbounded planner loops or expensive continuous inference.
- Preserve Gen16 survival, natural-resource, material-experiment, item, player-name, teaching, item-transfer and save/load functionality.
- Preserve existing memory schema and migrations; add a migration only if the implementation genuinely changes persisted data.
- Conversation and physical behaviour must consume shared knowledge/state contracts. Do not create a chat-only intelligence layer or a second autonomous decision-maker.
- Keep the existing in-world speech bubble and avoid unrelated UI redesign.

## Acceptance criteria
- [x] Gen16 cognitive/perception/memory/needs/decision/dialogue paths audited; existing architecture and integration seams inspected.
- [x] Lightweight shared cognitive core and working context introduced without replacing working Gen16 systems.
- [x] Knowledge records distinguish source, known/suspected status and confidence.
- [x] New evidence updates earlier knowledge records with revision tracking.
- [x] Recorded success/failure changes later action evaluation in deterministic tests.
- [x] Bounded goal/action evaluation uses existing survival and action capabilities.
- [x] Dialogue and physical decision-making consume the shared cognitive core.
- [x] Follow-up dialogue reuses the previous grounded topic, handles unknowns and avoids fabricated experiences.
- [x] Cognitive knowledge, experience, action outcomes and dialogue context support save/load; memory schemas 1–4 remain accepted.
- [x] Gen16 regression suite and Gen17 cognitive tests pass in CI; run 53007225196.
- [x] Longer-term intelligence capabilities are preserved in docs/VISION/FRANKS_VISION.md.

## Explicit exclusions
- No claim of human-level intelligence, consciousness or complete personhood.
- No complete Soar, Hyperon, Cognee, MicroPsi or LLM runtime integration without separate compatibility and performance evidence.
- No mandatory LLM or cloud AI.
- No unrestricted reasoning, huge knowledge graph, unrestricted planner or open-ended background cognition.
- No Gen20 autonomous tool creation/use expansion, new practical material experiments, terrain deformation, advanced crafting or construction.
- No village/civilisation systems or additional workers.
- Produce a debug-signed Gen17 Android APK after implementation, regression tests and export/signature verification; no production signing.
- No merge, production signing, release, publication, deployment or installation without explicit user approval; preserve signing identity.
- No owner-device acceptance is claimed until the user tests on the Xperia L3.

## Delivery discipline
- This is a 70-minute sprint, not a promise that all future intelligence capabilities will be completed.
- Progress is evidence-based against the work packages, not elapsed time alone.
- Preserve Gen16 as the baseline and keep changes focused.
- If a capability cannot be implemented and tested safely within the sprint, record it in the Frank's Vision future-development requirements rather than rushing in a fragile implementation.
- Smart Continue and Approve All Remaining Work remain separate controls; approval does not override the exclusions above.
- APK delivery is a required final sprint deliverable, subject to successful build and verification.


## Sprint execution closeout

- Implementation branch: `feature/gen17-conversation-intelligence`.
- Implementation code commit used for the verified APK: `15670469b42d51e0af1caf06c4d98ce08ba72c06`.
- Validation workflow: run `53007225196` — passed.
- Android APK workflow: run `53007225253` — passed.
- APK artifact ID: `18346647802`.
- APK: `Gen17-Godot-Frankenstein-Engine.apk`, Android package version `0.17.0`, version code `17`, approximately 54 MiB.
- APK signature: verified by apksigner; one signer; APK Signature Scheme v2 and v3 verified.
- APK SHA-256: `6d645aafa8534762270733bd2cf9ac39918ae219936690dd1808a9ce5578b9db`.
- Build signing is a temporary debug key; this is not a production-signed release.
- The user has not yet installed or owner-tested this build on the Xperia L3. No owner-device acceptance is claimed.
- PR #21 remains open, draft and unmerged. No release, publication, deployment or installation was performed.

### Implemented foundation

- `scripts/frank_cognitive_core.gd`: grounded knowledge with source/confidence/status/revision, working context, bounded experiences, action outcome scoring, teaching retrieval and conversational follow-up context.
- `scripts/autonomous_resident.gd`: connects world observations, teaching, survival outcomes, object movement, goal evaluation, dialogue, and persistence to the shared core.
- `tests/gen17_cognitive_test.gd`: validates provenance, belief updates, unknown acknowledgement, follow-up context, outcome-based action scoring and save-state restoration.
- Memory schema v5 stores cognitive state and retains schema 1–4 migration support.
- Android export preset version updated to 0.17.0 / code 17; dedicated Gen17 validation and APK workflows added.

### Remaining limitations

This is a lightweight cognitive foundation, not human-level or general intelligence. It does not yet provide deep causal reasoning, open-ended abstraction, generalized procedural skill learning, rich social cognition, a large knowledge graph, a complete Soar/Hyperon runtime, or an on-device language model. These remain future requirements in Frank's Vision. GOAP and external cognitive frameworks were not integrated as dependencies during this sprint; current goal scoring is bounded and builds on the existing action system.
