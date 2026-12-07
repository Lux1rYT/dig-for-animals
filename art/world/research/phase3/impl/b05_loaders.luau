-- research/phase3/impl/b05_loaders.luau, by CP3b (biome 5, 2026-12-05).
-- The two module lists that load art/world/gen into a place, for biome 5 (critique v001 finding 11): Dev.MODULES in
-- gen/Dev.luau and the list in gen/_load.luau. Both gain "ConfigB05" (after "ConfigB04") and "Biome05" (after
-- "Biome04"). Without them Dev.load never fetches ConfigB05, and WorldConfig's require of it (b05_worldconfig.luau
-- edit 3) fails for every Dev action, the hub and the checks included. Exact OLD and NEW text, tabs as in the files
-- (read on 2026-12-05). Status: reviewed, not run (2026-12-02): CP3b. This file is never loaded: the OLD text sits in
-- block comments, the NEW text is real code after stand-in locals only so the compile check covers it. Copy the lines
-- under each `-- NEW` marker.
-- After splicing, run `_load.luau` once (or `Dev.run("compile")` once) before any action that requires WorldConfig:
-- the Dev module already in the place still holds the old list, so its first `Dev.load` skips ConfigB05 and the new
-- WorldConfig's require of it fails once (code review v001 finding 12).

local Dev: any = {} -- stand-in, not part of the splice
local loaded: { string } = {} -- stand-in, not part of the splice

-- Edit 1, gen/Dev.luau lines 17 to 19. OLD:
--[==[
Dev.MODULES = { "ConfigB01", "ConfigB02", "ConfigB03", "ConfigB04", "WorldConfig", "Kit", "Layout", "LihFolkWorld", "SurfaceBlockout", "BiomeBlockout", "Checks", "View", "Swatch", "BiomePalette",
	"LeadSilhouettes", "TestScenes", "HubTests", "Art", "HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "Biome01", "Biome02", "Biome03", "Biome04", "SharedBuild", "BiomeAmbience",
	"AmbienceTools", "WorldChecks", "Shots", "BandTests", "ShotList", "PlayTests", "PlayTestsClient", "Dev" }
]==]
-- Edit 1. NEW
Dev.MODULES = { "ConfigB01", "ConfigB02", "ConfigB03", "ConfigB04", "ConfigB05", "WorldConfig", "Kit", "Layout", "LihFolkWorld", "SurfaceBlockout", "BiomeBlockout", "Checks", "View", "Swatch", "BiomePalette",
	"LeadSilhouettes", "TestScenes", "HubTests", "Art", "HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "Biome01", "Biome02", "Biome03", "Biome04", "Biome05", "SharedBuild", "BiomeAmbience",
	"AmbienceTools", "WorldChecks", "Shots", "BandTests", "ShotList", "PlayTests", "PlayTestsClient", "Dev" }

-- Edit 2, gen/_load.luau line 16 (only the list changes; the loop body under it stays). OLD:
--[==[
for _, n in { "ConfigB01", "ConfigB02", "ConfigB03", "ConfigB04", "WorldConfig", "Kit", "Layout", "LihFolkWorld", "SurfaceBlockout", "BiomeBlockout", "Checks", "View", "Swatch", "BiomePalette", "LeadSilhouettes", "TestScenes", "HubTests", "Art", "HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "Biome01", "Biome02", "Biome03", "Biome04", "SharedBuild", "BiomeAmbience", "AmbienceTools", "WorldChecks", "Shots", "BandTests", "ShotList", "PlayTests", "PlayTestsClient", "Dev" } do
]==]
-- Edit 2. NEW
for _, n in { "ConfigB01", "ConfigB02", "ConfigB03", "ConfigB04", "ConfigB05", "WorldConfig", "Kit", "Layout", "LihFolkWorld", "SurfaceBlockout", "BiomeBlockout", "Checks", "View", "Swatch", "BiomePalette", "LeadSilhouettes", "TestScenes", "HubTests", "Art", "HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "Biome01", "Biome02", "Biome03", "Biome04", "Biome05", "SharedBuild", "BiomeAmbience", "AmbienceTools", "WorldChecks", "Shots", "BandTests", "ShotList", "PlayTests", "PlayTestsClient", "Dev" } do
	table.insert(loaded, n) -- stand-in loop body, not part of the splice
end

return { Dev = Dev, loaded = loaded }
