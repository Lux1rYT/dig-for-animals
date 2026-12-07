-- research/phase3/impl/b05_worldconfig.luau, by CP3b (biome 5, 2026-12-05).
-- Every change to gen/WorldConfig.luau for biome 5, Sudsy Springs (research/phase3/b05_sudsy_springs_spec_v002.md
-- section 20): three edits. Each gives the exact OLD text and the exact NEW text, tabs as in the file; find them by
-- their keys, not by the line numbers (read on 2026-12-05). Status: reviewed, not run (2026-12-02): CP3b. This file is
-- never loaded: the OLD text sits in block comments, and the NEW text is real code inside a stand-in table or after a
-- stand-in local only so the compile check covers it. Copy the lines between the stand-in's braces (edit 1) or the
-- lines under the `-- NEW` marker (edits 2 and 3), not the stand-in lines.
-- Order: splice ConfigB05 and Biome05 into the place and into the loader lists (b05_loaders.luau) first; with
-- edit 3 in and no ConfigB05 module, every require of WorldConfig fails. After splicing, run `_load.luau` once (or
-- `Dev.run("compile")` once) before any action that requires WorldConfig: the Dev module already in the place holds
-- the old list until then (code review v001 finding 12).
--
-- Edit 1: the next biome's marker (Shared.nextMarker, line 1023): add [5] = { "orePart", 1 }, a panel over Glow
-- Circuit's last 12 studs in biome 5's ore Neon, the Fizz Gem's violet (BiomePalette[5].orePart, #8F45D8). Not
-- glowPart: biome 5's glow Neon is near white and would read as a light, not a biome. UNCALIBRATED: no Neon chart row
-- exists for it yet (spec v002 22.6); if it renders pink or white, use { "orePart", 0.75 }.
-- Edit 2: BuiltBiomes 4 to 5 (line 1052): the rail, the ruler, the markers, the bottom cap and the checks then reach
-- biome 5's bottom (world y -656).
-- Edit 3: insert the banner and the require of ConfigB05 right after the line that requires ConfigB04 (line 1116),
-- which stays as it is.

-- Edit 1. OLD (one line):
--[==[
	nextMarker = { size = Vector3.new(8, 12, 0.4), out = 5.8, neon = { [2] = { "glowPart", 0.75 }, [3] = { "orePart", 1 }, [4] = { "glowPart", 1 } } },
]==]
-- Edit 1. NEW (one line):
local edit1 = {
	nextMarker = { size = Vector3.new(8, 12, 0.4), out = 5.8, neon = { [2] = { "glowPart", 0.75 }, [3] = { "orePart", 1 }, [4] = { "glowPart", 1 }, [5] = { "orePart", 1 } } }, -- [5] the Fizz Gem's violet, uncalibrated (b05 spec v002 22.6)
}

-- Edit 2. OLD (one line):
--[==[
Config.BuiltBiomes = 4 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep
]==]
-- Edit 2. NEW (one line):
local Config: any = {} -- stand-in, not part of the splice
Config.BuiltBiomes = 5 -- how many biomes are built: the rail, the ruler, the markers and the checks reach this deep

-- Edit 3. OLD (one line; it stays):
--[==[
Config.B04 = require(script.Parent.ConfigB04) -- its table lives in ConfigB04.luau (a ModuleScript holds at most 200,000 characters)
]==]
-- Edit 3. NEW (the same line, then a blank line, the banner and the require):
local script: any = { Parent = { ConfigB04 = {}, ConfigB05 = {} } } -- stand-in, not part of the splice
local require: any = function(t: any): any return t end -- stand-in, not part of the splice
-- NEW
Config.B04 = require(script.Parent.ConfigB04) -- its table lives in ConfigB04.luau (a ModuleScript holds at most 200,000 characters)

-- ---------------------------------------------------------------------------------------------------------------------
-- BIOME 5: SUDSY SPRINGS (BIOME_BIBLE.md; palette from BiomePalette[5]). A giant's bathhouse, mint-tiled and kept warm
-- by the lava below, the bright interlude between Glow Circuit's dark grid and Ember Core's dark rock. Three terraces
-- on the level lines: the pool deck (level III, rings 64 to 128), the bath shelf (+42.667, level II, 128 to 144) and
-- the tile gallery (+85.333, level I, 144 to 160); three walls with three looks: the soap steps (ring 128, giant soap
-- bars), the tile wall (ring 144, story groups and portholes) and the arcade (ring 160, arches with far halls painted
-- in their heads).
-- Shape language: balls and cylinders. The Overflowing Tub at 180 is a violet tub under a heap of white foam balls in
-- three sections, one per level, so wherever the client's dirt cuts it at a stop it reads as foam rising out of the
-- ground; nothing thinner than 6 studs stands free across a stop height, and every hung piece ends at +111 or higher.
-- Heroes either side of every stop frame: the Bottle Huddle and the Great Plug with its warm drain on the left, the
-- Big Tap and its three-step cascade on the right (at 206, left of a phone's luck card).
-- Values: the white foam is the lightest mass; walls bright mint; one accent family (the violet and its pale tints);
-- the drain's warm light and steam are the only warm note. Under the SudsySprings preset only the foam's tops, the
-- Neon skylights and the Neon bath bombs bloom.
-- Heights are studs above the BOTTOM of the band; rings are studs from the pit's axis; angles as everywhere (0 =
-- north, clockwise); "along" is studs clockwise. Built for the Shovel Drop's fall and stop poses (spec v002 sections 1,
-- 11 and 12). Changed against the bible: spec v002 section 24. Names stay placeholders. Neon part colours other than
-- glowNeon are uncalibrated (spec v002 22.6).
-- ---------------------------------------------------------------------------------------------------------------------
Config.B05 = require(script.Parent.ConfigB05) -- its table lives in ConfigB05.luau (a ModuleScript holds at most 200,000 characters)

return { edit1 = edit1, Config = Config }
