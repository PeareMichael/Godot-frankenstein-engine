# Gen25 — Frank Intelligence & Conversation Repair Sprint

**Status:** Prepared; implementation not started.
**Duration:** 30 minutes / 50 work points.
**Branch:** `feature/gen25-frank-conversation-repair`
**Parent:** Gen24 `feature/gen24-mobile-world-quality` at `fddaff5bca497a1ffa64f0b9ac70e8979f048cc4`.
**Accepted baseline:** Gen16 remains the accepted baseline.
**Android deliverable:** Fresh `Gen25-Godot-Frankenstein-Engine.apk` CI artifact, if the 30-minute sprint can complete the export and verification gates.

## Objective

Make Frank answer ordinary player questions more accurately, relevantly and coherently by repairing the complete message-to-answer path. Prioritise real comprehension and grounded use of Frank's existing world state, memories, teaching, working context and dialogue history. Do not mistake extra scripted keyword branches for general conversation intelligence.

## Evidence motivating the sprint

The inherited Gen22 dialogue path in `scripts/autonomous_resident.gd` uses a long ordered series of exact phrases, substring checks and prefix checks in `_make_contextual_reply()`. Many `why` and `how` questions fall through to a generic clarification. Follow-up handling is a small fixed phrase list in `frank_cognitive_core.gd`. Optional local-model output is gated by a simple word-overlap ratio, which is not a reliable semantic grounding test. Gen22 added valuable memory and reasoning structures, but those structures do not yet provide a robust general question-understanding layer.

## 30-minute work allocation

| Work | Minutes | Points |
|---|---:|---:|
| Trace current UI → resident → context → provider → displayed reply; identify exact failure path | 3 | 5 |
| Implement a compact intent/question parser with normalisation, entity/topic extraction and follow-up resolution; avoid adding brittle one-off phrases | 7 | 12 |
| Build a grounded answer planner that retrieves relevant facts, recent experiences, teaching, current needs/activity and conversation context; rank evidence and expose uncertainty | 7 | 12 |
| Improve response construction for direct answers, concise explanations, multi-part questions and useful clarification when information is missing | 5 | 8 |
| Add focused dialogue regression tests and fix discovered defects | 5 | 8 |
| Run Godot validation; trigger fresh Android APK build, signature/integrity checks and artifact upload; record results | 3 | 5 |
| **Total** | **30** | **50** |

## Required acceptance tests

Test the real player-message entry point, not only isolated helper functions:

- Direct factual questions about Frank, his identity, current activity, needs, inventory and known world.
- Rephrased questions with the same meaning (not only exact scripted wording).
- Open questions and genuine `why` / `how` questions.
- Multi-part questions: answer each supported part and explicitly identify unknown parts.
- Follow-ups such as “why?”, “how did you learn that?” and “tell me more”, correctly tied to the preceding topic.
- Recall of player-taught facts and relevant personal experiences.
- Conversation context retained across several turns and after save/reload.
- Unknown or ambiguous questions produce a relevant clarification or honest uncertainty, not fabricated facts or an unrelated stock reply.
- Stale/cancelled local-model responses cannot overwrite a newer answer; unsupported model claims must not be displayed.

## Engineering approach

- Preserve the Gen17–Gen24 cognitive, survival, world, graphics and mobile foundations.
- Keep deterministic offline behaviour available and reliable.
- Use existing optional local inference only where its runtime is genuinely available; do not claim local LLM inference works unless a real response is demonstrated.
- Prefer a small, testable parser/retrieval/answer pipeline over a large collection of keyword special cases.
- Keep context bounded for the Android target; do not increase model size or require a network service.
- Add tests for semantic paraphrases and conversation sequences, not just implementation-specific helper outputs.

## Protected boundaries

- Gen16 remains the accepted baseline; Gen22–Gen24 remain draft/unmerged.
- This branch is based on the latest Gen24 head and must not merge or rewrite prior branches.
- No merge, production signing, release, publication, deployment or owner-device installation.
- A CI APK is a fresh test artifact, not owner-device acceptance.
- Do not claim human-level general intelligence. Report exactly what the tests demonstrate.
- Preserve the resource-only starting world and all existing gameplay systems.
