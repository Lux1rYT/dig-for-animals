--!strict
-- Dig for Animals: Loader (ReplicatedFirst LocalScript)
-- Install: ReplicatedFirst/Loader (LocalScript), beside ReplicatedFirst/Gui: a copy of the seven GUI modules the loading
-- screen needs (Loading, Theme, Kit, Device, Motion, Assets, AssetMap; the Rojo projects map them from src/Client/Gui).
--
-- The first minute (Max's Saturday pick, 2026-12-18; the GUI chat's Gui/Loading): the loading screen is up from the
-- first frame, over the world, while the game loads and the player's save arrives; when both are in it says WELCOME
-- and shows PLAY!. PLAY! lifts it away and sets the player's LoadingDone attribute (this client only), which starts the
-- guide (GuideController). It never blocks play:
--   * if the screen cannot be built, Roblox's own loading screen stays and LoadingDone is set at once;
--   * a slow load ends at GameConfig.Loading.maxSeconds (the bar fills and PLAY! shows all the same);
--   * PLAY! not pressed within playWaitSeconds: the screen leaves by itself;
--   * GuideController starts anyway once the whole screen's time has passed, even if this script died.
-- Roblox's top bar (its menu and unibar buttons sat over the HOW TO PLAY board on phones) is off while the screen is up
-- and back on every way out.
-- Status: reviewed, not run (2026-12-18).

local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer

-- GameConfig.Loading's numbers; these copies are used only until GameConfig has reached this client (it is in
-- ReplicatedStorage, which arrives after ReplicatedFirst), so the screen never waits for it.
local L: { [string]: any } = { minSeconds = 2, maxSeconds = 25, tipSeconds = 4, playWaitSeconds = 30 }
task.spawn(function()
	local shared = ReplicatedStorage:WaitForChild("Game", 30)
	local module = shared and shared:WaitForChild("GameConfig", 30)
	if module and module:IsA("ModuleScript") then
		local ok, config = pcall(require, module)
		if ok and type(config) == "table" and type((config :: any).Loading) == "table" then
			for key, value in (config :: any).Loading do
				L[key] = value
			end
		end
	end
end)

-- Roblox's top bar: SetCore errors until the CoreScripts have registered it, so this retries; each try reads the latest
-- wish, so the last call wins.
local topbarOn = false
local function applyTopbar()
	for _ = 1, 25 do
		if pcall(StarterGui.SetCore, StarterGui, "TopbarEnabled", topbarOn) then
			return
		end
		task.wait(0.2)
	end
end

local function finished()
	player:SetAttribute("LoadingDone", true) -- this client only: GuideController waits for it
	topbarOn = true
	task.spawn(applyTopbar)
end

local gui = Instance.new("ScreenGui")
gui.Name = "Loading"
gui.ScreenInsets = Enum.ScreenInsets.None -- the picture fills the screen; Loading keeps its words in the safe area itself
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 100 -- over the HUD (and the guide)

local ok, screen, Loading, Device, Assets = pcall(function()
	local folder = ReplicatedFirst:WaitForChild("Gui", 10)
	assert(folder, "ReplicatedFirst.Gui is missing")
	local loading = require(folder:WaitForChild("Loading", 10) :: ModuleScript) :: any
	local device = require(folder:WaitForChild("Device", 10) :: ModuleScript) :: any
	local assets = require(folder:WaitForChild("Assets", 10) :: ModuleScript) :: any
	gui.Parent = player:WaitForChild("PlayerGui")
	return loading.new(gui), loading, device, assets
end)
if not ok or not screen then
	warn("[Loader] the loading screen failed (Roblox's own stays):", screen)
	gui:Destroy()
	finished()
	return
end
ReplicatedFirst:RemoveDefaultLoadingScreen()
task.spawn(applyTopbar)
Device.Watch(function()
	screen.layout(Device.Profile(gui))
end, { gui })

-- its own pictures first, so it never shows empty plates (the backdrop only once Max has uploaded it); then every other
-- uploaded GUI sheet while the screen is up, so the first open of the Index, the shops or My Animals draws its pictures
-- at once (Max's phone test, 2026-12-18). Neither waits the bar.
task.spawn(function()
	local function preload(sheets: { string })
		local probes = {}
		for _, sheet in sheets do
			local id = Assets.Ids[sheet]
			if id then
				local probe = Instance.new("ImageLabel")
				probe.Image = id
				table.insert(probes, probe)
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(probes)
		end)
	end
	local first = { "loading_backdrop", "atlas_icons", "atlas_shovels" }
	preload(first)
	local rest = {}
	for sheet in Assets.Ids do
		if not table.find(first, sheet) then
			table.insert(rest, sheet)
		end
	end
	table.sort(rest)
	preload(rest)
end)

-- the bar: it eases toward each stage (the place loaded, then the save), never jumps; full at maxSeconds whatever
local function dataReady(): boolean
	return player:GetAttribute("DataReady") == true
end
local start, shown = os.clock(), 0
while true do
	local elapsed = os.clock() - start
	local target = if not game:IsLoaded() then 0.45 elseif not dataReady() then 0.85 else 1
	if elapsed >= L.maxSeconds then
		target = 1
	end
	shown += (target - shown) * 0.08
	local tipIndex = (math.floor(elapsed / L.tipSeconds) % #Loading.TIPS) + 1
	screen.set({ progress = shown, tip = Loading.TIPS[tipIndex], done = false })
	if target == 1 and elapsed >= L.minSeconds and shown > 0.985 then
		break
	end
	task.wait(1 / 30)
end

-- WELCOME (BACK) and PLAY!; with no tap for playWaitSeconds the screen leaves by itself
local dives = player:GetAttribute("Dives")
local returning = type(dives) == "number" and dives > 0 -- the "first throw banked" test GuideMath uses
screen.set({
	progress = 1,
	done = true,
	name = player.DisplayName,
	returning = returning,
	tip = Loading.TIPS[math.random(#Loading.TIPS)],
})
local pressed = false
local connection = screen.play.Activated:Connect(function()
	pressed = true
end)
local waitStart = os.clock()
while not pressed and os.clock() - waitStart < L.playWaitSeconds do
	task.wait(0.1)
end
connection:Disconnect()
screen.hide()
finished()
task.delay(1, function()
	gui:Destroy()
end)
