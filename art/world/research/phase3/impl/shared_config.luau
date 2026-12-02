-- research/phase3/impl/shared_config.luau, by impl-b02 (2026-12-01).
-- Every change to `Config.Shared` in gen/WorldConfig.luau for fix_b01_b02_spec_v002.md, section 10 (P4): two edits.
-- Each gives the exact OLD text and the exact NEW text, tabs as in the file; find them by their keys, not by the line
-- numbers (read today, 2026-12-01). This file is never loaded: the OLD text sits in block comments, and the NEW text
-- is real code inside a stand-in table only so the compile check covers it. Copy the lines between the stand-in
-- table's braces, not the `local editN = {` and `}` lines.
--
-- Edit 1: replace the rulerColors line (today L961). The ruler's ticks and depth plates sit in the biome bands at
-- north: (52, 48, 44), luminance 0.030, was near-black; (86, 80, 74) is 0.082.
-- Edit 2: insert one comment block and the nextMarker line right after the railColors line (today L962), which stays
-- as it is. SharedBuild reads Shared.nextMarker: a glowing panel in the notch behind the ties over the last 12 studs
-- of every built band (ring 69.55 to 69.95: behind the ties at 68.9 to 69.5, inside the notch to 70), in a Neon
-- colour of the biome below it. neon[i] = { palette key, scale } for biome i:
--   2 Crystal Falls: glowPart x 0.75 = the glow at about x0.49 -> the chart's x0.5 row #00DA79 (starred).
--   3 Wafer Cliffs: orePart x 1 = #2662CC, the ore's Neon colour (Max's decision; measured render #0194FE). The spec's
--     glowPart x 1 (#9D0CFF, violet) is replaced.
--   4 Glow Circuit: orePart x 1 = #29E6FF, the ore's Neon colour (the Glow Circuit spec names no marker colour);
--     the chart renders it #01FFFF (starred, but clipped to full cyan). The fix spec's row was glowPart x 1 (x0.5,
--     #00CBEB, starred); to use it, change { "orePart", 1 } to { "glowPart", 1 }.
--   5, 7 and 9 (and 6, 8, 10): no entry, no marker (placeholder palettes).
-- With BuiltBiomes = 2 the rail gets NextMarker2 (world y -144 to -132) and NextMarker3 (-272 to -260); with 4 also
-- NextMarker4 (-400 to -388), and none for biome 5.

-- Edit 1. OLD (one line):
--[==[
	rulerColors = { strip = Color3.fromRGB(250, 246, 235), tick = Color3.fromRGB(52, 48, 44), plate = Color3.fromRGB(52, 48, 44), plateText = Color3.fromRGB(255, 204, 51) },
]==]
-- Edit 1. NEW (one line):
local edit1 = {
	rulerColors = { strip = Color3.fromRGB(250, 246, 235), tick = Color3.fromRGB(86, 80, 74), plate = Color3.fromRGB(86, 80, 74), plateText = Color3.fromRGB(255, 204, 51) }, -- ticks and plates over the near-black line (were 52, 48, 44)
}

-- Edit 2. OLD (one line; it stays):
--[==[
	railColors = { rail = Color3.fromRGB(84, 90, 102), tie = Color3.fromRGB(120, 128, 140), rack = Color3.fromRGB(255, 204, 51) },
]==]
-- Edit 2. NEW (the same line, then four new lines):
local edit2 = {
	railColors = { rail = Color3.fromRGB(84, 90, 102), tie = Color3.fromRGB(120, 128, 140), rack = Color3.fromRGB(255, 204, 51) },
	-- The next biome's marker (SharedBuild): a glowing panel in the notch behind the ties, over the last 12 studs of every
	-- built band, in a Neon colour of the biome below it. neon[i] = { the palette's Neon part colour, scale } for biome i,
	-- each on a starred row of the Neon chart; no entry, no marker (biomes 5, 7 and 9 have placeholder palettes).
	nextMarker = { size = Vector3.new(8, 12, 0.4), out = 5.75, neon = { [2] = { "glowPart", 0.75 }, [3] = { "orePart", 1 }, [4] = { "orePart", 1 } } },
}
