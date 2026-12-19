-- Paste into execute_luau (Edit) to reload every generator from the repo through the local file server.
-- Start the server first:  python -I -m http.server 34997 --bind 127.0.0.1 --directory <repo>/art/world/gen
-- When the session is over, set HttpService.HttpEnabled back to false and stop the server.
-- Status: run in Studio 2026-11-30 (Phase 2). The list has since gained ConfigB01-04, Biome03-04 and PropSwap (the
-- same list as Dev.MODULES, which ran with it on 2026-12-02); this file itself has not run since.
local Http = game:GetService("HttpService")
local SS = game:GetService("ServerStorage")
Http.HttpEnabled = true
local gen = SS:FindFirstChild("WorldGen")
if not gen then
	gen = Instance.new("Folder")
	gen.Name = "WorldGen"
	gen:SetAttribute("Note", "Edit-time world generators. Source of truth: repo art/world/gen. Safe to delete; not gameplay code.")
end
-- order matters only for reading: every module requires its neighbours through script.Parent when it first runs
for _, n in { "ConfigB01", "ConfigB02", "ConfigB03", "ConfigB04", "ConfigB05", "ConfigB06", "ConfigB07", "ConfigB08", "ConfigB09", "ConfigB10", "WorldConfig", "Kit", "Layout", "LihFolkWorld", "SurfaceBlockout", "BiomeBlockout", "Checks", "View", "Swatch", "BiomePalette", "LeadSilhouettes", "TestScenes", "HubTests", "Art", "HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "BiomePropsCells", "BiomeProps", "Biome01", "Biome02", "Biome03", "Biome04", "Biome05", "Biome06", "Biome07", "Biome08", "Biome09", "Biome10", "SharedBuild", "BiomeAmbience", "AmbienceTools", "WorldChecks", "FloorEdges", "Shots", "BandTests", "ShotList", "PlayTests", "PlayTestsClient", "XmasDressing", "XmasRoofs", "XmasHub", "PlotFences", "SolidPass", "Dev" } do
	local ok, src = pcall(Http.GetAsync, Http, "http://127.0.0.1:34997/" .. n .. ".luau?t=" .. tostring(os.clock()))
	if ok then
		-- a fresh ModuleScript each time: require() caches a module, so an edited Source alone would not run
		local old = gen:FindFirstChild(n)
		if old then
			old:Destroy()
		end
		local m = Instance.new("ModuleScript")
		m.Name = n
		m.Source = src
		m.Parent = gen
	end
end
gen.Parent = SS
return gen
