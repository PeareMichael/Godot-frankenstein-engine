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

## Verification
- Use Godot 4.8 headless project import, scene smoke tests and Android export-preset checks in GitHub Actions.
- Add structural or behaviour tests for each new vertical slice.
- Separate automated validation from physical-device acceptance.
- Desktop-only manual testing is optional and must not block Android work.
- Never describe an untested behaviour as verified.

## Approval boundaries
Repository files, branches, commits, issues and draft pull requests are allowed within the approved development scope. Do not merge, sign a production build, release, publish, deploy or install without explicit owner approval. Preserve the repository's existing history and avoid destructive changes.
