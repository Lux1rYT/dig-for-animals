-- Tower removal, dev place: the hub contract check (fences/dev_install/06_contract.luau with the tower's baseline
-- changed, 2026-12-19): BiomeMapRow 30 -> 0 (the biome map went with the Dig Tower). ElevatorStop and BiomeLanding
-- stay 1 each: the cage floor stays as Surface.PitRim.LiftPlate. Read only.
--!strict
-- The hub's contract with game code: a read-only check (world chat, 2026-12-12).
-- Status: run read-only in the dev place on 2026-12-12 against hub v1 (the baseline below); see PLAN.md.
--
-- Game code reads these by name or tag (its answer through the master, 2026-12-12). A rebuilt hub (the stands and
-- leaderboard re-import, hub kit v2) must keep every one. Run it in Edit mode after Dev.run("hub"), in the world place
-- first, then in the dev place before telling game code the write is done. It changes nothing.
-- Game code then checks its Play log for "6 plots", "22 station prompts, 6 Sell pads" and the boards.

local CollectionService = game:GetService("CollectionService")

-- Edit-time counts in the dev place's Workspace.World.Surface, hub v1, 2026-12-12.
-- LF_Ground (786) is only reported: the hub kit v2 may change how many props carry it.
-- 2026-12-18 (fence levels): Expansion2 is gone from every plot (plot space tops out at 20), so 6 PlotExpansion
-- markers (was 12) and 4 ropes and 4 stakes a plot (was 8 and 8); today's fence carries the new tag PlotFence.
local BASELINE_TAGS: { [string]: number } = {
	StationPrompt = 24,
	StationNPC = 12,
	PlotOwnerSign = 6,
	PlotSpawn = 6,
	PlotDisplay = 6,
	PlotAnimalSpot = 72,
	PlotClaimPad = 6,
	PlotExpansion = 6,
	BiomeLanding = 1,
	BiomeMapRow = 0, -- 30 until 2026-12-19: the Dig Tower's biome map, removed with the tower
	ElevatorStop = 1,
}
local REPORT_ONLY_TAGS = { LF_Ground = 786 }
local STATIONS = {
	"Station1_Index", "Station2_Sell1", "Station3_Gear", "Station4_Codes", "Station5_Upgrade", "Station6_Sell2",
	"Station7_Leaderboards", "Station8_Pets", "Station9_Event", "Station10_Sell3", "Station11_Spare", "Station12_Rebirth",
}
local BIOMES = {
	"B01_BlossomValley", "B02_CrystalFalls", "B03_WaferCliffs", "B04_GlowCircuit", "B05_SudsySprings",
	"B06_EmberCore", "B07_UpsideOutback", "B08_StarSide", "B09_CheddarMoon", "B10_VoidIsles",
}

local lines: { string } = {}
local faults = 0
local function check(ok: boolean, what: string)
	if not ok then
		faults += 1
	end
	table.insert(lines, (ok and "  ok   " or "  FAIL ") .. what)
end

local world = workspace:FindFirstChild("World")
assert(world, "no Workspace.World: wrong place?")
local surface = world:FindFirstChild("Surface")
assert(surface, "no Workspace.World.Surface")

-- 1. Plots.
local plots = surface:FindFirstChild("Plots")
check(plots ~= nil, "Surface.Plots")
for i = 1, 6 do
	local plot = plots and plots:FindFirstChild("Plot" .. i)
	if not plot then
		check(false, "Plot" .. i .. " missing")
		continue
	end
	local spawn, sign, signText, grass, rope, stake = 0, 0, false, 0, 0, 0
	for _, d in ipairs(plot:GetDescendants()) do
		if CollectionService:HasTag(d, "PlotSpawn") and d:IsA("BasePart") then
			spawn += 1
		end
		if CollectionService:HasTag(d, "PlotOwnerSign") and d:IsA("BasePart") then
			sign += 1
			signText = signText or d:FindFirstChildWhichIsA("TextLabel", true) ~= nil
		end
		if d.Name == "Grass" and d:IsA("BasePart") then
			grass += 1
		end
		if string.match(d.Name, "^Expansion%d+Rope") then
			rope += 1
		end
		if string.match(d.Name, "^Expansion%d+Stake") then
			stake += 1
		end
	end
	check(
		plot:IsA("Model") and plot:GetAttribute("Plot") == i and spawn == 1 and sign == 1 and signText and grass == 1
			and rope == 4 and stake == 4,
		string.format(
			"Plot%d: %s, Plot=%s, PlotSpawn %d, PlotOwnerSign %d (TextLabel %s), Grass %d, ropes %d, stakes %d (want Model, %d, 1, 1 yes, 1, 4, 4)",
			i, plot.ClassName, tostring(plot:GetAttribute("Plot")), spawn, sign, tostring(signText), grass, rope, stake, i
		)
	)
end

-- 2. Tags in the Surface.
local tags: { [string]: number } = {}
for _, d in ipairs(surface:GetDescendants()) do
	for _, t in ipairs(CollectionService:GetTags(d)) do
		tags[t] = (tags[t] or 0) + 1
	end
end
for tag, want in pairs(BASELINE_TAGS) do
	check((tags[tag] or 0) == want, string.format("tag %s: %d (baseline %d)", tag, tags[tag] or 0, want))
end
for tag, was in pairs(REPORT_ONLY_TAGS) do
	table.insert(lines, string.format("  info tag %s: %d (was %d)", tag, tags[tag] or 0, was))
end
for tag, n in pairs(tags) do
	if BASELINE_TAGS[tag] == nil and REPORT_ONLY_TAGS[tag] == nil then
		table.insert(lines, string.format("  info new tag %s: %d", tag, n))
	end
end

-- 3. Stations: all twelve, every StationPrompt inside them.
local stations = surface:FindFirstChild("Stations")
check(stations ~= nil, "Surface.Stations")
local promptsInStations = 0
if stations then
	for _, name in ipairs(STATIONS) do
		check(stations:FindFirstChild(name) ~= nil, "station " .. name)
	end
	for _, d in ipairs(stations:GetDescendants()) do
		if CollectionService:HasTag(d, "StationPrompt") then
			promptsInStations += 1
		end
	end
end
check(
	promptsInStations == BASELINE_TAGS.StationPrompt,
	string.format("StationPrompt inside Stations: %d (baseline %d)", promptsInStations, BASELINE_TAGS.StationPrompt)
)

-- 4. The leaderboard and its three sockets.
local boards = stations and stations:FindFirstChild("Station7_Leaderboards")
local stand = boards and boards:FindFirstChild("LeaderboardStand")
check(stand ~= nil, "Station7_Leaderboards.LeaderboardStand")
for _, socket in ipairs({ "BoardMoney", "BoardDiggers", "BoardPlaytime" }) do
	local s = stand and stand:FindFirstChild(socket, true)
	check(s ~= nil and s:IsA("Attachment"), "leaderboard socket " .. socket .. " (Attachment)")
end

-- 5. Dig volumes and the bottom cap.
local markers = world:FindFirstChild("_Markers")
local volumes = 0
for _, name in ipairs({ "Surface", table.unpack(BIOMES) }) do
	local folder = markers and markers:FindFirstChild(name)
	local ok = folder ~= nil and folder:FindFirstChild("DigVolume") ~= nil
	if ok then
		volumes += 1
	else
		check(false, "_Markers." .. name .. ".DigVolume missing")
	end
end
check(volumes == 11, string.format("DigVolume markers: %d (want 11: Surface and B01-B10)", volumes))
local shared = world:FindFirstChild("Shared")
check(shared ~= nil and shared:FindFirstChild("BottomCap") ~= nil, "Shared.BottomCap")

table.insert(lines, 1, faults == 0 and "HUB CONTRACT OK" or string.format("HUB CONTRACT: %d FAIL", faults))
local report = table.concat(lines, "\n")
return report
