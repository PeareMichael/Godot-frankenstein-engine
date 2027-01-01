# Gen22 Advanced Intelligence & Communication Sprint

**Status:** In progress; implementation and CI evidence pending.
**Duration:** 70 minutes, advanced combo sprint.
**Branch:** `feature/gen22-advanced-intelligence-communication`
**Parent:** Gen21 branch `feature/gen21-embodied-intelligence-avatar-rebuild`
**Accepted baseline:** Gen16.
**Android target:** version `0.22.0`, version code `23`, ARM64 and ARMv7.

## Objective

Improve Frank's independent cognitive capability and communication quality. This sprint is brain-only: no avatar redesign, graphics work or unrelated world building. Extend the Gen21 cognitive foundation rather than replacing it.

## Approved time allocation

| Work area | Minutes |
|---|---:|
| Cognitive architecture audit and integration design | 5 |
| Memory, attention and knowledge development | 10 |
| Reasoning, causal learning and generalisation | 10 |
| Planning, problem-solving and independent decisions | 10 |
| Curiosity, experimentation and learning from mistakes | 8 |
| Communication and language intelligence | 15 |
| Continuous intelligence cycle and metacognition | 5 |
| Integration, testing and Android APK delivery | 7 |
| **Total** | **70** |

## Implementation requirements

- Bounded, persistent working memory and attention prioritisation.
- Evidence-weighted causal rules that can be strengthened by repeated support and weakened by contradictory observations.
- Multi-step plans with explicit completion and failure/replanning state.
- Vocabulary learned through teaching and context; unknown words remain unknown.
- Conversation history and topic continuity across save/reload.
- Reflection summaries for known facts, uncertainty, active plans and useful next steps.
- Connect Frank's actual world observations, survival outcomes and player teaching to the cognitive systems.
- Improve dialogue relevance, context retention, grounded discovery sharing, clarification and honest uncertainty.
- Optional local language-model responses remain subordinate to Frank's offline cognitive state and must pass a conservative evidence-overlap check before being shown.
- Preserve Gen21 survival, player-name learning, item transfer, teaching and avatar behavior.

## Verification

Dedicated Gen22 tests cover:
- Attention and working memory.
- Repeated causal evidence and contradictory evidence.
- Multi-step plan progress and replanning after failure.
- Vocabulary acquisition and unknown-word handling.
- Reflection, conversation history and persistence.
- Gen21 decision-selection compatibility.
- Frank's live communication path: taught concepts, unknown concepts, player-name recall and experience-grounded discovery sharing.

Full Godot 4.8 validation must also retain all earlier Gen16–Gen21 regression checks. A fresh Android APK is required; a successful export, signature check, version metadata check, ABI/model integrity check and uploaded artifact are delivery evidence. CI does not replace owner-device acceptance.

## Guardrails

- Gen16 remains the accepted baseline.
- Gen20 and Gen21 remain open/unmerged.
- Gen22 is a separate draft PR based on the Gen21 branch.
- No merge, production signing, release, publication, deployment or owner-device installation.
- Intelligence claims must remain evidence-based; this is a bounded learning architecture, not a claim of human-level general intelligence.
