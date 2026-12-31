# Godot Frankenstein Engine Development Standard

## Core approach
Build end-state-first, then implement the smallest compatible vertical slice. Keep the architecture extensible without building speculative systems before they are needed.

## Reuse before reinventing
1. Search for established open-source Godot systems before writing a replacement.
2. Check licence compatibility, source provenance, maintenance activity, Godot 4.8 compatibility, platform support and dependency weight.
3. Prefer focused components that can be integrated independently.
4. Pin the upstream revision and preserve required licence notices.
5. Put integrations behind replaceable scenes, scripts or adapters. Keep project-specific changes small and documented.
6. Do not import or copy a dependency until its licence and compatibility have been checked.

## Android-first engineering
- Android is the current product platform and acceptance target. Desktop is a development convenience only, not a release gate.
- Treat Sony Xperia L3 / Android 8.1 (API 27) as the minimum physical-device compatibility target.
- Keep Godot 4.8 and the Compatibility renderer unless measured evidence justifies a change.
- Include both armeabi-v7a and arm64-v8a in the debug APK until the target device ABI is confirmed.
- Prefer touch-first UI, safe touch targets, low-cost assets, bounded physics, modest scene counts and predictable memory use.
- Avoid mandatory native extensions unless their Android ABI, package size and runtime cost are verified.
- Do not claim Android compatibility until an APK has been installed and tested on the physical target.

## Incremental delivery
- Every milestone must produce a runnable, testable Android increment.
- Put the generation identifier at the **start** of every generation-related downloadable filename, including APKs, ZIP archives, source packages and debug/export builds. Examples: `Gen5-Godot-Frankenstein-Engine.apk`, `Gen5-Godot-Frankenstein-Engine-Source.zip`, and `Gen5-Godot-Frankenstein-Engine-Android`. Keep the generation label consistent in export, verification and upload paths.
- Keep the first playable build small; layer AI, navigation, world generation, survival, resources/crafting/building and environment systems progressively.
- Avoid unrelated redesigns or premature content expansion.
- Record acceptance criteria, known limitations and evidence.

## Sprint preparation and execution
Before each sprint:
1. Identify unresolved user decisions, missing information and blockers that could materially interrupt delivery.
2. Resolve or explicitly isolate them before starting implementation.
3. Prepare a dependency-ordered workload that fills the sprint.
4. Include compatible backup work for early completion or blocked tasks.
5. Execute continuously within the approved scope.
6. Report only evidence-backed progress, completed work and blockers.

## Advanced sprint deep-review and APK gate
- This rule applies to every advanced sprint duration, including 20, 30, 60, 70 minutes and other owner-specified durations.
- Reserve the final portion of the sprint for a dedicated deep review. For the current 70-minute Gen 11 sprint, the final 10 minutes are protected for this purpose.
- Inspect the full change set and runtime behaviour for defects, regressions, performance/resource risks, incomplete requirements, compatibility issues, save-data hazards and unsafe assumptions.
- Present an explicit problem/fix checklist. Resolve required fixes and verify them with the directly affected tests plus the relevant regression suite.
- Do not start or build the Android APK until the review is complete, the checklist is resolved, and verification passes. If a critical issue remains, mark the build blocked and report it rather than producing an APK with known critical defects.
- If fixes are completed after the time-boxed sprint, rerun the required validation before starting the APK workflow. The APK workflow may finish after the sprint.
- This review gate supplements the existing sprint workflow and does not change approval boundaries for merge, production signing, release, publication, deployment or installation.

## Verification
- Use Godot 4.8 headless project import, scene smoke tests and Android export-preset checks in GitHub Actions.
- Add structural or behaviour tests for each new vertical slice.
- Separate automated validation from physical-device acceptance.
- Desktop-only manual testing is optional and must not block Android work.
- Never describe an untested behaviour as verified.

## Approval boundaries
Repository files, branches, commits, issues and draft pull requests are allowed within the approved development scope. Do not merge, sign a production build, release, publish, deploy or install without explicit owner approval. Preserve the repository's existing history and avoid destructive changes.

## Pre-sprint preparation gate
Complete this preparation before the sprint clock starts. The purpose is to make the time-boxed implementation achievable, not to consume sprint time with research or avoidable setup.

1. **Confirm the starting point:** identify the accepted baseline, target branch, current commit, open changes, working workflows and known regressions. Preserve the baseline and use a separate feature branch for the new generation.
2. **Resolve decisions and blockers:** identify user decisions, missing requirements, dependencies, permissions, credentials, build prerequisites and platform constraints. Ask only for decisions that materially affect the result; otherwise use safe, reversible defaults and record them.
3. **Reuse-first research:** search for existing free/open-source software, Godot projects, plugins, code, shaders and assets that could be cloned or adapted. Prefer small, focused components over whole-framework imports. Verify the exact upstream source, licence for code and separately licensed assets, attribution obligations, maintenance/activity, Godot version, Compatibility renderer support, Android support, native dependencies and performance cost. Pin the upstream revision and retain licence notices. Do not assume that a free download or a project's code licence also covers its models, textures, audio or other assets.
4. **Pre-stage dependencies:** where permitted, download or clone candidate assets before the sprint, verify archive integrity and licence files, inspect project structure, test-import into a disposable copy of the project, and prepare a small known-good asset subset. Keep primitive/built-in Godot replacements ready. Do not add an unverified dependency to the production project merely to save time.
5. **Write the implementation design:** identify the smallest useful vertical slice, exact files/scenes/systems likely to change, interfaces between systems, integration order, data/configuration needs and how new systems remain replaceable. Prefer reusable systems over one-off hard-coded content, without building speculative frameworks.
6. **Plan collision and gameplay integration:** for generated geometry, decide how visual surfaces, collision, player movement, gravity, physics objects and interaction systems remain consistent. Define a safe fallback that preserves the previous playable behaviour.
7. **Set device budgets:** define conservative initial limits for geometry, materials, draw calls, instance counts, physics bodies, texture sizes, memory and frame rate. Use measurement where available; label estimates as budgets, not verified performance results. Prioritise the minimum physical Android device and renderer.
8. **Prepare validation before implementation:** define concrete acceptance checks for the new feature and regression checks for existing movement, touch controls, menus, physics interactions, save/settings behaviour and Android export. Make automated checks runnable early, not only at the end.
9. **Prepare delivery infrastructure:** verify the Android export preset, SDK/Java/Godot versions, workflow triggers, artifact naming, retention and archive-verification steps. Avoid duplicate push and pull-request builds for the same change. Do not spend the sprint fixing avoidable pipeline configuration.
10. **Prepare a dependency-ordered, time-boxed workload:** allocate the full sprint, identify the critical path, define a minimum acceptable deliverable, and list specific backup tasks for early completion or each likely blocker. Keep optional polish behind the minimum playable build and APK.
11. **Record the preparation checkpoint:** save the scope, baseline/branch, upstream references and licences, planned changes, budgets, acceptance criteria, fallbacks and approval boundaries in the repository before starting execution.

## Standard 30-minute sprint execution
- The default sprint duration is 30 minutes unless the owner explicitly sets another duration.
- The preparation gate above is completed before the 30-minute implementation window begins.
- Work in dependency order and move immediately to the next prepared task when one finishes early. Use the prepared backup tasks rather than leaving time unused.
- Prioritise a working, visibly improved and playable Android increment over optional polish. Protect the previous baseline and all existing accepted gameplay.
- Validate continuously. Test new behaviour and regressions, especially radial gravity, surface collision, touch/swipe controls, visible on-screen controls, settings and interactions where applicable.
- Reserve the final part of the sprint for integration, verification and starting the Android APK workflow. A CI job may finish after the 30-minute coding window; report its actual status and continue waiting for evidence rather than claiming an APK is ready prematurely.
- If a feature threatens baseline stability, Android compatibility or the minimum deliverable, reduce its scope or use its fallback. Do not spend the whole sprint stuck on one blocker.
- Every sprint should aim to produce a new installable Android debug APK and evidence of successful validation. Physical-device acceptance remains separate and must not be claimed until the owner tests the APK.
- Report the delivered changes, commit/branch, test and workflow evidence, APK artifact link, remaining limitations and any owner action required.

## Reusable environmental and procedural systems
For world/environment generations, prefer reusable, independently configurable systems for terrain, placement/scattering, vegetation, rocks, water, lighting and atmosphere. Use deterministic seeds where repeatability is useful. Keep visual generation separate from gameplay physics and collision. Use instancing and low-cost geometry where suitable, and provide simple fallbacks for optional assets or rendering effects. Add only the systems that fit the current generation's minimum playable scope.

## Owner-initiated sprint preparation command
- The owner starts the process with a request such as **"Prepare 30 minutes for Gen 4"**. This names the time limit and the generation/milestone context, but does not necessarily prescribe the exact feature goal.
- First inspect the current repository, accepted baseline, recent work, open changes, known issues and project direction. Apply the complete Pre-sprint preparation gate: research reusable free/open-source code and assets, verify exact licences and compatibility, identify blockers, pre-stage safe dependencies, plan architecture, collision, device budgets, tests, Android delivery and fallbacks.
- Based on that research, recommend the **best achievable improvement or goal for the requested time limit**. Make it concrete, valuable, visible/playable where possible, realistically scoped and compatible with the existing baseline. Explain briefly why it is the strongest choice and what evidence/deliverable the sprint should produce. Do not assume that the generation number itself defines the feature.
- Present the recommendation with a clear **Accept recommended goal** action. Also let the owner choose a different goal by describing the milestone or improvement they want instead. The owner's choice takes priority; if they choose a different goal, apply the same preparation rule to that goal and identify any material consequences before starting.
- Do not begin implementation, create implementation commits or start builds merely because the owner said "Prepare" or accepted the recommendation. Acceptance selects the goal; the owner must separately say **"Start"** or **"Go"** to begin execution.
- If a decision materially affects safety, compatibility, scope or deliverability and cannot be resolved by a safe reversible default, ask the owner before marking preparation complete. Otherwise state the assumptions.
- After the owner accepts a goal or supplies their own, confirm the agreed goal, time limit, baseline/branch, workload, acceptance checks, fallbacks and delivery target. Then wait for the separate start instruction.
- Once started, execute continuously within the agreed time limit and approved scope. Preserve existing gameplay and approval boundaries, validate continuously, start the Android APK workflow in the planned delivery window, and report only evidence-backed progress and results. CI may finish after the implementation window; report its actual state and never claim an APK is ready before the artifact is verified.
