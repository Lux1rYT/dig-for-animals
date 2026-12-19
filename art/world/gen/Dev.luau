--!strict
-- Session helper for the Studio MCP (edit time only; never gameplay): reloads every generator from the repo through
-- the local file server and runs one named action, so a call from execute_luau is one line:
--     return require(game.ServerStorage.WorldGen.Dev).run("hub")
-- Start the server first:  python -I -m http.server 34997 --bind 127.0.0.1 --directory <repo>/art/world/gen
-- When the session is over, set HttpService.HttpEnabled back to false (Dev.run("httpOff")) and stop the server.
-- Status: run in Studio 2026-11-30; cp3count, cp3shot and compile added and run 2026-12-01 (the CP3 captures and
-- the syntax checks). PropSwap (the prop kit session's hub swap) added to MODULES and run 2026-12-02: loaded, every
-- world check passes with Config.Hub.props.use off.

local Http = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Dev = {}

Dev.MODULES = { "ConfigB01", "ConfigB02", "ConfigB03", "ConfigB04", "ConfigB05", "ConfigB06", "ConfigB07", "ConfigB08", "ConfigB09", "ConfigB10", "WorldConfig", "Kit", "Layout", "LihFolkWorld", "SurfaceBlockout", "BiomeBlockout", "Checks", "View", "Swatch", "BiomePalette",
	"LeadSilhouettes", "TestScenes", "HubTests", "Art", "StandSign", "HubBuild", "PropSwap", "BiomeReveal", "BiomeBuild", "BiomePropsCells", "BiomeProps", "Biome01", "Biome02", "Biome03", "Biome04", "Biome05", "Biome06", "Biome07", "Biome08", "Biome09", "Biome10", "SharedBuild", "BiomeAmbience",
	"AmbienceTools", "WorldChecks", "FloorEdges", "Shots", "BandTests", "ShotList", "PlayTests", "PlayTestsClient", "XmasDressing", "XmasRoofs", "XmasHub", "PlotFences", "SolidPass", "Dev" }
-- 2026-12-07: port 34997 (another chat's file server holds 34999). A `Server` attribute on ServerStorage.WorldGen
-- overrides it, so a reload keeps the port without editing this file.
Dev.SERVER = (function(): string
	local gen = ServerStorage:FindFirstChild("WorldGen")
	local own = gen and gen:GetAttribute("Server")
	return if typeof(own) == "string" then own else "http://127.0.0.1:34997/"
end)()

-- Fresh ModuleScripts for every generator (require() caches a module, so an edited Source alone would not run).
function Dev.load(): string
	Http.HttpEnabled = true
	local gen = ServerStorage:FindFirstChild("WorldGen")
	assert(gen, "ServerStorage.WorldGen is missing: run art/world/gen/_load.luau once")
	local missing = {}
	for _, n in Dev.MODULES do
		local ok, src = pcall(Http.GetAsync, Http, Dev.SERVER .. n .. ".luau?t=" .. tostring(os.clock()))
		if ok then
			local old = gen:FindFirstChild(n)
			if old then
				old:Destroy()
			end
			local m = Instance.new("ModuleScript")
			m.Name = n
			m.Source = src
			m.Parent = gen
		else
			table.insert(missing, n)
		end
	end
	return if #missing > 0 then "not on the server: " .. table.concat(missing, " ") else "all modules loaded"
end

local function world(): Instance
	local w = workspace:FindFirstChild("World")
	assert(w, "Workspace.World is missing")
	return w
end

local function counts(root: Instance): string
	local list = {}
	local parts, all = 0, 0
	for _, c in root:GetChildren() do
		local p, a = 0, 1
		for _, d in c:GetDescendants() do
			a += 1
			if d:IsA("BasePart") then
				p += 1
			end
		end
		if c:IsA("BasePart") then
			p += 1
		end
		parts += p
		all += a
		table.insert(list, string.format("%s %d/%d", c.Name, p, a))
	end
	return string.format("%d parts, %d instances (%s)", parts, all, table.concat(list, ", "))
end
Dev.counts = counts

Dev.actions = {} :: { [string]: (...any) -> any }

function Dev.actions.hub(): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Art = require(gen.Art) :: any
	local Hub = require(gen.HubBuild) :: any
	local t0 = os.clock()
	local kit = Hub.kit(Config)
	local built = Hub.build(Config, kit)
	local summary = counts(built)
	Art.deploy(world():FindFirstChild("Surface"), built)
	-- 2026-12-19: the props' unseen collision boxes (SolidPass); a new Surface has none until this runs
	local solid = (require(gen.SolidPass) :: any).apply(world():FindFirstChild("Surface"))
	return string.format("hub rebuilt in %.2f s: %s\n%s", os.clock() - t0, summary, solid)
end

function Dev.actions.hubCheck(): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local HubTests = require(gen.HubTests) :: any
	return HubTests.check(world():FindFirstChild("Surface"), Config)
end

-- Rebuilds one biome (its folder under World.Biomes and its markers under World._Markers) and nothing else.
function Dev.actions.biome(index: number): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Art = require(gen.Art) :: any
	local module = require(gen[string.format("Biome%02d", index)]) :: any
	local t0 = os.clock()
	local built, markers = module.build(Config)
	local summary = counts(built)
	local w = world()
	local function target(parent: Instance, name: string): Instance
		local f = parent:FindFirstChild(name)
		if not f then
			f = Instance.new("Folder")
			f.Name = name
			f.Parent = parent
		end
		return f
	end
	local biomes, marks = w:FindFirstChild("Biomes"), w:FindFirstChild("_Markers")
	assert(biomes and marks, "Workspace.World needs the folders Biomes and _Markers")
	Art.deploy(target(biomes, built.Name), built)
	Art.deploy(target(marks, markers.Name), markers)
	return string.format("biome %d rebuilt in %.2f s: %s", index, os.clock() - t0, summary)
end

-- A biome's Blender prop kit (BiomeProps, config props). biomeKit(i) is the import test: run it right after the
-- templates are made, whatever props.use says. biomeProps(i, true) checks the built biome and plants faults.
function Dev.actions.biomeKit(index: number): string
	local gen = ServerStorage.WorldGen :: any
	local B = (require(gen.WorldConfig) :: any)[string.format("B%02d", index)]
	assert(B and B.props, `biome {index} has no props in its config`)
	local faults = (require(gen.BiomeProps) :: any).contracts(B)
	return if #faults == 0 then "PASS the templates fit the generator" else "FAIL " .. table.concat(faults, "\n")
end

function Dev.actions.biomeProps(index: number, selfTest: boolean?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local BiomeProps = require(gen.BiomeProps) :: any
	local B = Config[string.format("B%02d", index)]
	assert(B and B.props and B.props.use, `biome {index}: props.use is off`)
	local root = (world():FindFirstChild("Biomes") :: Instance):FindFirstChild(B.folder)
	assert(root, `World.Biomes has no {B.folder}`)
	local n, lines = BiomeProps.check(root, Config, B)
	table.insert(lines, 1, if n == 0 then "PASS" else "FAIL")
	if selfTest then
		for _, l in BiomeProps.selfTest(root, Config, B) do
			table.insert(lines, l)
		end
	end
	return table.concat(lines, "\n")
end

function Dev.actions.shared(): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Art = require(gen.Art) :: any
	local Shared = require(gen.SharedBuild) :: any
	local built, markers = Shared.build(Config)
	local summary = counts(built)
	local w = world()
	local marks = w:FindFirstChild("_Markers")
	assert(marks, "Workspace.World needs the folder _Markers")
	local surface = marks:FindFirstChild("Surface")
	if not surface then
		surface = Instance.new("Folder")
		surface.Name = "Surface"
		surface.Parent = marks
	end
	Art.deploy(w:FindFirstChild("Shared"), built)
	Art.deploy(surface, markers)
	return "shared elements rebuilt: " .. summary
end

-- Parks the Edit camera at a named shot (Shots.pose). For a biome shot the test floor goes to that level first.
function Dev.actions.shot(name: string, index: number?, level: string?, angle: number?, fieldOfView: number?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Shots = require(gen.Shots) :: any
	if index then
		local y = Shots.floors(Config, index)[level or "middle"]
		if name == "rimDown" then
			y = -Config.SURFACE_THICKNESS - (index - 1) * Config.BIOME_HEIGHT - Config.BIOME_HEIGHT + Shots.PARAMS.bottomAbove
		end
		Shots.floor(Config, y)
	end
	-- the ambience the preview script would show at that depth
	local Ambience = require(gen.BiomeAmbience) :: any
	local Tools = require(gen.AmbienceTools) :: any
	local preset = if index and name ~= "rimDown" then Ambience.order[index + 1] else Ambience.order[1]
	Tools.apply(preset)
	local cf = Shots.pose(Config, name, index, level, angle)
	Shots.park(cf, fieldOfView)
	return string.format("%s %s %s %s: camera %.1f, %.1f, %.1f", name, tostring(index), tostring(level), tostring(angle), cf.Position.X, cf.Position.Y, cf.Position.Z)
end

-- Parks the Edit camera anywhere: position and look-at point, relative to the world's origin.
function Dev.actions.cam(px: number, py: number, pz: number, lx: number, ly: number, lz: number, fieldOfView: number?, floorY: number?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Shots = require(gen.Shots) :: any
	if floorY then
		Shots.floor(Config, floorY)
	end
	local Ambience = require(gen.BiomeAmbience) :: any
	local depth = -Config.SURFACE_THICKNESS - py
	local zone = if depth <= 0 then 1 else math.min(#Ambience.order, math.floor(depth / Config.BIOME_HEIGHT) + 2);
	(require(gen.AmbienceTools) :: any).apply(Ambience.order[zone])
	local o: Vector3 = Config.ORIGIN
	Shots.park(CFrame.lookAt(o + Vector3.new(px, py, pz), o + Vector3.new(lx, ly, lz)), fieldOfView)
	return "camera parked"
end

function Dev.actions.ambience(name: string): string
	local gen = ServerStorage.WorldGen :: any
	return (require(gen.AmbienceTools) :: any).apply(name)
end

function Dev.actions.checks(selfTest: boolean?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local WorldChecks = require(gen.WorldChecks) :: any
	local lines, pass = WorldChecks.run(Config)
	table.insert(lines, if pass then "ALL CHECKS PASS" else "SOME CHECKS FAIL")
	if selfTest then
		for _, line in WorldChecks.selfTest(Config) do
			table.insert(lines, line)
		end
	end
	return table.concat(lines, "\n")
end

-- Every prop overlap of one area in full ("Surface", or a biome folder's name), and the audit's findings there.
function Dev.actions.overlaps(area: string): string
	local gen = ServerStorage.WorldGen :: any
	local WorldChecks = require(gen.WorldChecks) :: any
	local w = world()
	local root = w:FindFirstChild(area) or (w:FindFirstChild("Biomes") :: Instance):FindFirstChild(area)
	assert(root, "no area " .. area)
	local hits = WorldChecks.propOverlaps(root)
	local prefix = root:GetFullName() .. "."
	local lines = { #hits .. " overlapping pairs in " .. area }
	for _, h in hits do
		table.insert(lines, (string.gsub(h, prefix, "", 2)))
	end
	local floors = {}
	for _, floorName in { "Terraces", "Landing" } do
		local f = root:FindFirstChild(floorName)
		if f then
			table.insert(floors, f)
		end
	end
	for _, folderName in WorldChecks.PARAMS.dressing do
		local folder = root:FindFirstChild(folderName)
		if folder then
			for _, issue in (WorldChecks.audit(folder, floors)) do
				table.insert(lines, "audit " .. issue.kind .. " " .. folderName .. "." .. issue.instance.Name .. ": " .. issue.detail)
			end
		end
	end
	return table.concat(lines, "\n")
end

-- Installs the runtime ambience pieces (AmbienceTools.install) with the preview script's source from the repo.
-- Max's floor edge (2026-12-05): where the game's dirt at a stop ends at a low terrace step instead of a wall. One biome
-- or every built one; `wide` scans the stops of intoStuds 10 too. Read-only.
function Dev.actions.edges(index: number?, wide: boolean?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local FloorEdges = require(gen.FloorEdges) :: any
	local lines = {}
	for i = index or 1, index or Config.BuiltBiomes do
		local _, line = FloorEdges.biome(Config, i, wide)
		table.insert(lines, line)
	end
	return table.concat(lines, "\n")
end

function Dev.actions.ambienceInstall(): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local source = Http:GetAsync(Dev.SERVER .. "BiomeAmbiencePreview.client.luau?t=" .. tostring(os.clock()))
	return (require(gen.AmbienceTools) :: any).install(Config, source)
end

-- The CP2 capture list (ShotList.luau): cp2count() says how many shots there are, cp2shot(i) prepares shot i and parks
-- the camera (capture with screen_capture afterwards), cp2done() puts the editor back.
function Dev.actions.cp2count(): number
	local gen = ServerStorage.WorldGen :: any
	return #(require(gen.ShotList) :: any).all(require(gen.WorldConfig))
end

function Dev.actions.cp2shot(i: number): string
	local gen = ServerStorage.WorldGen :: any
	return (require(gen.ShotList) :: any).park(require(gen.WorldConfig), i)
end

function Dev.actions.cp2done(): string
	local gen = ServerStorage.WorldGen :: any
	return (require(gen.ShotList) :: any).done(require(gen.WorldConfig))
end

-- The Phase 3 capture list (ShotList.cp3, prefix WCP3_): cp3count(), cp3shot(i), and cp2done() to put the editor back.
function Dev.actions.cp3count(): number
	local gen = ServerStorage.WorldGen :: any
	return #(require(gen.ShotList) :: any).cp3(require(gen.WorldConfig))
end

function Dev.actions.cp3shot(i: number): string
	local gen = ServerStorage.WorldGen :: any
	return (require(gen.ShotList) :: any).park(require(gen.WorldConfig), i, "cp3")
end

-- The biome reveal (research/phase3/reveal_spec_v001.md): revealInstall() puts the preview into the place,
-- revealShot(index, phase, t, banner?) parks the edit camera on a frame of the shot for captures, revealDone() puts
-- the test floor and the banner back, and revealTest(index) moves a play test's character into a biome. Call revealTest
-- in the Server datamodel without Dev.run (a running server should not reload the generators):
--     require(game.ServerStorage.WorldGen.Dev).actions.revealTest(2)
-- The test floor's parts and their decals and textures (a part's transparency does not hide its texture).
local function testFloorParts(): { Instance }
	local list: { Instance } = {}
	local test = world():FindFirstChild("_Test")
	if not test then
		return list
	end
	for _, name in { "TestFloor", "TestFloorEdge" } do
		local root = test:FindFirstChild(name)
		if root then
			for _, d in { root, table.unpack(root:GetDescendants()) } do
				if d:IsA("BasePart") or d:IsA("Decal") then
					table.insert(list, d)
				end
			end
		end
	end
	return list
end

function Dev.actions.revealInstall(): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local playerSource = Http:GetAsync(Dev.SERVER .. "BiomeRevealPlayer.luau?t=" .. tostring(os.clock()))
	local previewSource = Http:GetAsync(Dev.SERVER .. "BiomeRevealPreview.client.luau?t=" .. tostring(os.clock()))
	return (require(gen.BiomeReveal) :: any).install(Config, playerSource, previewSource)
end

function Dev.actions.revealShot(index: number, phase: string, t: number, banner: boolean?): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Shots = require(gen.Shots) :: any
	local Reveal = require(gen.BiomeReveal) :: any
	assert(typeof(t) == "number", "revealShot(index, phase, t, banner?): t (0 to 1) is missing")
	-- the player's own floor stands on the biome's top floor, hidden while the camera is under it (as the runtime does)
	local top = Shots.floors(Config, index).top
	Shots.floor(Config, top)
	local cf = Reveal.frame(Config, index, phase, t)
	local below = cf.Position.Y < Config.ORIGIN.Y + top - Reveal.PARAMS.floorMargin
	for _, p in testFloorParts() do
		if p:GetAttribute("RevealSavedTransparency") == nil then
			p:SetAttribute("RevealSavedTransparency", (p :: any).Transparency)
		end
		(p :: any).Transparency = if below then 1 else p:GetAttribute("RevealSavedTransparency")
	end
	local Ambience = require(gen.BiomeAmbience) :: any
	;(require(gen.AmbienceTools) :: any).apply(Ambience.order[index + 1])
	Reveal.bannerPreview(Config, if banner and phase == "hold" then index else nil)
	Shots.park(cf, Shots.PARAMS.fieldOfView)
	return string.format("reveal %d %s %.2f: camera %.1f, %.1f, %.1f", index, phase, t, cf.Position.X, cf.Position.Y, cf.Position.Z)
end

function Dev.actions.revealDone(): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local restored = 0
	for _, p in testFloorParts() do
		local saved = p:GetAttribute("RevealSavedTransparency")
		if typeof(saved) == "number" then
			(p :: any).Transparency = saved
			p:SetAttribute("RevealSavedTransparency", nil)
			restored += 1
		end
	end
	local note = (require(gen.BiomeReveal) :: any).bannerPreview(Config, nil)
	-- then the rest of the editor, as cp2done does (the floor back at the hub, the Surface ambience, the camera)
	local done = (require(gen.ShotList) :: any).done(Config)
	return string.format("test floor: %d pieces restored; %s; %s", restored, note, done)
end

function Dev.actions.revealTest(index: number): string
	local gen = ServerStorage.WorldGen :: any
	local Config = require(gen.WorldConfig) :: any
	local Shots = require(gen.Shots) :: any
	local y = Shots.floors(Config, index).top
	Shots.floor(Config, y)
	local first = game:GetService("Players"):GetPlayers()[1]
	local character = first and first.Character
	assert(character, "revealTest: no player character (run it in a play test's Server datamodel)")
	-- an R15 root rides 3 studs over the feet: stand the character on the floor, not above it; stream the spot in first
	local at = Config.ORIGIN + Vector3.new(0, y + 3, Config.PIT_RADIUS / 2)
	pcall(function()
		first:RequestStreamAroundAsync(at, 5)
	end)
	first:SetAttribute("BiomeRevealReset", os.clock()) -- the preview forgets the seen biomes, so this one plays again
	character:PivotTo(CFrame.lookAt(at, at - Vector3.new(0, 0, 1)))
	return string.format("test floor at %.1f (biome %d's top floor); the character stands on it facing north", y, index)
end

-- Compiles generators without running them (loadstring), to find syntax errors before a build. Names default to every
-- module in Dev.MODULES.
function Dev.actions.compile(...: string): string
	local names = { ... }
	if #names == 0 then
		names = Dev.MODULES
	end
	local lines = {}
	for _, n in names do
		local ok, src = pcall(Http.GetAsync, Http, Dev.SERVER .. n .. ".luau?t=" .. tostring(os.clock()))
		if not ok then
			table.insert(lines, n .. ": not on the server")
		else
			local f, err = loadstring(src)
			table.insert(lines, n .. ": " .. (if f then "compiles" else tostring(err)))
		end
	end
	return table.concat(lines, "\n")
end

-- Workspace streaming settings (WORLD_BRIEF 13). The docs call these properties not scriptable; from the Studio
-- MCP (plugin level) they took a write on 2026-11-30. Each write is tried on its own and reported.
function Dev.actions.streaming(enabled: boolean, minRadius: number?, targetRadius: number?): string
	local lines = {}
	local function set(name: string, value: any)
		local ok, err = pcall(function()
			(workspace :: any)[name] = value
		end)
		local okRead, now = pcall(function()
			return (workspace :: any)[name]
		end)
		table.insert(lines, string.format("%s = %s: %s (reads %s)", name, tostring(value), if ok then "ok" else "FAILED " .. tostring(err), if okRead then tostring(now) else "unreadable"))
	end
	set("StreamingEnabled", enabled)
	if enabled then
		set("StreamingMinRadius", minRadius or 64)
		set("StreamingTargetRadius", targetRadius or 1024)
		set("StreamOutBehavior", Enum.StreamOutBehavior.Opportunistic)
		set("StreamingIntegrityMode", Enum.StreamingIntegrityMode.PauseOutsideLoadedArea)
		-- the enum may be missing in this build: indexing a missing enum errors, so look it up under pcall
		local okEnum, improved = pcall(function()
			return (Enum :: any).ModelStreamingBehavior.Improved
		end)
		set("ModelStreamingBehavior", if okEnum then improved else "Improved")
	end
	return table.concat(lines, "\n")
end

-- The hub's Christmas switch (XmasHub.luau, 2026-12-12): xmas(on) runs XmasHub.set(on) and shows the hub's light as
-- the game will (the Surface preset, with the Winter season while on); xmasInstall() copies the runtime module to
-- ServerStorage.WorldXmas.XmasHub. The bake (XmasHub.bake) waits for the hub v2 swap and the Christmas kit.
function Dev.actions.xmas(on: boolean): string
	local gen = ServerStorage.WorldGen :: any
	local report = (require(gen.XmasHub) :: any).set(on)
	local light = (require(gen.AmbienceTools) :: any).apply("Surface", if on then "Winter" else nil)
	return report .. "; " .. light
end

function Dev.actions.xmasInstall(): string
	return (require((ServerStorage.WorldGen :: any).XmasHub) :: any).install()
end

function Dev.actions.httpOff(): string
	Http.HttpEnabled = false
	return "HttpService.HttpEnabled = false"
end

-- Reloads the generators, then runs the action of the freshly loaded Dev module.
function Dev.run(action: string, ...: any): any
	local note = Dev.load()
	local fresh = require((ServerStorage :: any).WorldGen.Dev) :: any
	local fn = fresh.actions[action]
	assert(fn, "Dev has no action '" .. action .. "'")
	local result = fn(...)
	return if note ~= "all modules loaded" and typeof(result) == "string" then result .. "\n[" .. note .. "]" else result
end

return Dev
