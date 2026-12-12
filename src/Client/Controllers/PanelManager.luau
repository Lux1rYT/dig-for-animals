--!strict
-- Dig for Animals: PanelManager (client)
-- Install: StarterPlayerScripts/Client/Controllers/PanelManager (ModuleScript)
--
-- S3 of the game scripting plan (section 5.1, "a panel manager"; 2026-12-07): one panel at a time. Every panel the
-- game opens is tracked here, the greybox ones (Panel.new: the shop and rebirth until S3b) and the GUI chat's styled
-- ones (Settings, Odds, Index, MY ANIMALS, the Sell stand). When one opens, every other open panel closes. The styled
-- HUD reads AnyOpen and Changed: on touch screens it hides under an open panel (GameConfig.Gui).
-- A panel is tracked by three things: a function that says whether it is open, one that closes it, and a signal that
-- fires when that may have changed (a frame's Visible, a gui's Enabled). Decides nothing on the server.
-- Status: reviewed, not run.

local PanelManager = {}

type Entry = { name: string, isOpen: () -> boolean, close: () -> (), was: boolean }

local entries: { Entry } = {}
local changed = Instance.new("BindableEvent")

-- Fires (name, open) when a tracked panel opens or closes.
PanelManager.Changed = changed.Event

local function closeOthers(keep: Entry)
	for _, other in entries do
		if other ~= keep and other.isOpen() then
			local ok, err = pcall(other.close)
			if not ok then
				warn(`[PanelManager] could not close {other.name}: {err}`)
			end
		end
	end
end

function PanelManager.Track(name: string, isOpen: () -> boolean, close: () -> (), signal: RBXScriptSignal)
	local entry: Entry = { name = name, isOpen = isOpen, close = close, was = isOpen() }
	table.insert(entries, entry)
	signal:Connect(function()
		local now = isOpen()
		if now == entry.was then
			return
		end
		entry.was = now
		if now then
			closeOthers(entry)
		end
		changed:Fire(name, now)
	end)
end

-- A styled panel that lives in a ScreenGui of its own, on while the panel is open (the kit's backdrop follows the
-- gui's Enabled): open = the gui is on.
function PanelManager.TrackGui(name: string, gui: ScreenGui, close: () -> ())
	PanelManager.Track(name, function(): boolean
		return gui.Enabled
	end, close, gui:GetPropertyChangedSignal("Enabled"))
end

-- A greybox Panel (a Frame shown or hidden).
function PanelManager.TrackFrame(name: string, frame: GuiObject)
	PanelManager.Track(name, function(): boolean
		return frame.Visible
	end, function()
		frame.Visible = false
	end, frame:GetPropertyChangedSignal("Visible"))
end

function PanelManager.AnyOpen(): boolean
	for _, entry in entries do
		if entry.isOpen() then
			return true
		end
	end
	return false
end

-- The names of the panels open now (for tests and the guide).
function PanelManager.Open(): { string }
	local out = {}
	for _, entry in entries do
		if entry.isOpen() then
			table.insert(out, entry.name)
		end
	end
	return out
end

function PanelManager.CloseAll()
	for _, entry in entries do
		if entry.isOpen() then
			pcall(entry.close)
		end
	end
end

return PanelManager
