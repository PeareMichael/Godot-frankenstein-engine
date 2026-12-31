# Upstream Reuse Candidate Register

This is a research shortlist, not an approval to import dependencies. No third-party code has been copied into the prototype.

| Capability | Candidate | Licence / engine evidence | Initial assessment |
|---|---|---|---|
| Agent AI / behaviour trees | [LimboAI](https://github.com/limbonaut/limboai) | MIT; upstream README lists Godot 4.8 support. | Strong AI candidate. It is a C++ GDExtension, so Android 8.1 binary availability, architecture coverage, build size and runtime cost must be verified before adoption. |
| Inventory / crafting | [Expresso Inventory System](https://github.com/expressobits/inventory-system) | MIT; upstream describes modular inventory, item resources, loot and crafting. | Promising later candidate. Main branch is a C++ plugin and the addon branch provides compiled libraries; check Android binaries and dependency weight. |
| Editable terrain | [Terrain3D](https://github.com/TokisanGames/Terrain3D) | MIT; Godot 4 C++ GDExtension with high-detail terrain and foliage. | Powerful but likely too heavy for the first low-resource target. Defer until measured device capability and Android extension support are known. |
| Lightweight procedural terrain | [Procedural Terrain Generator for Godot](https://github.com/EmberNoGlow/Procedural-Terrain-Generator-for-Godot) | CC0; repository says tested with Godot 4.4. | Candidate for a small GDScript/heightmap experiment. Re-test on Godot 4.8 and profile before integration. |

## Adoption gates

For every candidate, verify:
1. Exact upstream tag/commit and current maintenance status.
2. Full licence text and any bundled third-party notices.
3. Godot 4.8 compatibility.
4. Android 8.1 / Xperia L3 export and runtime support, including CPU ABI for any native extension.
5. Import size, memory, frame-time and thermal cost on the target device.
6. Whether the system can be isolated behind a replaceable adapter.

## Current decision

Keep the prototype dependency-free. Use Godot's built-in physics and navigation capabilities where sufficient. Evaluate a pure GDScript or otherwise Android-safe option before adopting a native extension. No candidate is approved for integration solely by appearing in this register.
