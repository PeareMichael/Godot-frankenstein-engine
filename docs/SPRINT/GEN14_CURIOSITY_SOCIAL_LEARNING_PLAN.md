# Gen 14 — Curiosity, Social Learning & Player Interaction

## Sprint objective

Make Frank actively curious about the human player and establish the first reusable social-learning vertical slice. Work is source-only; no Android APK is built.

Base: `feature/gen13-deep-review-fixes` at `ca52cb8860c4bf2b632b0bb7667689e70fc4cb27`  
Working branch: `feature/gen14-curiosity-social-learning`

## Implemented

- Reuse the existing controllable third-person player avatar and preserve its Android touch controls.
- Frank detects the nearby player's arrival, becomes curious, approaches, and asks their name.
- Frank recognises explicit introductions ("My name is …", "I'm …", "Call me …") and simple name-only replies after asking.
- Player identity is saved in Frank's local memory and loaded on later sessions.
- Add a generic item-gifting API with range, inventory-ownership and recipient-capacity checks.
- Expose item gifting through chat commands such as `give fishing_rod` or `give wood 2`.
- Add a generic teaching API and persistent knowledge dictionary.
- Expose teaching through `teach topic: explanation` chat commands.
- Upgrade Frank's memory schema to v3 while retaining v1/v2 load compatibility.
- Add smoke-test assertions for name learning/persistence, teaching/persistence and item transfer.

## Player interaction examples

- Tell Frank: `My name is Alex`
- Give Frank an item: `give fishing_rod`
- Teach Frank: `teach campfire_safety: A campfire is hot and can burn you.`
- Ask Frank: `What is my name?`

## Verification

- GitHub Actions Godot 4.8 headless import, main-scene startup and smoke/regression workflow.
- Automated assertions cover the new social-learning and item-transfer interfaces.
- Physical Xperia L3 acceptance is not claimed by CI.

## Boundaries and limitations

- No APK export, signing, installation, release, publication, deployment or merge.
- No online LLM or network dependency; learning is local, explicit and bounded.
- The first name-learning implementation is text-based and English-language; speech recognition is not included.
- Teaching currently stores player-provided topic/fact pairs. It does not yet infer general skills from arbitrary demonstrations.
- The item-gifting interaction is available through the existing chat UI; a dedicated inventory-selection interface remains future work.
- Existing Gen 13 validation issues remain separately tracked until a fresh workflow establishes their status.
