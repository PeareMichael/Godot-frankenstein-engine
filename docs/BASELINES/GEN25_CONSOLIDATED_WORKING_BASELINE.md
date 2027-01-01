# Gen 25 — Consolidated Working Baseline

**Status:** Accepted forward development baseline, explicitly promoted by the project owner on 2027-01-01. Full Godot 4.8 regression evidence is recorded below; physical-device acceptance remains a separate, unclaimed gate.  
**Repository:** `PeareMichael/Godot-frankenstein-engine`  
**Consolidation branch:** `feature/gen25-consolidated-working-baseline`  
**Source integration:** Gen25 PR #30 head `ff496d5efd07fbf77c02963c9a3ff8493e6b493d`, which descends from Gen24 PR #29 and Gen23 PR #28.  
**Accepted baseline:** Gen25 consolidated working foundation. This owner decision promotes Gen25 as the forward development baseline; it does not authorise merging any open pull request, production signing, release, publication, deployment or owner-device installation.

## Purpose

Use Gen25 as the single forward working foundation by carrying forward the cumulative implementation from Gen23 (natural-world graphics), Gen24 (mobile rendering hardening) and Gen25 (Frank's conversation/intelligence repair). The goal is a coherent, testable project state rather than three disconnected generation branches.

The Gen25 branch already descends from Gen24, which descends from Gen23. The consolidation therefore preserves the full change history and combines their resulting code; it does not cherry-pick partial implementations or discard earlier work.

## Included foundations

### Natural world and graphics — carried forward from Gen23

- Seeded FastNoiseLite / NoiseTexture2D terrain surface variation.
- Deterministic ground cover batched through MultiMesh (520 instances in the recorded CI observation).
- Tree canopy crowns batched while trunks remain individually addressable.
- Decorative foliage remains presentation-only: no per-instance physics, collision, interaction or persistent simulation state.
- Optional decoration is deferred until after the playable core is available.
- GL Compatibility remains the mobile renderer.

### Mobile quality and performance — carried forward from Gen24

- Non-interactive decorative trunks, bushes, rocks and ground plants have individual real-time shadow casting disabled.
- Decorative geometry is tagged for diagnostics and regression checks.
- Interactive terrain/resources, collision, stable identities and persistence remain separate from presentation batching.
- CI evidence is not a substitute for owner-device FPS, memory, thermal or visual testing.

### Frank's intelligence and conversation — carried forward from Gen25

- Deterministic offline language normalisation, intent/topic extraction, paraphrase handling, follow-up resolution and compound-question decomposition.
- Relevance-ranked retrieval across grounded knowledge, experiences, working memory, dialogue history and causal learning.
- Provenance-labelled evidence and uncertainty handling.
- Real resident message-path integration, with evidence retrieval ahead of broad keyword fallbacks.
- Bounded, query-relevant, read-only context for optional local inference.
- Conservative optional model-response grounding. This is a lexical safety gate, not proof of semantic truth.
- Persistent player identity/personality continuity and save/reload regression checks.

## System boundaries and invariants

1. **Simulation authority:** AI may select or propose actions; authoritative world/survival systems validate feasibility and perform them.
2. **Presentation isolation:** decorative graphics must not become gameplay objects, collision, inventory, or saved world state.
3. **World start:** fresh starts remain natural-resource-only. No house, shelter, camp, settlement, campfire, bedroll, storage, starter tools or supplies.
4. **Persistence:** preserve Frank's identity, personality, experiences, cognitive state, world changes and backward-compatible saves.
5. **Offline operation:** deterministic core behaviour must work without cloud access or a mandatory large model.
6. **Mobile discipline:** bounded context and memory, conservative rendering cost, GL Compatibility, and both Android ARM ABIs.
7. **Truthfulness:** do not claim human-level intelligence, verified local model inference, physical-device performance or owner acceptance without direct evidence.
8. **Baseline control:** Gen25 is the accepted forward baseline from 2027-01-01. Physical-device review remains separate.

## Current Android build identity

- Application ID: `com.pearemichael.godotfrankensteinengine`.
- Version name: `0.25.0`.
- Version code: `26`.
- Minimum SDK: `24`; target SDK: `35`.
- ABIs: `armeabi-v7a`, `arm64-v8a`.
- APK must be freshly exported from this consolidated branch and independently checked for signature, package/version metadata, both ABI libraries, embedded model integrity and artifact upload.
- Debug signing is for testing only. Preserve the existing production signing identity; do not create or substitute a production key.

## Verification state at consolidation start

| Area | Evidence | Status |
|---|---|---|
| Gen23 graphics foundation | Gen23 regression and full inherited suite passed on PR #28 | CI verified |
| Gen24 mobile decoration policy | Gen24 full Godot regression and APK packaging passed on PR #29 | CI verified |
| Gen25 language/retrieval | Full inherited Godot 4.8 regression passed on consolidated head `4dda50a71d7658de73037f31fd3d4262a9fa43f3`, workflow `53212404640` | Passed on exact current head |
| Android Gen25 APK | Previous packaging workflow corrected stale Gen24 artifact paths; fresh run was in progress | Not yet accepted as delivered |
| Physical device | No current consolidated-branch installation/visual/performance/thermal acceptance | Pending |

Relevant earlier CI evidence:
- Gen23 validation: PR #28 and workflow runs `53206768313`, `53206762888`.
- Gen23 APK: workflow `53206603607`, artifact `18428981000` (historical, not the Gen25 deliverable).
- Gen24 validation: workflow `53207533751`.
- Gen24 APK: workflow `53207528161` (historical, not the Gen25 deliverable).
- The consolidated-head Godot regression is now green. The exact-head Android build remains in progress; only its successful verification and upload will close that gate.

## Consolidation hardening actions

- Bring the Gen25 consolidation branch into the push-trigger list for the full Godot validation workflow.
- Replace the stale early-prototype README with the actual project state and a link to this baseline.
- Run the complete inherited suite and a fresh Gen25 Android APK build from this branch.
- Fix any reproducible failures before calling this a verified working baseline.
- Keep the integration PR draft/open and do not merge or promote it.

## Known limitations / open gates

- Owner-device visual review of terrain, foliage, tree silhouettes and Frank's avatar.
- Real-device frame rate, memory use, thermal behaviour and startup responsiveness.
- Verify Gen25's latest compound-question, follow-up, evidence retrieval and save/reload changes on the consolidated head.
- Verify a fresh Gen25 APK's signature, package metadata, embedded model and artifact upload.
- Optional LiteRT-LM inference is not claimed as demonstrated end-to-end on the Xperia L3.
- Higher-fidelity natural assets, foliage wind, distance-based density/LOD and broader graphics quality remain future work; do not add them at the expense of stability in this consolidation pass.

## Definition of a usable working baseline

This branch can be used as the next development starting point when:
- the full Godot 4.8 inherited regression workflow passes on its exact head commit;
- the fresh Gen25 Android APK is built and independently verified;
- no regression is found in survival, world interaction, persistence, identity, cognition, conversation or resource-only world startup;
- unresolved owner-device gates are clearly labelled rather than assumed passed.

It is the **accepted forward development baseline** by explicit owner decision on 2027-01-01. This does not imply physical-device acceptance or production-release approval.

## Forward development rule

Future generations branch from this consolidated state, preserve its invariants, and add focused changes with regression tests. Avoid reopening Gen23/Gen24 as separate active development lines unless a specific defect requires it. Keep one clear forward integration line.
