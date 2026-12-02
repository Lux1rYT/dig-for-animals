# Phase 3 implementation brief (for the build agents), 2026-12-01

You implement one part of Phase 3 of the Dig for Animals world brief as Luau generator code. Read this whole brief first.

## Where things are
- Repo: `D:\roblox obs\dig-for-animals\art\world`. Generators: `gen\` (the source of truth; Luau, `--!strict`).
- Specs (final, v002, critiqued and revised): `research\phase3\fix_b01_b02_spec_v002.md`, `research\phase3\b03_wafer_cliffs_spec_v002.md`, `research\phase3\b04_glow_circuit_spec_v002.md`. Their critiques sit beside them.
- Maps written by earlier readers: `C:\Users\Bruh\AppData\Local\Temp\claude\75e86c5ecf393e74\4a21aa32-ca9e-4c5c-baa6-4e51e08fd4f9\scratchpad\map_framework.md` (the biome interface, config keys, checks), `map_b01.md`, `map_b02.md`, `map_bible.md`, `map_findings.md`.

## Max's decisions (all final)
- Fix biomes 1 and 2 to the fix spec, then build biomes 3 and 4 to their specs.
- Option A: Blossom Valley's lower terrace floor drops from +12 to +8 (`B01.terraces[1].floor = 8`).
- Caps changed in the bible (already regenerated into `gen\BiomePalette.luau`): Blossom Valley cap (176,222,150), Wafer Cliffs cap (243,230,212). Do not hard-code caps; they come from the palette.
- Wafer Cliffs: every change in its spec section 17 item 1 is approved (plateau +72, 44-stud landmarks, 110-stud lead with three candles, sponge ceiling with icing pours, standing canes hooking the ceiling, caramel-to-cream backdrop, open-cage dispenser). The 50% top-floor lead target is waived for it. The flame keeps the amber default (a render check decides later). The next-biome marker for biome 3 uses the ore's Neon colour (#2662CC).
- Glow Circuit: if the wall renders too dark, the world session may switch it to #30487E (facade #4060A0). Build with the bible's wall and make that switch a single config change.
- Dig floors are already calmer (palette) and finer (`Config.Tile.digSquare = 2`, test floor in `Shots.floor`): done, do not touch.

## File ownership (strict: another session edits files in the same folder)
- You may edit ONLY the files your task names. Never edit `WorldConfig.luau`, `BiomeAmbience.luau`, `BiomePalette.luau` (generated), `Art.luau`, `Kit.luau`, `HubBuild.luau`, `HubTests.luau`, `Shots.luau`, `ShotList.luau`, `Dev.luau`, `_load.luau`, or another agent's files.
- **Config:** write your complete config section as a snippet file `research\phase3\impl\<key>_config.luau` in WorldConfig's own style (comments, colours as `Color3.fromRGB`, every stud number in config, none in the generator). For B01/B02: the full replacement of `Config.B01 = { ... }` / `Config.B02 = { ... }` (read the current block in `gen\WorldConfig.luau` and change it). For B03/B04: the complete new block with a banner comment like the B01/B02 banners. If something outside your section must change (for example `Config.Shared`), list it in the snippet's header as exact old and new text. The world session splices snippets in.
- **Ambience:** if your spec sets an ambience preset, write it as `research\phase3\impl\<key>_ambience.luau` (the preset table in `gen\BiomeAmbience.luau`'s style) and say where it goes.
- If you need a helper in a file you do not own, write it as a local function in your own file, or describe it in your report.

## Code rules
- Follow the existing generators as patterns: read `gen\Biome01.luau` and `gen\Biome02.luau` in full, plus `gen\BiomeBuild.luau`, `gen\Kit.luau` and `gen\Art.luau` (read only).
- `--!strict`, the same header style, and a status line `-- Status: reviewed, not run (2026-12-01).` Seeded randomness only (`Random.new(B.seed)`). No magic numbers: studs and colours come from config (halves, degrees-to-radians and loop counters excepted).
- Hard rules: nothing inside radius 64 below the surface (the dig cylinder); chunky blocks on a 2- or 4-stud grid; nothing moves (no scripts; particles only); decor `CanCollide`/`CanTouch`/`CanQuery` off (Kit's default); collision only where players stand; Shadows off on PointLights; no near-black part colours.
- Keep the framework contract: `build(cfg)` returns `(root, markers)` like Biome01/02; markers, nameplates, landing, `AnimalSpot` count 8-12, tags and attributes as the framework map says.

## Syntax check (do it before you report)
Roblox Studio is open; you may only compile, never build, change, save or play. The file server at `http://127.0.0.1:34999/` serves `gen\`. Use the Roblox Studio MCP tool `execute_luau` (load it with ToolSearch "select:mcp__Roblox_Studio__execute_luau"), `studio_id` `25510f89-6ecb-45ec-a835-bc66a06aa8c9`, `datamodel_type` `Edit`, with this code (replace NAME):

    local Http = game:GetService("HttpService")
    local was = Http.HttpEnabled
    Http.HttpEnabled = true
    local ok, src = pcall(Http.GetAsync, Http, "http://127.0.0.1:34999/NAME.luau?t=" .. os.clock())
    Http.HttpEnabled = was
    if not ok then return "fetch failed: " .. tostring(src) end
    local f, err = loadstring(src)
    return if f then "compiles" else err

For a config snippet (not served), compile its text inline: `loadstring("local Config = {} " .. <the snippet text as a Luau long string>)`. Fix every error until all files compile. Compiling does not run anything.

## Report (your final message, short)
Files written; what you implemented, section by section of the spec; every deviation from the spec and why; anything you could not do; questions. The world session builds in Studio afterwards and may message you errors to fix: keep your context.
