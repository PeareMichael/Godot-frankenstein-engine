# Gen 11 — FRANKENSTEIN: Offline Humanistic World AI (60-minute sprint)

## Status
**Prepared only. Not started.** The owner must separately say "Start" or "Go" before implementation.

## Owner intent
Create FRANKENSTEIN, the first named, persistent, autonomous AI resident of the world. He must be part of the game, have his name visibly displayed above his head, perceive the world, remember experiences, have internal needs and goals, make decisions, act through the same world systems as the player, and operate without internet access. Assemble from free/open-source software where it is useful; do not add dependencies merely for their names or claims.

"Humanistic" means coherent observable behaviour: continuity of identity, needs, preferences, memory, curiosity, social awareness, contextual decisions, believable movement and responsive communication. It does not mean claiming consciousness, sentience or human-level general intelligence.

## Starting point, dependencies and protection
- Repository: `PeareMichael/Godot-frankenstein-engine`.
- Gen 11 branch: `feature/gen11-frankenstein-offline-ai`.
- Branch created from `feature/gen10-first-ai-survival-resources`.
- Gen 10 is currently prepared-only; its gameplay implementation is not present yet. Therefore Gen 11 is explicitly dependent on the Gen 10 implementation being completed and integrated before the full sprint can be executed. Do not silently invent missing resource, actor or interaction APIs. During execution, verify the actual Gen 10 branch head and adapt to its real interfaces.
- Gen 9 PR #10 remains open/unmerged; Gen 8 and Gen 9 acceptance are not promoted.
- Preserve Godot 4.8, GDScript-first project, Compatibility renderer, touch controls, existing player/world systems and Android export.
- Minimum target remains Sony Xperia L3, Android 8.1 / API 27, 3 GB RAM, MediaTek MT6762 / Cortex-A53-class CPU, 32 GB storage. These are hard constraints, not an assumption that a large language model will run well.
- Fully offline at runtime: no API key, cloud inference, hosted model, remote memory, network dependency or required account. Internet may be used during development to fetch approved pinned dependencies/models, but runtime must work in airplane mode.
- Keep both Android ABIs currently configured until the actual device ABI is verified. Any native library must have matching API-27-compatible binaries for each shipped ABI or be optional and disabled safely.

## Device and research findings
- Sony's official Xperia L3 specifications list 3 GB RAM, 32 GB eMMC and Android Oreo; CPU is MediaTek MT6762. This is a constrained device for local generative inference, especially alongside a 3D game.
- Godot 4.8's current recommended mobile specifications are newer than this target; the project must continue using the existing Compatibility renderer and low-cost scene budget, and performance must be measured on the real device.
- llama.cpp documents Android integration and GGUF local inference, but its current example build instructions show Android API 28 and arm64-v8a. That is not evidence of compatibility with this project's API 27 / armeabi-v7a target. Do not add it as a mandatory runtime dependency until both ABI/API compatibility and memory/thermal performance are demonstrated.
- sherpa-onnx advertises offline speech recognition and synthesis on Android and ARM32/ARM64. However, shipping speech also requires compatible native binaries, a suitable model, integration, permissions, storage and measured resource budgets. Treat voice as an optional later layer, not a mandatory dependency in this 60-minute sprint.
- No third-party model, voice, character asset or library is approved merely because it is free to download. Verify code licence, model licence, asset/voice licence, attribution, model redistribution terms, upstream revision, Android ABI/API support and package size separately.
- Sources consulted:
  - Sony Xperia L3 official specifications: https://www.sony.co.uk/electronics/support/mobile-phones-tablets-mobile-phones/xperia-l3/specifications
  - Godot 4.8 system requirements: https://docs.godotengine.org/en/4.8/about/system_requirements.html
  - llama.cpp Android guide: https://github.com/ggml-org/llama.cpp/blob/master/docs/android.md
  - sherpa-onnx project: https://github.com/k2-fsa/sherpa-onnx
  - Godot Android plugin / native integration documentation: https://docs.godotengine.org/en/stable/tutorials/platform/android/android_plugin.html


## Initial senses and player communication (owner-confirmed)
FRANKENSTEIN begins with exactly three sensory/communication channels:
1. **Sight** — structured visual-world perception through Godot world data and bounded visibility/physics queries. He identifies nearby objects, resources, actors, locations and relevant changes. This is not camera-image neural vision.
2. **Speech** — his output channel. His words appear in an in-world speech bubble associated with his character, positioned/readable above or near his head. The bubble must wrap text, remain readable on the target screen, avoid excessive screen occupation and disappear or update predictably.
3. **Hearing (text-based initially)** — his input channel. Text submitted by the player through the HUD chat interface is treated as heard language. The initial implementation does not require microphone access, audio capture or speech recognition.
The architecture must keep sensory channels modular so actual audio hearing and the two remaining human senses can be added later without replacing the cognitive core. Do not add microphone/audio native dependencies in this sprint.

**Player communication UI:** add a touch-friendly Chat option to the existing player HUD. Opening it presents a compact conversation panel with message history, a text-entry field and a send action; closing it returns to gameplay without losing the conversation. Sent player text is delivered to FRANKENSTEIN's text-hearing/input adapter. His context-grounded reply is shown in his world speech bubble and, where useful, mirrored in the chat history. Chat must not steal movement controls when closed, and touch targets must suit the Xperia L3 screen.

**Conversation behaviour:** responses use identity/persona, current observations, needs and bounded memories. He should distinguish what he has actually observed, what the player told him, what he remembers and what he does not know. Support greetings, questions about his current activity, comments about known surroundings, recall of shared events and simple follow-up exchanges. No claim of literal audio hearing in this first version.

## Architecture decision: build a real offline cognitive agent first
Use a small, modular, deterministic cognitive architecture as the always-available brain. This is the reliable path for the target phone and gives FRANKENSTEIN meaningful agency even when no generative model is available.

Keep these replaceable modules separate:
1. **Identity & persona** — persistent name FRANKENSTEIN, stable traits, likes/dislikes, temperament and interaction style.
2. **Perception** — periodic low-cost world observations: nearby actors/resources/interactables, line-of-sight checks where useful, distance, availability, time, environmental state and outcomes. Use Godot physics queries / existing world observation interfaces; do not scan every node every frame.
3. **World model** — a compact local representation of known places, resources, actors, affordances, dangers and confidence/last-seen timestamps. Distinguish directly observed facts from remembered or inferred facts.
4. **Needs & affect** — hunger, thirst only if the world supports water, rest/energy, safety, curiosity and social connection. Needs change over simulated time and influence priorities. Avoid fake needs with no available action.
5. **Memory** — short-term working memory plus bounded episodic records (what happened, where, who was involved, outcome and time) and durable preferences/known facts. Persist using Godot save data with versioned schema, bounded size and safe fallback on corrupt/missing save.
6. **Decision & planning** — score candidate goals by need urgency, distance, safety, expected reward, novelty and personal preference; create a short action plan, re-evaluate when blocked or world state changes. Avoid random behaviour loops.
7. **Action/execution** — use the same player/AI resource, interactable and inventory contracts for gathering, eating, fishing, resting and other supported world actions. AI must not bypass costs or magically create items.
8. **Social interaction** — recognise the player as an actor, remember a small set of interaction facts, respond to nearby presence or direct interaction, and use context-aware authored response templates in the first slice.
9. **Presentation** — visible nameplate "FRANKENSTEIN", state/need indicator available for debug, readable animation/movement, and a clear response indicator when the player interacts.

A small utility-based goal selector plus finite action/state machine is the first planner. It should be more flexible than a hard-coded hunger script, but small enough to run on the phone. Keep interfaces ready for a future local language model to propose dialogue or high-level plans, while the authoritative world-state validator still approves every action.

## What "perception" means in this sprint
- Nearby object/actor detection using bounded Area3D / physics queries at a modest interval.
- Visibility and reachability checks before committing to an interaction.
- Read semantic affordances from shared interactable/resource interfaces: edible, harvestable, usable, safe, owned/available and interaction range.
- Remember observations and their age; forget or lower confidence in stale dynamic facts.
- No camera-image neural vision in this sprint. The game already has structured world data, which is more reliable and dramatically cheaper on this phone. A future visual perception model can be added behind the perception adapter.

## 60-minute implementation schedule
The sprint clock starts only after Gen 10 has been implemented sufficiently and the owner says Start.

### 00–05 — Integration audit and baseline
- Inspect actual Gen 10 implementation and determine exact actor, inventory, interactable, resource, save and scene interfaces.
- Confirm clean import and existing gameplay tests.
- Record baseline frame-time / memory metrics where CI or target device measurement exists.
- If Gen 10 is absent or its branch is not integrated, stop implementation and report the dependency blocker; do not build a duplicate world API.

### 05–12 — FRANKENSTEIN identity and presentation
- Create a dedicated AI actor/controller scene using the existing humanoid visual and compatible movement controller.
- Add a stable two-line nameplate above his head, oriented toward the camera, distance-scaled/clamped for readability and not occluding the character. The first/top line displays the full name exactly **"FRANKENSTEIN"**; the second line directly underneath displays the nickname exactly **"Frank"**. Keep the full name and nickname visually distinct and in that order.
- Give him a stable unique actor ID and versioned persona configuration.
- Ensure he is a world resident and does not inherit player camera, player input or touch HUD.

### 12–22 — Perception and world model
- Implement a bounded perception service that samples nearby actors, resources and interactables on a timer.
- Convert observed world entities into compact semantic facts, with distance, visibility, availability and observation time.
- Maintain a small known-world map and stale-fact decay.
- Use existing Gen 10 shared interaction/resource interfaces; add adapters only where a real gap exists.
- Add debug view/log for current observations and confidence.

### 22–32 — Needs, personality and memory
- Add supported needs (hunger, rest/energy, curiosity, social connection; thirst only if a real water action exists).
- Give FRANKENSTEIN stable traits that affect goal scores (curiosity, caution, sociability, persistence), with bounded values rather than arbitrary dialogue-only labels.
- Record episodic events: discovered resource, collected/consumed item, failed attempt, player interaction, new location and goal completion.
- Persist persona, needs, preferences and bounded memory using a versioned save file; handle new game, missing/corrupt save and schema migration safely.
- Avoid saving every frame; batch or checkpoint at safe intervals/events.

### 32–43 — Goal selection and autonomous action
- Score candidate goals based on urgency, personality, distance, safety, freshness and expected outcome.
- Build short plans from actions the world actually supports: seek fruit, collect/eat food, rest, explore a nearby unknown location, approach/acknowledge player, or resume a previous goal.
- Execute through shared interaction APIs and actor inventory. Verify preconditions, range and outcome; never assume success.
- Add interruption, failure recovery, target loss and cooldown handling so he does not oscillate or repeatedly attempt impossible actions.
- Ensure he can continue acting without player prompts and without internet.

### 43–52 — Speech output, text hearing and player chat
- Implement FRANKENSTEIN's speech-output adapter and an in-world speech bubble attached to his character. Ensure readable wrapping, sensible duration/update behaviour, camera-facing presentation and conservative screen-space size.
- Add a touch-friendly Chat entry on the existing player HUD; create a compact panel with conversation history, text input, send and close actions.
- Route player-submitted text through a text-hearing/input adapter into the same conversation/intent layer used by future audio hearing. No microphone or audio recognition is required now.
- Generate replies from persona, current observations, needs and recent memory; clearly distinguish player-provided information from direct sight observations and remembered facts.
- Mirror relevant replies into chat history while keeping the speech bubble as his visible in-world speech.
- Keep the dialogue engine local and deterministic/context-grounded. An optional language-model provider interface may be retained, but no model or network service is required.

### 52–57 — Verification and regression
- Automated tests: both nameplate lines display the exact text and order (FRANKENSTEIN above Frank), with camera-facing behaviour; no player input/camera/HUD leakage; sight observations include nearby visible resources but exclude distant/occluded targets; stale facts decay; need values evolve; goal scoring changes with need/personality; action uses shared interaction contract; failed action recovers; episodic memory persists/reloads; text input reaches the text-hearing adapter; HUD chat opens/closes and sends messages; replies appear in the speech bubble and chat history; bubble wrapping/lifetime works; dialogue distinguishes observed, remembered and player-told facts; network-disabled operation has no missing-service errors.
- Re-run Gen 10 survival/resource tests and Gen 7–9 movement, touch, camera, collision, fishing/cooking and prop regressions.
- Check bounded memory growth, bounded observation frequency and no expensive per-frame full-world scans.

### 57–60 — Android delivery
- Run Godot 4.8 import/headless validation and Android export-preset checks.
- Start Android debug APK workflow with filename `Gen11-Godot-Frankenstein-Engine.apk` and artifact name beginning `Gen11-`.
- Verify APK archive and artifact upload. CI may complete after the 60-minute implementation window; report actual status.
- Physical Xperia L3 installation, offline airplane-mode test, frame rate, memory, thermal behaviour, nameplate readability and AI behaviour remain owner acceptance.
- No merge, production signing, release, publication, deployment or installation without separate explicit approval.

## Device budgets and hard constraints
- Design for 3 GB total device RAM shared with Android and the game. No assumed large resident LLM.
- Cognitive update/perception on timers; no heavy per-frame AI loops.
- One AI actor initially; bounded perception radius, bounded memory records and small save file.
- No mandatory native extension, Vulkan, NPU or API-28+ feature.
- Preserve Godot Compatibility renderer and current FPS cap.
- Model inference, if later proven feasible, must be optional, unloadable, quantized, small-context, background/budgeted and disabled automatically under memory/thermal pressure. The symbolic cognitive core remains fully functional without it.
- No mandatory camera vision or voice model in Gen 11.
- All runtime functionality must continue in airplane mode.

## Acceptance definition
Gen 11 is complete only when:
1. FRANKENSTEIN appears in the world with a two-line nameplate above his head: **FRANKENSTEIN** on the first line and **Frank** directly underneath.
2. He independently perceives nearby world facts and distinguishes stale/unknown information.
3. His supported needs and stable personality traits influence his decisions.
4. He selects and performs at least two different useful goals autonomously using real world interactions.
5. He remembers relevant past events across save/load.
6. He can acknowledge/interact with the player using context-grounded responses; his speech appears in an in-world bubble and the player can message him through the HUD chat option (text-based hearing).
7. His initial three channels work: sight, speech output and text-based hearing/input. The sensory architecture permits future expansion to audio hearing and the other two senses.
8. He continues operating with networking disabled.
9. Existing player gameplay and Gen 10 systems remain intact.
10. Godot validation passes and a correctly named Gen 11 Android APK is built and uploaded.
11. Device performance and offline operation are clearly labelled as automated or physically tested; no unverified claim of Xperia L3 compatibility.

## Priority and fallback order
1. Must deliver: named AI actor, offline perception/world model, needs/personality, autonomous goal selection/action through real interfaces, persistent memory, context-grounded text interaction through the HUD chat, with speech-bubble output and text-based hearing input.
2. If time is tight: keep one perception radius, three needs, three personality traits, a small bounded episodic memory and two autonomous goals. Preserve save/load and regression tests.
3. Optional only: LLM dialogue provider, speech input/output, image-based vision, advanced pathfinding, multi-agent society and model training.
4. Never sacrifice API-27 compatibility, offline operation, save safety, existing gameplay or a runnable Android build to squeeze in an unverified model.
5. If Gen 10 is not implemented, the sprint is blocked at the integration audit. Do not duplicate Gen 10 work or claim a completed Frankenstein agent.

## Approval boundaries
- This document and the isolated Gen 11 preparation branch are planning only.
- No Gen 11 implementation until the owner separately says Start/Go and Gen 10's required interfaces are present.
- No merge, production signing, release, publication, deployment or installation without separate explicit approval.
- Gen 8 and Gen 9 acceptance/baselines remain unchanged.
