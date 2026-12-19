--!strict
-- Dig for Animals: OfflineScreen
-- Install: StarterPlayerScripts/Client/Controllers/OfflineScreen (ModuleScript)
--
-- Two pieces from the GUI chat's art/ui/offline/WIRING.md (Max approved the sample art/ui/offline/sample_offline.jpg,
-- "Build it", 2026-12-18):
--   * WELCOME BACK (Gui/Offline): once per join, after the loading screen has gone, a returning player who was paid
--     offline coins sees the panel with the amount and the time away. The server paid the coins when the profile
--     loaded (IncomeService.PayOffline; the OfflineCoins and OfflineSeconds attributes), so CLAIM! only closes the
--     panel and flies coins to the HUD's coin counter: no remote. It replaces HudController's old banner line.
--   * The leave line (Gui/LeaveLine): "YOU EARN COINS WHILE OFFLINE!" above and below the Roblox menu while it is open
--     (GuiService.MenuOpened / MenuClosed), the hours from GameConfig.Income.offlineMaxSeconds. Nothing to tap.
-- The panel has no paid "x5" button: decision Q6 says coins are never bought with Robux.
-- Status: reviewed, not run (2026-12-18).

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Game"):WaitForChild("GameConfig")) :: any
local Ui = require(script.Parent.Ui)
local PanelManager = require(script.Parent.PanelManager)
local HudScreen = require(script.Parent.HudScreen)

local Gui = script.Parent.Parent:WaitForChild("Gui")
local Kit = require(Gui:WaitForChild("Kit")) :: any
local Device = require(Gui:WaitForChild("Device")) :: any
local Motion = require(Gui:WaitForChild("Motion")) :: any
local Offline = require(Gui:WaitForChild("Offline")) :: any
local LeaveLine = require(Gui:WaitForChild("LeaveLine")) :: any

local OfflineScreen = {}

local player = Players.LocalPlayer

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	if value == nil then
		return default
	end
	return value
end

-- "12 min", "1 h", "1 h 12 min"
local function awayText(seconds: number): string
	local m = math.max(1, math.floor(seconds / 60))
	if m < 60 then
		return `{m} min`
	end
	return if m % 60 == 0 then `{m // 60} h` else `{m // 60} h {m % 60} min`
end

-- The loading screen is gone (ReplicatedFirst/Loader sets LoadingDone), or its whole time has passed (it died).
local function loadingUp(started: number): boolean
	local L = GameConfig.Loading
	local cap = L.maxSeconds + L.playWaitSeconds + L.guideSlackSeconds
	return player:GetAttribute("LoadingDone") ~= true and os.clock() - started < cap
end

local function startLeaveLine(playerGui: Instance)
	local leaveGui = Instance.new("ScreenGui")
	leaveGui.Name = "LeaveLine"
	leaveGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets -- under Roblox's top-bar buttons
	leaveGui.DisplayOrder = 95 -- over the HUD
	leaveGui.ResetOnSpawn = false
	leaveGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	leaveGui.Parent = playerGui
	local leave = LeaveLine.new(leaveGui)
	leave.set({ maxSeconds = GameConfig.Income.offlineMaxSeconds })
	Device.Watch(function()
		leave.layout(Device.Profile(leaveGui))
	end, { leaveGui })
	GuiService.MenuOpened:Connect(leave.show)
	GuiService.MenuClosed:Connect(leave.hide)
end

local function startWelcome(playerGui: Instance)
	-- the panel's gui, like the shops' (ShopScreens.makeScreen): on only while the panel is open
	local gui = Ui.screen("OfflineStyled", 10)
	Ui.panelInsets(gui, Device)
	local panel = Offline.new(gui)
	panel.root.Visible = false
	gui.Enabled = false
	panel.root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not panel.root.Visible then
			gui.Enabled = false
		end
	end)
	Device.Watch(function()
		panel.layout(Device.Profile(gui))
	end, { gui })
	PanelManager.TrackGui("Offline", gui, function()
		panel.close()
	end)
	panel.closeButton.Activated:Connect(function()
		panel.close()
	end)

	-- the coin flight's layer: a see-through full-screen frame over the HUD (Motion.fly works in screen pixels)
	local flyGui = Instance.new("ScreenGui")
	flyGui.Name = "OfflineFly"
	flyGui.ScreenInsets = Enum.ScreenInsets.None
	flyGui.DisplayOrder = 12
	flyGui.ResetOnSpawn = false
	flyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	flyGui.Parent = playerGui
	local flyLayer = Instance.new("Frame")
	flyLayer.Name = "Fly"
	flyLayer.BackgroundTransparency = 1
	flyLayer.Size = UDim2.fromScale(1, 1)
	flyLayer.Parent = flyGui

	panel.claim.Activated:Connect(function()
		local coin = panel.coin
		local from = coin.AbsolutePosition + coin.AbsoluteSize / 2
		panel.close()
		local hud = HudScreen.Hud()
		local target = hud and hud.targets and hud.targets.coins and hud.targets.coins.icon
		if not target then
			return
		end
		Motion.fly({
			layer = flyLayer,
			from = from,
			target = target,
			image = "icon_coin",
			count = 4,
			onLand = function(i: number, _n: number)
				Kit.sound("land", math.min(1 + 0.12 * (i - 1), 2.2))
				Motion.bump(target, 1.25)
			end,
		})
	end)

	local shown = false
	local function welcome()
		local paid = attr("OfflineCoins", 0)
		if shown or type(paid) ~= "number" or paid <= 0 then
			return
		end
		shown = true
		panel.set({ coins = "+" .. Ui.number(paid), away = `Your animals earned this in {awayText(attr("OfflineSeconds", 0))}.` })
		gui.Enabled = true
		panel.layout(Device.Profile(gui))
		panel.open()
	end

	-- once per join, after the loading screen (a returning player sees WELCOME BACK there first, then this)
	task.spawn(function()
		local started = os.clock()
		while loadingUp(started) do
			task.wait(0.25)
		end
		welcome()
		if not shown then
			-- the pay can land a moment after the screen has gone (the profile loads late)
			local connection
			connection = player:GetAttributeChangedSignal("OfflineCoins"):Connect(function()
				welcome()
				if shown and connection then
					connection:Disconnect()
				end
			end)
			task.delay(30, function()
				if connection then
					connection:Disconnect() -- later than this is not "welcome back"
				end
			end)
		end
	end)
end

function OfflineScreen.Start()
	local playerGui = player:WaitForChild("PlayerGui")
	local ok, err = pcall(startLeaveLine, playerGui)
	if not ok then
		warn("[OfflineScreen] the leave line could not start: " .. tostring(err))
	end
	ok, err = pcall(startWelcome, playerGui)
	if not ok then
		warn("[OfflineScreen] the welcome back panel could not start: " .. tostring(err))
	end
end

return OfflineScreen
