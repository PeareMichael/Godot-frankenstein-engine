# Gen25 — Frank's Autonomous Intelligence Foundation
**Advanced combo sprint: conversation repair + grounded intelligence architecture**

**Status:** Core implementation and full Godot regression validation passed; fresh Android APK packaging is in progress.
**Duration:** 70 minutes.
**Target workload:** 120 evidence-backed work points (planning target, not completed progress).
**Branch:** `feature/gen25-frank-conversation-repair`
**Pull request:** #30 (draft, open, unmerged).
**Parent:** Gen24 `feature/gen24-mobile-world-quality` at `fddaff5bca497a1ffa64f0b9ac70e8979f048cc4`.
**Accepted baseline:** Gen16 remains the accepted baseline.
**Android deliverable:** A fresh Gen25 Android APK/CI artifact, if export, install-package integrity and artifact-upload gates complete. An older APK does not count.

## Mission
Build the first practical slice of **Frank's Autonomous Intelligence Foundation**. Improve how Frank understands and answers the player, and establish a clean, extensible architecture for grounded reasoning, memory retrieval, learning, curiosity and autonomous decision-making.

This is a foundation sprint, not a claim to deliver human-level intelligence or every long-term capability in 70 minutes. Prefer a small working vertical slice with tests over broad but empty scaffolding.

## Required intelligence principles
1. **Continuous identity:** preserve Frank's identity, personality state, preferences and accumulated experiences across sessions and future updates. Do not reset or silently discard them.
2. **Real understanding:** resolve intent, topic, entities, references, paraphrases and multi-turn context rather than relying on exact phrases.
3. **Evidence-grounded reasoning:** distinguish direct observation, stored memory, player-taught information, inference and unknowns. Keep provenance and confidence visible internally.
4. **Memory with purpose:** separate recent conversation context from durable experiences/knowledge; retrieve relevant memories instead of dumping all history into prompts.
5. **Causal learning:** support hypotheses, expected outcomes, observed outcomes and belief revision where existing systems allow. Do not invent successful experiments.
6. **Curiosity:** represent unanswered questions or useful unknowns as candidates for future investigation. Do not let curiosity bypass survival priorities or physical constraints.
7. **Goals and planning:** make plans from actual needs, abilities, knowledge and available resources. Break goals into achievable steps and re-evaluate when conditions change.
8. **Personality and social continuity:** keep preferences, relationship impressions and conversational style consistent and experience-shaped, not random or reset each turn.
9. **Truthfulness:** Frank must not claim to have seen, done, learned or obtained something without supporting evidence. Admit uncertainty and correct outdated beliefs.
10. **Action authority boundary:** intelligence may propose actions; the authoritative simulation validates feasibility and executes them. No fabricated inventory, teleported resources or direct bypass of survival/world rules.
11. **Progressive development:** early Frank remains limited; capabilities grow through actual experience and teaching. Do not simply inject advanced knowledge into his starting state.
12. **Android practicality:** bounded memory/context, deterministic offline fallback, asynchronous optional inference, no mandatory internet or large model. Architecture remains model-independent.

## 70-minute work allocation — 120 target points

| Work package | Minutes | Points |
|---|---:|---:|
| A. Inspect current Gen24/Gen25 branch, trace message-to-action architecture and identify safe extension points | 6 | 10 |
| B. Repair language understanding: normalisation, intent/topic/entity extraction, references, paraphrases and follow-up resolution | 10 | 17 |
| C. Build evidence retrieval and grounded answer planning across current world state, needs, inventory, taught facts, experiences and dialogue context; track provenance/uncertainty | 10 | 17 |
| D. Establish intelligence pipeline boundaries: understand → retrieve → reason/plan → communicate/propose action → validate through simulation; add typed interfaces or minimal modular components | 10 | 17 |
| E. Improve memory continuity: working conversation context vs durable knowledge/experience; relevance ranking, bounded retrieval and safe persistence/migration checks | 9 | 15 |
| F. Add a practical reasoning/learning slice: represent a hypothesis or plan, compare expected and observed outcomes where supported, and revise rather than fabricate conclusions | 8 | 14 |
| G. Add curiosity/personality/goal foundations only where they can be made persistent, grounded and behaviourally safe; do not add decorative fake autonomy | 8 | 14 |
| H. Regression suite, Godot validation, fresh Android APK build, integrity/artifact checks and evidence report | 9 | 16 |
| **Total** | **70** | **120** |

## Implementation priority and fallback
- First deliver the complete player-message → understanding → evidence retrieval → grounded answer path.
- Then add the smallest reusable interfaces needed for reasoning, memory and goal/curiosity extensions.
- Reuse existing Gen22–Gen24 cognition, causal learning, memory, dialogue and world systems where sound; do not duplicate them.
- If an advanced capability cannot be completed and tested in this sprint, document its interface/design and mark it as not implemented. Do not count a placeholder as a working feature.
- Keep changes modular and backward-compatible with existing saves. Add versioned migration only if a persisted schema actually changes.
- Do not make optional local LLM availability a prerequisite. Never claim model inference or semantic understanding beyond what tests demonstrate.

## Acceptance and regression checks
Exercise the real player-facing entry point and, where applicable, the real simulation action boundary:
- Direct questions, paraphrases, why/how questions, multi-part questions and topic-linked follow-ups.
- Questions about current activity, needs, inventory, world observations, taught facts and remembered experiences.
- Distinguish what Frank observed, remembers, was told, inferred and does not know.
- Clarify ambiguity; admit uncertainty; do not fabricate events, knowledge or resources.
- Multi-turn topic continuity and save/reload continuity.
- Stable identity/personality state across save/reload; no accidental reset on load or migration.
- Relevant memory retrieval without unbounded context growth.
- If hypothesis/plan logic is added: expected vs observed outcome, failed attempt retention and belief/plan revision.
- If curiosity/goals are added: candidates must be grounded in known unknowns/needs, subordinate to survival and pass simulation feasibility checks.
- Proposed actions are rejected when Frank lacks the ability, access, resources or physical opportunity.
- Stale/cancelled async replies cannot overwrite newer dialogue.
- Run existing project tests plus new focused regressions; record exact commands/results and any skipped checks.

## Protected project requirements
- Preserve existing survival, cognition, world interaction, resource-only fresh starting world, graphics and mobile foundations from Gen17–Gen24.
- Do not introduce a starter house, shelter, camp or settlement.
- No mandatory cloud service or large local model.
- Keep Android memory/performance bounded; do not regress startup or frame performance knowingly.
- Preserve save data and the accepted Gen16 baseline.

## Deliverables and reporting
1. Committed source changes on the existing Gen25 feature branch.
2. Updated tests and exact validation evidence.
3. Fresh Gen25 Android APK artifact if CI/export gates pass; clearly state if not produced and why.
4. Short completion report: implemented vs deferred, test outcomes, APK link/status, known risks and next best step.
5. Update the weighted progress score from actual evidence only; do not award points for plans or placeholders.

## Approval boundaries
- PR #30 remains draft and unmerged.
- No merge, production signing, release, publication, deployment or owner-device installation.
- CI/test APK generation and artifact upload are permitted within the sprint plan; owner-device installation still requires explicit approval.
- Gen16 remains the accepted baseline unless the user explicitly promotes a newer baseline.


## Implementation evidence — current sprint

### Implemented on the Gen25 feature branch
- Added `scripts/frank_language_understanding.gd`: deterministic offline normalisation, question-intent classification, topic extraction, short follow-up resolution and compound-question decomposition.
- Integrated the understanding layer into the real resident message path. Compound questions are answered as separate clauses, and follow-up topic continuity is retained.
- Added relevance-ranked evidence retrieval in `frank_cognitive_core.gd` across grounded knowledge, personal experiences, working memory, dialogue history and learned causal relations. Returned records retain source, confidence, status, relevance and evidence type.
- Connected topic questions to retrieved evidence before broad keyword handlers, preventing words such as “water” from accidentally forcing an unrelated hydration answer.
- Extended optional local-model context with query-relevant evidence while keeping the packet bounded and read-only.
- Tightened optional model response acceptance: the player's prompt is not itself treated as evidence; unsupported responses are rejected unless their content is conservatively supported by retrieved context. This is a lexical safety gate, not a semantic truth proof.
- Preserved the existing persistent identity/personality data model and added save/reload checks for player identity and personality traits.
- Added Gen25 tests for paraphrases, intent, why/how, compound questions, follow-ups, evidence provenance, causal/working/dialogue memory retrieval, bounded provider context, optional response rejection and resident save/reload continuity.

### Validation evidence
- Godot 4.8 validation passed on commit `3287448f7b134e0006cb206ca1281d312716454e` (workflow run `53211360875`), including all existing Gen16–Gen24 regression steps and the Gen25 test as it stood at that commit.
- A separate earlier run passed the real conversation path after fixing the broad-keyword priority defect (commit `b963769bf1fb7a781b279d7b65d0f01964e6bf96`, run `53211143575`).
- Latest full Godot 4.8 validation passed on commit `ff496d5efd07fbf77c02963c9a3ff8493e6b493d` (workflow run `53212141610`). All existing Gen16–Gen24 checks and the complete Gen25 test passed, including compound-question response construction, working/dialogue memory retrieval and conservative model grounding.
- Updated the shared smoke test to expect Gen25 Android metadata (version code 26, version name 0.25.0 and the Gen25 APK output path).

### Android packaging evidence
- The first Gen25 packaging attempt completed Godot's export stage but failed the workflow because two artifact-verification paths still referenced the Gen24 APK filename.
- Corrected all stale Gen24 artifact paths in `.github/workflows/gen25-android-apk.yml` and updated `export_presets.cfg` to version code 26, version name 0.25.0 and the Gen25 output path.
- Fresh Gen25 Android build run `53211949130` is in progress from commit `2b90921765337f547b3b3e16db2b2e41edcdf686`; Gradle plugin AAR built successfully and Godot Android export-template download is underway. It is not yet a verified deliverable; report the artifact only after export, signature/content verification and upload all pass.

### Still not claimed
- No claim of human-level or general intelligence.
- No claim that optional local LLM inference has been demonstrated end-to-end.
- Curiosity, long-term autonomous goal formation and sleep/reflection consolidation remain partly dependent on existing Gen17–Gen24 foundations; further behavioural expansion is deferred unless directly implemented and tested in this sprint.
- No merge, production signing, release, publication, deployment or owner-device installation.
