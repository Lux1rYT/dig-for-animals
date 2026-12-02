--!strict
-- Dig for Animals: Gui/Device
-- Install: StarterPlayerScripts/Client/Gui/Device (ModuleScript)
--
-- Which layout family the screen gets (phone, tablet, desktop, tv) and how big the GUI is
-- drawn. Layout family and input are separate (vault: "Responsive UI for Phone Tablet
-- Console and PC"): phone = touch and a short side under 520 px; tablet = other touch or a
-- Small display; tv = a Large display.
--
-- Two scales, both "pixels per design unit":
--   hud   - the HUD is designed for a 400-unit-tall safe area (phone first) and grows on
--           bigger screens up to a cap, so phone buttons stay at 48 px or more.
--   panel - every panel is 430 units tall (Theme.Size.panelHeight). Phones fill the
--           height (the panel gui ignores the top bar there), bigger screens leave a margin.
--           The panel's width in units follows the screen's shape, between 780 and 1000.
-- Status: drafts (2026-12-01); the numbers were checked on the preview captures, not on a phone.

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Device = {}

export type Kind = "phone" | "tablet" | "desktop" | "tv"
export type Profile = {
	kind: Kind,
	touch: boolean,
	viewport: Vector2,
	hud: number,
	panel: number,
	panelWidth: number,
	panelHeight: number, -- 430 on phones; taller on tall screens (more rows of cards)
	-- Studio preview only: pixels the top bar would take. In the game the HUD's
	-- CoreUISafeInsets gui already starts under the top bar, so this stays 0.
	insetTop: number?,
}

Device.PhoneShortSide = 520
Device.PanelHeight = 430
Device.PanelWidthMin = 780
Device.PanelWidthMax = 1000

local forced: Kind? = nil

-- The preview forces a family so a desktop Studio window can show the phone layout.
function Device.Force(kind: Kind?)
	forced = kind
end

function Device.KindOf(viewport: Vector2, touch: boolean, display: Enum.DisplaySize?): Kind
	if forced then
		return forced
	end
	local short = math.min(viewport.X, viewport.Y)
	if display == Enum.DisplaySize.Large then
		return "tv"
	elseif touch and short < Device.PhoneShortSide then
		return "phone"
	elseif touch or display == Enum.DisplaySize.Small then
		return "tablet"
	end
	return "desktop"
end

-- safe: the size of the area the HUD lives in (its ScreenGui's AbsoluteSize).
function Device.HudScale(kind: Kind, safe: Vector2): number
	if kind == "phone" then
		return math.clamp(math.min(safe.Y / 400, safe.X / 720), 0.7, 1)
	end
	-- bigger screens: grow with the height, but stop early (a desktop HUD the size of a
	-- tablet's reads as clumsy; first capture 2026-12-01 at 1.3 ran off a 753 px window)
	local cap = if kind == "tablet" then 1.2 elseif kind == "tv" then 1.5 else 1.12
	return math.clamp(math.min(safe.Y / 480, safe.X / 860), 0.8, cap)
end

-- How tall a panel is in units: phones always 430; elsewhere the panel fills about 86% of
-- the height at its scale, up to 620 (a 4:3 tablet showed one row of shovels at 430).
function Device.PanelHeightFor(kind: Kind, area: Vector2, scale: number): number
	if kind == "phone" then
		return Device.PanelHeight
	end
	return math.floor(math.clamp(area.Y * 0.86 / scale, Device.PanelHeight, 620))
end

-- area: the size of the area a panel can use (its ScreenGui's AbsoluteSize).
function Device.PanelScale(kind: Kind, area: Vector2): (number, number)
	local scale: number
	if kind == "phone" then
		scale = area.Y * 0.95 / Device.PanelHeight
	else
		local cap = if kind == "tablet" then 1.3 elseif kind == "tv" then 1.6 else 1.4
		scale = math.min(area.Y * 0.84 / Device.PanelHeight, area.X * 0.92 / 900, cap)
	end
	scale = math.max(scale, 0.6)
	local width = math.clamp(area.X * 0.96 / scale, Device.PanelWidthMin, Device.PanelWidthMax)
	-- a very narrow screen: shrink rather than spill off the sides
	if width * scale > area.X * 0.98 then
		scale = area.X * 0.98 / width
	end
	return scale, width
end

function Device.Profile(gui: ScreenGui?): Profile
	local camera = Workspace.CurrentCamera
	local viewport = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	local touch = UserInputService.TouchEnabled
	local kind = Device.KindOf(viewport, touch, GuiService.ViewportDisplaySize)
	local area = if gui and gui.AbsoluteSize.X > 0 then gui.AbsoluteSize else viewport
	local panel, width = Device.PanelScale(kind, area)
	return {
		kind = kind,
		touch = touch or kind == "phone" or kind == "tablet",
		viewport = viewport,
		hud = Device.HudScale(kind, area),
		panel = panel,
		panelWidth = width,
		panelHeight = Device.PanelHeightFor(kind, area, panel),
	}
end

-- Calls fn now and whenever the screen size, display size or preferred input changes, and
-- when any of the given guis changes size. Pass the guis: a disabled ScreenGui keeps its old
-- AbsoluteSize until it is shown, so a layout keyed only to the camera can use stale sizes
-- (seen in the preview, 2026-12-01).
function Device.Watch(fn: () -> (), guis: { ScreenGui }?): () -> ()
	local connections: { RBXScriptConnection } = {}
	local pending = false
	local function schedule()
		if pending then
			return
		end
		pending = true
		task.defer(function()
			pending = false
			fn()
		end)
	end
	local camera = Workspace.CurrentCamera
	if camera then
		table.insert(connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(schedule))
	end
	table.insert(connections, GuiService:GetPropertyChangedSignal("ViewportDisplaySize"):Connect(schedule))
	table.insert(connections, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(schedule))
	for _, gui in guis or {} do
		table.insert(connections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule))
	end
	fn()
	return function()
		for _, c in connections do
			c:Disconnect()
		end
	end
end

return Device
