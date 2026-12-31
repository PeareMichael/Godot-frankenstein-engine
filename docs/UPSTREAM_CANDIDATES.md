# Upstream Reuse Candidate Register

This is a research shortlist, not an approval to import dependencies. No third-party code has been copied into the prototype.

| Capability | Candidate | Licence / engine evidence | Initial assessment |
|---|---|---|---|
| Agent AI / behaviour trees | [LimboAI v1.9.0](https://github.com/limbonaut/limboai/releases/tag/v1.9.0) | MIT; upstream supports Godot 4.8. The release includes an Android library package, and its GDExtension manifest lists Android arm32 and arm64 binaries. | Strong first AI candidate. Before adoption, verify the exact Android ABI binary loads on the Xperia L3, measure package size and runtime cost, then pin v1.9.0. |
| Inventory / crafting | [CodingQuests Godot Inventory System](https://github.com/CodingQuests/godot-inventory-system) | MIT; GDScript-only, Godot 4.7+, Compatibility renderer; separates inventory data from UI and includes item use and save data. | Preferred low-dependency inventory candidate. Upstream reports testing on Godot 4.7.2 / Windows only; Android 8.1 compatibility still needs testing. |
| Alternative inventory / crafting | [Expresso Inventory System](https://github.com/expressobits/inventory-system) | MIT; modular inventory, item resources, loot and crafting. Main branch is a C++ plugin, with a compiled addon branch. | Feature-rich alternative, but native binary footprint and Android ABI support need review before selection. |
| Editable terrain | [Terrain3D](https://github.com/TokisanGames/Terrain3D) | MIT; Godot 4 C++ GDExtension with high-detail terrain and foliage. | Powerful but likely too heavy for the first low-resource target. Defer until Android extension support and device performance are measured. |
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

Keep the prototype dependency-free. LimboAI v1.9.0 is the leading AI candidate; the GDScript-only CodingQuests inventory system is the leading inventory candidate. Evaluate both independently on the Android target before adoption. Use Godot's built-in physics and navigation capabilities where sufficient. No candidate is approved for integration solely by appearing in this register.
