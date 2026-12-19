# Player list, leave line and welcome back: wiring for game code

From the GUI chat, 2026-12-18. Max approved the sample `art/ui/offline/sample_offline.jpg` ("Build it").
Status: these snippets are reviewed, not run. The GUI modules are built; the Check run in the UI preview place is
still to come.

The GUI side is two modules:
- `src/Client/Gui/Offline.luau`: the WELCOME BACK panel, rebuilt.
- `src/Client/Gui/LeaveLine.luau`: the line shown over the Roblox menu, new.

The three pieces below are game code's. The GUI chat doesn't edit Controllers, Server, Shared or GameConfig.

## 1. Player list: Coins, Rebirths, Time (server)

The vendor Currency module makes `leaderstats` with Coins (`GameConfig.Currencies.Coins.leaderstat = true`). Add
the two new values after Coins: the player list shows the stats in the order they are added, and it ranks by the
first, so Coins stays the sort key.

```lua
-- Player list (Max, 2026-12-18): Coins (Currency), then Rebirths and Time.
local function playtime(seconds: number): string
	local m = math.floor(seconds / 60)
	if m < 60 then
		return `{m}m`
	end
	local h = m // 60
	if h < 24 then
		return `{h}h {m % 60}m`
	end
	return `{h // 24}d {h % 24}h`
end

local function addListStats(player: Player, profile: any)
	local folder = player:WaitForChild("leaderstats", 10)
	if not folder or not player.Parent then
		return
	end
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Value = profile.Data.Rebirth.Count
	rebirths.Parent = folder
	player:GetAttributeChangedSignal("Rebirths"):Connect(function()
		rebirths.Value = player:GetAttribute("Rebirths") or 0
	end)
	local time = Instance.new("StringValue")
	time.Name = "Time"
	time.Value = playtime(profile.Data.Play.ActiveSeconds or 0)
	time.Parent = folder
end
-- and once a minute (the existing ActivityService loop is a good place):
--     time.Value = playtime(profile.Data.Play.ActiveSeconds)
```

Note on Time: `Play.ActiveSeconds` stops counting at `ActiveTime.dailyCapMinutes` (180 a day). Heavy players would
show less than they really played. An uncapped total in the Play slice would read truer here. That's your call; the
Dig Cup board can keep the capped one.

## 2. The leave line (client)

```lua
local GuiService = game:GetService("GuiService")
local LeaveLine = require(Gui.LeaveLine)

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
```

Roblox draws its menu over the game. The line sits above and below the menu panel, with nothing to tap.

## 3. Welcome back (client)

Today `HudController`'s `welcome()` shows a Banner line. Instead, open the panel once per join, after the loading
screen has gone (a returning player sees WELCOME BACK on the loading screen first, then this). The server already paid
the coins at join (`IncomeService.PayOffline`), so CLAIM! only closes the panel and flies coins to the counter. No new
remote is needed.

```lua
local Offline = require(Gui.Offline)
local offlineGui = -- a ScreenGui like the other panels' (DeviceSafeInsets, the panels' DisplayOrder)
local offline = Offline.new(offlineGui)

local function awayText(seconds: number): string
	local m = math.max(1, math.floor(seconds / 60))
	if m < 60 then
		return `{m} min`
	end
	return if m % 60 == 0 then `{m // 60} h` else `{m // 60} h {m % 60} min`
end

local shown = false
local function welcome()
	local paid = attr("OfflineCoins", 0)
	if paid <= 0 or shown then
		return
	end
	shown = true
	offline.set({ coins = "+" .. Ui.number(paid), away = `Your animals earned this in {awayText(attr("OfflineSeconds", 0))}.` })
	-- open it the way the other Kit panels open (the HUD hides under it on touch, the blur shows)
	offline.layout(Device.Profile(offlineGui))
	offline.open()
end

offline.claim.Activated:Connect(function()
	local c = offline.coin
	local from = c.AbsolutePosition + c.AbsoluteSize / 2
	offline.close()
	Motion.fly({
		layer = fxLayer, -- the full-screen see-through layer the Reveal coin flight uses
		from = from,
		target = hudCoinIcon, -- the HUD's coin counter icon
		image = "icon_coin",
		count = 4,
		onLand = function()
			Motion.bump(hudCoinIcon, 1.25)
		end,
	})
end)
offline.closeButton.Activated:Connect(offline.close)
```

The panel has no paid "x5" button: decision Q6 says coins are never bought with Robux.

Offline pay is `GameConfig.Income`: `offlineShare` 0.05, `offlineMaxSeconds` 2 h, `offlineMinSeconds` 60. The amounts
will be small. Raising them is Max's call, and the change goes in config.
