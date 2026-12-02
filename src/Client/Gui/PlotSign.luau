--!strict
-- Dig for Animals: Gui/PlotSign
-- Install: StarterPlayerScripts/Client/Gui/PlotSign (ModuleScript)
--
-- The plot's own signs (draft, round 8, 2026-12-02), in the GUI's paper-and-crate style:
--   owner    the sign by the gate (the world brief's owner sign, 8 x 3 studs): the owner's name on a band
--            in the plot's colour, what the plot earns and how full it is ("+118/s", "7/9"). A free plot
--            says so and how to claim it.
--   plaque   the podium's plaque (2.4 x 0.9 studs): BEST ANIMAL, in gold. The animal and its odds are on
--            its tag (AnimalTag, best = true).
-- SurfaceGuis sized in pixels per stud, on the part's front face (the side facing the pit, like the world's
-- own Sign_Front, which the game would replace with this). Renders what it is given; the server owns the
-- plots. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local PlotSign = {}

export type Owner = {
	name: string?, -- nil: the plot is free
	color: Color3, -- the plot's accent (flag and gate trim)
	income: string?, -- "+118/s"
	used: number?,
	capacity: number?,
}

local function surface(part: BasePart, name: string, pixelsPerStud: number): SurfaceGui
	local old = part:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pixelsPerStud
	gui.LightInfluence = 0.25
	gui.MaxDistance = 140
	gui.ResetOnSpawn = false
	gui.Adornee = part
	gui.Parent = part
	return gui
end

function PlotSign.owner(part: BasePart, data: Owner): SurfaceGui
	local gui = surface(part, "OwnerSign", 50) -- 8 x 3 studs: 400 x 150
	local free = data.name == nil
	local board = Kit.frame({ Name = "Board", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Color.Paper, Parent = gui })
	Kit.corner(board, 16)
	Kit.stroke(board, 6)
	local grain = Kit.tile("paper", 160, { ImageTransparency = 0.25, Parent = board })
	Kit.corner(grain, 16)
	local accent = if free then Color3.fromRGB(150, 150, 160) else data.color
	local band = Kit.frame({ Name = "Band", Size = UDim2.new(1, 0, 0, 72), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = board })
	Kit.corner(band, 16)
	Kit.gradient(band, accent:Lerp(Color3.new(1, 1, 1), 0.25), accent:Lerp(Color3.new(0, 0, 0), 0.15))
	local square = Kit.frame({ Name = "Square", Position = UDim2.new(0, 0, 1, -16), Size = UDim2.new(1, 0, 0, 16), BackgroundColor3 = accent:Lerp(Color3.new(0, 0, 0), 0.15), ZIndex = 2, Parent = band })
	local _ = square
	local studs = Kit.tile("stud", 36, { ImageTransparency = 0.6, ZIndex = 2, Parent = band })
	Kit.corner(studs, 16)
	local title = if free then "FREE PLOT" else `{string.upper(data.name or "")}'S PLOT`
	local titleText = Kit.text({ Name = "Title", Text = title, Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 0, 64), TextSize = 46, Font = "Display", Stroke = 4, ZIndex = 3, Parent = band })
	titleText.TextScaled = true
	Kit.new("UITextSizeConstraint", { MaxTextSize = 46, MinTextSize = 26, Parent = titleText })
	local facts = Kit.frame({ Name = "Facts", Position = UDim2.fromOffset(10, 78), Size = UDim2.new(1, -20, 1, -84), ZIndex = 2, Parent = board })
	local factList = Kit.list(facts, true, 26, "center")
	factList.VerticalAlignment = Enum.VerticalAlignment.Center
	if free then
		Kit.text({ Text = "Step on the pad to claim it!", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 30, Font = "Body", Color = Theme.Color.PaperInk, Stroke = 0, ZIndex = 3, Parent = facts })
	else
		local function fact(icon: string, text: string, color: Color3, order: number, font: string)
			local row = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = order, ZIndex = 3, Parent = facts })
			Kit.list(row, true, 6, "center")
			Kit.image(icon, { Size = UDim2.fromOffset(50, 50), LayoutOrder = 1, ZIndex = 4, Parent = row })
			Kit.text({ Text = text, Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 40, Font = font, Color = color, Stroke = 0, LayoutOrder = 2, ZIndex = 4, Parent = row })
		end
		fact("icon_coin", data.income or "+0/s", Color3.fromRGB(46, 150, 46), 1, "Body")
		local full = (data.used or 0) >= (data.capacity or math.huge)
		fact("icon_fence", `{data.used or 0}/{data.capacity or 0}`, if full then Color3.fromRGB(200, 60, 50) else Theme.Color.PaperInk, 2, "Display")
	end
	return gui
end

function PlotSign.plaque(part: BasePart): SurfaceGui
	local gui = surface(part, "Plaque", 100) -- 2.4 x 0.9 studs: 240 x 90
	local plate = Kit.frame({ Name = "Plate", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = gui })
	Kit.corner(plate, 12)
	Kit.stroke(plate, 5)
	Kit.gradient(plate, Color3.fromRGB(255, 236, 130), Color3.fromRGB(226, 160, 30))
	Kit.text({ Text = "BEST ANIMAL", Size = UDim2.fromScale(1, 1), TextSize = 36, Font = "Display", Color = Color3.fromRGB(110, 60, 20), Stroke = 0, ZIndex = 2, Parent = plate })
	return gui
end

return PlotSign
