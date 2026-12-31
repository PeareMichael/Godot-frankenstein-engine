# Gen 17 — Overall Intelligence, Learning & Conversation Improvements

## Generation definition
- Status: Scope prepared; implementation has not started.
- Branch: `feature/gen17-conversation-intelligence`.
- Base branch: `feature/gen16-integrated-survival-discovery`.
- Base commit: `76f08089468bfa69d448502b27a5a34ec9cf3120`.
- Gen 16 remains the development baseline.
- Gen 17 is a broad intelligence improvement generation. Conversation is one visible part of the work, not the whole objective.
- Gen 20 remains reserved for Autonomous Tool Use & Practical Experimentation.

## Objective
Improve Frank's overall intelligence so he becomes a more capable, coherent and adaptive autonomous individual. Strengthen how he perceives and interprets information, builds and updates an understanding of the world, remembers experiences, learns, reasons, solves problems, makes decisions, plans, adapts after outcomes and communicates with the player.

The goal is not to make Frank merely sound intelligent. His decisions and behaviour should demonstrate better understanding and learning. Any claimed knowledge, reasoning or capability must be grounded in information available to him and reflected in testable behaviour.

This generation improves the foundations across cognition, learning, memory, decision-making, autonomy and conversation while preserving Frank's developmental stage, offline operation, persistence, survival autonomy and Android compatibility.

## Intelligence capabilities

### Perception and understanding
- Audit how Frank receives and interprets sensory observations and world events.
- Improve the conversion of observations into meaningful information about objects, resources, actors, conditions and events.
- Distinguish direct observations from remembered information, taught facts, assumptions and unknowns.
- Track relevant changes rather than treating the world as a collection of disconnected snapshots.
- Avoid granting Frank hidden global knowledge of resources or events he has not perceived or learned about.

### World understanding and internal state
- Strengthen a compact, persistent representation of what Frank currently knows about himself, the player and relevant parts of the environment.
- Represent useful relationships between entities, properties, locations, actions and outcomes where supported by observed or learned evidence.
- Keep beliefs consistent with current observations and update or invalidate outdated information when contradicted.
- Make his understanding available to decision-making and conversation through shared, testable interfaces.

### Reasoning and problem-solving
- Improve the ability to compare possible actions against goals, needs, known constraints and expected outcomes.
- Support simple multi-step reasoning and planning rather than only isolated reactions.
- Recognise when an action is unlikely to work, when prerequisites are missing, or when a different approach is preferable.
- Use cause-and-effect information learned from experience or teaching.
- Break a manageable problem into smaller steps where the existing simulation supports it.
- Do not claim general human-level reasoning or introduce unbounded planning.

### Learning and adaptation
- Learn from direct experience, observation, player teaching and the outcomes of Frank's own decisions.
- Compare expected and actual outcomes and adjust future choices when evidence supports doing so.
- Distinguish a successful, failed, interrupted or inconclusive attempt.
- Avoid treating one coincidence as a proven rule; confidence should reflect the available evidence.
- Generalise cautiously when two situations share relevant properties, without inventing unsupported capabilities.
- Ensure learned information can influence later decisions, not merely appear in dialogue.

### Memory and knowledge management
- Improve how Frank selects, organises, retrieves and applies useful memories.
- Preserve important personal experiences, learned facts, player information and relevant world knowledge.
- Reduce irrelevant or duplicate memory entries and avoid storing guesses as facts.
- Retain useful context across save/load and preserve existing memory schema migrations.
- Support corrections and updates when new evidence disproves an earlier belief.
- Make memory retrieval relevant to the current task or conversation rather than dumping unrelated memories.

### Decision-making and autonomous behaviour
- Improve prioritisation across survival, exploration, social interaction and other already-supported goals.
- Make decisions more consistent with Frank's current needs, knowledge, capabilities, resources and remembered outcomes.
- Reduce aimless, repetitive, contradictory or rapidly oscillating behaviour.
- Maintain a meaningful goal long enough to make progress, but reconsider it when circumstances or evidence change.
- Include basic checks for feasibility, urgency and risk before committing to an action.
- Keep autonomy active without requiring the player to direct every step.

### Self-understanding and uncertainty
- Improve Frank's ability to represent his own needs, condition, capabilities, limitations and current intentions.
- Distinguish what he knows, believes, suspects and does not know.
- Ask for information or clarification when a decision depends on something he cannot determine.
- Avoid fabricating memories, sensory observations, motives, facts or completed actions.
- Communicate uncertainty naturally and consistently with his developmental stage.

## Conversation and social intelligence

### Conversation understanding
- Interpret player messages by meaning and context, not only exact keywords or fixed phrase templates.
- Recognise common variations in wording, contractions, punctuation, simple typos and natural conversational phrasing.
- Distinguish questions, statements, requests, corrections, answers, greetings and teaching attempts where supported.
- Use recent context to resolve references such as "that", "it" and follow-up questions.
- Ask concise clarification questions when meaning is genuinely unclear.
- Avoid treating unrelated text as an answer to a question Frank previously asked.

### Coherent chat flow
- Track the current conversational topic and relevant pending question.
- Preserve continuity while responding to the player's latest message.
- Handle interruptions and topic changes gracefully.
- Avoid repeated greetings, questions, explanations and fallback replies.
- Keep replies concise by default, with more explanation when useful or requested.

### Grounded, natural communication
- Use Frank's real state, observations, experiences, goals and persisted knowledge when relevant.
- Explain simple reasoning in a way that reflects his actual developmental stage.
- Respond to corrections and acknowledge misunderstandings.
- Use the player's learned name naturally without overusing it.
- Ensure dialogue reflects what Frank is actually doing, knows or intends, rather than narrating unsupported achievements.
- Preserve his character identity and allow his communication to develop as his experiences accumulate.

### Dialogue presentation
- Preserve the existing in-world speech bubble presentation.
- Ensure speech bubble text is readable, complete and updated cleanly.
- Prevent stale, overlapping, duplicated or truncated dialogue where practical.
- Keep the player chat interaction usable on the target Android device.

## Engineering approach
- Begin with an evidence-based audit of current perception, cognition, decision, memory, learning, autonomous behaviour, dialogue and UI systems. Identify concrete failure modes before redesigning.
- Prefer a coherent, modular cognition architecture with shared knowledge/state contracts over disconnected scripted fixes.
- Build only the smallest reusable foundations that can be demonstrated and tested within this generation.
- Separate observation, belief/knowledge updates, memory retrieval, reasoning/planning, action selection, outcome evaluation and communication sufficiently for focused tests.
- Ensure learning and memory affect actual future behaviour, not only dialogue.
- Keep all knowledge grounded in observations, experiences, teaching or explicitly defined initial knowledge.
- Keep the system fully offline and suitable for the Xperia L3 (Android 8.1/API 27, 3 GB RAM).
- Do not introduce cloud services, API keys, network dependencies or heavyweight runtime models.
- Keep survival simulation and autonomous world behaviour running independently of chat.
- Preserve existing player name learning, teaching, item transfer, Gen 16 survival and material systems.
- Avoid a broad visual redesign; prioritise intelligence and behavioural correctness.

## Validation and acceptance criteria
- [ ] Audit current cognition, perception, memory, learning, decision-making, autonomy and conversation; document concrete weaknesses.
- [ ] Establish shared, testable knowledge/state interfaces so cognition and conversation use consistent information.
- [ ] Add tests for observed-versus-unobserved knowledge and belief updates when evidence changes.
- [ ] Add tests showing learned facts or experiences influence later decisions.
- [ ] Add tests for comparing feasible choices, simple multi-step planning and goal persistence/reconsideration.
- [ ] Add tests for outcome evaluation and adaptation after success, failure and inconclusive attempts.
- [ ] Add tests for memory relevance, correction, deduplication where appropriate, and save/load persistence.
- [ ] Add tests for uncertainty, clarification and prevention of fabricated knowledge or actions.
- [ ] Add tests for natural wording variations, follow-up context, topic changes and relevant grounded responses.
- [ ] Add tests preventing repeated, stale, contradictory or unrelated autonomous/dialogue behaviour.
- [ ] Verify existing survival priorities and autonomous routines continue to function.
- [ ] Verify dialogue bubble updates remain correct and do not lose or duplicate responses.
- [ ] Run the full earlier-generation regression suite.
- [ ] Verify offline operation and maintain Android resource constraints.
- [ ] Document demonstrated intelligence improvements, test evidence and remaining limitations.

## Out of scope
- Autonomous tool creation/use and the practical material experimentation expansion; these remain Gen 20.
- Terrain deformation, advanced crafting, construction, village/civilisation systems or additional workers.
- Cloud AI, external LLM APIs, online services or required internet access.
- Unrestricted general intelligence, human-level reasoning or unsupported claims of sentience/consciousness.
- Replacing Frank's character, developmental stage or established identity.
- APK creation unless separately requested.
- Merge, production signing, release, publication, deployment or installation without explicit user approval.
- No owner-device acceptance is claimed until the user tests the build on the Xperia L3.

## Delivery discipline
- Preserve Gen 16 as the baseline and avoid unrelated redesigns.
- Make changes incrementally and validate each layer.
- Prioritise measurable improvements to actual decisions and behaviour, not impressive-sounding dialogue alone.
- Record evidence-backed completion, actual test results and known limitations.
- Keep this generation's intelligence work separate from the later Gen 20 tool-use work.
