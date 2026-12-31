# Gen 17 — Conversation Flow & Intelligence Improvements

## Generation definition
- Status: Scope prepared; implementation has not started.
- Branch: `feature/gen17-conversation-intelligence`.
- Base branch: `feature/gen16-integrated-survival-discovery`.
- Base commit: `76f08089468bfa69d448502b27a5a34ec9cf3120`.
- Gen 16 remains the development baseline.
- Gen 20 remains reserved for Autonomous Tool Use & Practical Experimentation.

## Objective
Improve Frank's conversational responses, chat flow and practical intelligence so interacting with him feels coherent, natural, attentive and context-aware. Frank should understand what the player means, maintain the thread of a conversation, use relevant memories and knowledge, and respond appropriately rather than relying on brittle phrase matching or disconnected canned replies.

This generation is a conversation and cognition quality pass. It must improve the existing Gen 11–16 systems without weakening offline operation, persistence, survival autonomy or Android compatibility.

## Target behaviour

### Conversation understanding
- Interpret player messages by meaning and conversational context, not only exact keywords or fixed phrase templates.
- Recognise common variations in wording, contractions, punctuation, simple typos and natural conversational phrasing.
- Distinguish questions, statements, requests, corrections, answers, greetings and teaching attempts where supported.
- Use recent conversation context to resolve references such as "that", "it", "why did you do that?" and follow-up questions.
- Ask a concise clarification question when the player's meaning is genuinely unclear instead of guessing.
- Avoid treating unrelated text as an answer to a question Frank previously asked.

### Coherent chat flow
- Keep track of the current conversational topic and relevant pending question.
- Respond to the player's latest message while preserving continuity with the preceding exchange.
- Avoid repeating greetings, questions, explanations or the same fallback response unnecessarily.
- Handle interruptions and topic changes gracefully.
- Ensure Frank's responses are relevant to what the player actually said.
- Keep replies appropriately concise by default, with more explanation when requested or useful.

### Better answers and intelligence
- Ground answers in Frank's actual state, observations, experiences and persisted knowledge.
- Use his needs, inventory, known resources, player identity and learned facts when relevant.
- Distinguish what Frank knows, suspects and does not know; do not invent experiences, facts or completed actions.
- Explain simple reasoning in a natural, understandable way without pretending to have capabilities he does not possess.
- Make responses consistent with Frank's primitive developmental stage and lived experience.
- Improve response variety without sacrificing factual consistency or character identity.

### Memory and learning integration
- Use existing persistent memories and taught facts when relevant to a conversation.
- Store useful new information only when it is clearly learned or established; avoid polluting memory with guesses or incidental wording.
- Preserve the player's learned name and use it naturally without overusing it.
- Support corrections: when the player corrects a misunderstanding, Frank should acknowledge and use the corrected information where appropriate.
- Maintain compatibility with existing save data and memory schema migrations.

### Dialogue and presentation
- Preserve the existing in-world speech bubble presentation.
- Ensure speech bubble text is readable, complete and updated cleanly as replies change.
- Prevent stale, overlapping, duplicated or truncated dialogue where practical.
- Keep the existing player chat interaction usable on the target Android device.

## Engineering approach
- First inspect the current dialogue, message parsing, cognition, memory and UI paths. Identify actual causes of poor responses before changing architecture.
- Prefer a small, testable intent/context pipeline with explicit boundaries over adding a large language model dependency.
- Keep the system fully offline and suitable for the Xperia L3 (Android 8.1/API 27, 3 GB RAM).
- Do not introduce cloud services, API keys, network dependencies or heavyweight runtime models.
- Keep response generation deterministic where necessary for safety and testability, but allow context-aware variation.
- Separate understanding, context resolution, response selection and memory updates so each can be tested.
- Keep survival simulation and autonomous world behaviour running independently of chat.
- Preserve existing player name learning, teaching, item transfer and Gen 16 survival/material systems.

## Validation and acceptance criteria
- [ ] Audit existing response and chat-flow behaviour; record concrete failure modes found in code/tests.
- [ ] Add tests for natural wording variations and intent recognition.
- [ ] Add tests for follow-up context, references and topic changes.
- [ ] Add tests that Frank asks for clarification when needed and does not fabricate an answer.
- [ ] Add tests for relevant use of player name, known facts, observations, inventory and current needs.
- [ ] Add tests for corrections and memory updates, including persistence across save/load.
- [ ] Add tests preventing repeated, stale or unrelated fallback replies.
- [ ] Verify dialogue bubble updates remain correct and do not lose or duplicate responses.
- [ ] Run the full earlier-generation regression suite.
- [ ] Verify offline operation and keep Android resource usage within the project's constraints.
- [ ] Document remaining limitations and evidence from automated tests.

## Out of scope
- Autonomous tool creation/use and material experimentation improvements; these remain Gen 20.
- Terrain deformation, advanced crafting, construction, village systems or additional workers.
- Cloud AI, external LLM APIs, online services or required internet access.
- Replacing Frank's character, developmental stage or established identity.
- APK creation unless separately requested.
- Merge, production signing, release, publication, deployment or installation without explicit user approval.
- No owner-device acceptance is claimed until the user tests the build on the Xperia L3.

## Delivery discipline
- Preserve Gen 16 as the baseline and avoid unrelated redesigns.
- Make changes incrementally and validate each layer.
- Record evidence-backed completion, actual test results and known limitations.
- Keep this generation's implementation separate from the later Gen 20 tool-use work.
