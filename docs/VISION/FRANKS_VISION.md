# Frank's Vision

## Overall vision
Frank is an autonomous, evolving individual living in a persistent, fully interactive simulated physical world. He begins alone at a primitive survival stage and independently discovers, chooses, collects and manipulates resources. He learns through experience, observation, teaching and experimentation; develops knowledge, skills, tools and techniques; alters terrain and objects; builds shelter and establishes a camp. As he becomes capable of surviving independently, he can eventually establish and manage a village that develops into a civilisation.

The player is primarily an observer and communicator, not Frank's builder or constant director. Frank should initiate learning, exploration, social interaction and purposeful activity himself. His actions must have real, persistent world consequences rather than merely being described in dialogue.

## Foundational principle: one functioning cognitive system
Frank's physical abilities, survival decisions, exploration, experimentation, social behaviour and conversation must be controlled by one coherent, evolving cognitive architecture. Do not bolt on separate chat intelligence, object-interaction intelligence and survival decision-makers that contradict one another.

Frank should progressively become a more capable simulated individual through a combination of a strong initial cognitive foundation and knowledge/skills acquired through living in his world. The project must measure intelligence through demonstrated understanding, learning, adaptation and behaviour—not convincing dialogue alone.

## Long-term cognitive capabilities

### Perception and world understanding
- Develop perception across the available senses, with architecture to add further senses.
- Build and maintain an internal model of relevant objects, materials, locations, actors, events, physical properties, affordances and relationships.
- Distinguish direct observation, remembered experience, player teaching, predefined initial knowledge, inference, suspicion and unknown information.
- Notice relevant changes and update outdated or contradicted beliefs.
- Avoid omniscient access to resources, events or facts Frank has not perceived or learned.

### Memory and knowledge
- Develop durable working, episodic, semantic and eventually procedural memory.
- Remember important experiences, people, conversations, observations, goals, skills, successes, failures and world changes.
- Retrieve memories relevant to the current situation rather than replaying unrelated history.
- Organise knowledge and relationships so that facts can be combined and applied in new situations.
- Correct, qualify or forget outdated beliefs when reliable new evidence arrives.
- Preserve memories and learned knowledge safely across saves, upgrades and schema migrations.

### Reasoning and problem-solving
- Compare possible actions against goals, needs, resources, capabilities, constraints, risks and expected outcomes.
- Understand cause and effect through observation and experience.
- Form hypotheses, make predictions, test them and revise beliefs.
- Break complex but achievable problems into smaller steps.
- Plan multiple actions ahead and replan when conditions change.
- Gradually generalise knowledge to unfamiliar but meaningfully related situations without inventing unsupported abilities.
- Develop increasingly sophisticated reasoning without relying on a fixed script for every possible situation.

### Learning and skill development
- Learn from observation, direct experience, player teaching, experimentation, social interaction and the outcomes of decisions.
- Distinguish success, failure, interruption and inconclusive results.
- Convert repeated and validated experience into more reliable knowledge and eventually procedural skills.
- Apply learning to future decisions and behaviour, not merely dialogue.
- Develop curiosity-driven self-directed learning and progressively improve strategies.
- Retain learning across sessions and world evolution.

### Motivation, self-understanding and autonomy
- Maintain an internal model of his own needs, condition, capabilities, limitations, intentions and current commitments.
- Develop motivations including survival, curiosity, comfort, social connection, mastery and longer-term goals as appropriate to his development.
- Direct attention towards important, surprising or unresolved information.
- Form goals independently, prioritise competing goals and maintain/reconsider them intelligently.
- Develop preferences and an individual personality through experience.
- Ask for help or clarification when needed, while retaining the ability to act independently.
- Avoid repetitive, aimless, contradictory or infeasible behaviour.

### Physical and social interaction
- Understand objects through their properties, affordances, constraints and observed consequences.
- Interact with the world through a general extensible action system; actions must produce real, testable and persistent effects.
- Learn practical skills through observation, experimentation, practice and feedback.
- Develop social understanding: recognise individuals, remember relationships and conversations, learn names, ask questions and initiate interactions.
- Use one shared knowledge and reasoning system for physical action and communication.
- Communicate honestly about what he knows, believes, wants, remembers and does not understand.

### Conversation and expression
- Understand meaning and conversational context rather than relying only on keyword matching.
- Maintain coherent topics, follow-ups and pending questions.
- Ask questions from genuine curiosity and use answers to update memory.
- Explain experiences and simple reasoning grounded in what actually happened.
- Acknowledge misunderstandings and uncertainty.
- Keep dialogue consistent with his developmental stage and evolving personality.

## Future intelligence and technology research
The project may draw on open-source research and reusable components, subject to licence, maturity, Android compatibility, offline operation, maintenance and performance testing:
- Soar-inspired cognitive cycles, working memory, episodic/semantic memory and learning.
- OpenCog Hyperon / MeTTa-inspired structured knowledge and reasoning.
- MicroPsi-inspired motivation, attention and internal drives.
- GOAP-inspired goal selection, planning and replanning.
- Cognee or mnem-inspired knowledge organisation and memory retrieval.
- LimboAI for optional behaviour organisation and debugging where it does not compete with the central cognitive system.
- llama.cpp or another local model runtime only as an optional future language/reasoning aid after device feasibility is demonstrated.

No named project is a mandatory dependency merely because it appears here. Prefer lightweight, modular, offline-compatible implementations and reuse proven software where it genuinely fits.

## Long-term advanced capabilities to preserve for future generations
- Richer relational knowledge graphs and more expressive symbolic reasoning.
- Deeper causal reasoning, counterfactual thinking, abstraction and transfer learning.
- More sophisticated episodic, semantic and procedural memory consolidation and retrieval.
- Curiosity-driven research agendas, self-generated questions and deliberate experimentation.
- Learning new skills from demonstration, observation and practice.
- More advanced social cognition, theory-of-mind-like perspective taking and relationship development, introduced carefully and tested.
- A richer self-model, metacognition, confidence calibration and reflection on previous decisions.
- Adaptive planning over longer horizons with risk, resource and uncertainty management.
- Optional small local language models or multimodal models, only if measured hardware, thermal, battery and memory budgets permit.
- Additional senses, abilities and interaction modalities without redesigning the central brain.
- Long-term emergence of independent workers, cooperation, leadership, village management and civilisation.

## Simulation and hardware constraints
- Godot 4.8 with Compatibility renderer.
- Target Android device: Sony Xperia L3, Android 8.1/API 27, 3 GB RAM.
- ARMv7 and ARM64 support; offline-first operation.
- Keep cognition modular and engine-independent where practical, with bounded processing and low memory/CPU use.
- Preserve persistent world state and safe save migrations.
- More capable hardware or optional development tools may be used for research, but Frank's core simulation must remain functional on the target device.

## Development philosophy
- Design for the intended long-term capability, then implement the smallest compatible foundation progressively.
- Prefer evidence-backed learning and real world effects over scripted claims.
- Reuse open-source software where technically and legally suitable; verify licences and compatibility before integration.
- Preserve working generations and avoid regressions.
- Record future requirements here when they are too large or risky for a current sprint.
- Do not claim human-level intelligence, consciousness or sentience as an engineering outcome.
