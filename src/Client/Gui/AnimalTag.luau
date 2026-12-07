--!strict
-- Dig for Animals: Gui/AnimalTag
-- Install: StarterPlayerScripts/Client/Gui/AnimalTag (ModuleScript)
--
-- The tag over an animal on a plot (draft, round 8, 2026-12-02): its name in its rarity's colour (the
-- mutation first, the game's own naming: "Golden Fox") and what it earns ("+12/s"). Rare ones (Epic and up)
-- get a star; the best animal, on the plot's podium, gets a gold BEST! ribbon and its odds ("1 in 340").
-- A BillboardGui sized in screen pixels, so it reads the same on every device (text 14 px or more; the
-- phone rule is 12); it hides behind walls (no AlwaysOnTop) and beyond 35 studs (the best one 90), so a
-- full plot of 12 does not fill the screen from the path (190-pixel tags at 70 studs overlapped on the
-- iPhone 7 capture; now about 130 pixels). Renders what new() is given; the server places
-- the animals. Not wired into the game yet.

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local AnimalTag = {}

export type Data = {
	name: string, -- with the mutation first: "Golden Fox"
	rarity: string,
	income: string, -- "+12/s"
	best: boolean?, -- the podium animal
	oneIn: string?, -- "1 in 340" (best only)
}

local RARE = { Epic = true, Legendary = true, Mythic = true, Secret = true, Divine = true, Celestial = true }

-- part: the animal's root part; height: studs from the part's centre to the animal's top
function AnimalTag.new(part: BasePart, height: number, data: Data): BillboardGui
	local best = data.best == true
	local rarity = Theme.Rarity[data.rarity] or Theme.Rarity.Common
	local bill = Instance.new("BillboardGui")
	bill.Name = "AnimalTag"
	bill.Adornee = part
	-- a wide canvas (the pill sizes itself; a 160-pixel canvas cut "MUDDY BUNNY"), lifted by half its height
	-- so the pill's lower edge sits just over the animal (centred there, ears hid the income line)
	-- round 26: wider for a long name ("TITAN RAINBOW ALBINO CROCODILE" needs more than 260)
	local nameW = Kit.textWidth(string.upper(data.name), 16, "Display") + (if RARE[data.rarity] then 22 else 0)
	bill.Size = UDim2.fromOffset(math.max(260, math.ceil(nameW) + 44), if best then 80 else 46)
	bill.SizeOffset = Vector2.new(0, 0.5)
	bill.StudsOffsetWorldSpace = Vector3.new(0, height + (if best then 0.8 else 0.5), 0)
	bill.LightInfluence = 0
	-- 35 studs: the animals round you; farther tags rose under the HUD's top buttons on a phone
	bill.MaxDistance = if best then 90 else 35
	bill.AlwaysOnTop = false
	bill.ResetOnSpawn = false
	bill.ClipsDescendants = false

	local holder = Kit.frame({ Name = "Holder", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 1), Parent = bill })
	local listY = Kit.list(holder, false, 2, "center")
	listY.VerticalAlignment = Enum.VerticalAlignment.Bottom

	if best then
		local ribbon = Kit.tag({ Text = "BEST!", Swatch = "Yellow", Position = UDim2.new(), Rotation = -4, TextSize = 17, Height = 26, ZIndex = 4, Parent = holder })
		ribbon.LayoutOrder = 1
	end

	-- the pill: a dark plate with an edge in the rarity's colour
	local pill = Kit.frame({ Name = "Pill", Size = UDim2.fromOffset(0, if best then 46 else 42), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.Color.BodyBottom, BackgroundTransparency = 0.18, LayoutOrder = 2, ZIndex = 2, Parent = holder })
	Kit.corner(pill, 10)
	Kit.stroke(pill, if best or RARE[data.rarity] then 2.5 else 2, if best then Theme.Color.Coin else rarity:Lerp(Color3.new(1, 1, 1), 0.2))
	Kit.padding(pill, 9, 2, 9, 2)
	local lines = Kit.frame({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, ZIndex = 3, Parent = pill })
	Kit.list(lines, false, 0, "center")
	local nameRow = Kit.frame({ Size = UDim2.fromOffset(0, 21), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, ZIndex = 3, Parent = lines })
	Kit.list(nameRow, true, 4, "center")
	if RARE[data.rarity] then
		Kit.text({ Name = "Star", Text = "★", Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 15, Font = "Body", Color = Theme.Color.Coin, Stroke = 2, LayoutOrder = 1, ZIndex = 4, Parent = nameRow })
	end
	Kit.text({ Name = "Name", Text = string.upper(data.name), Size = UDim2.new(0, 0, 1, 0), AutoX = true, TextSize = 16, Font = "Display", Color = rarity:Lerp(Color3.new(1, 1, 1), 0.35), Stroke = 2, LayoutOrder = 2, ZIndex = 4, Parent = nameRow })
	local facts = `<font color="#A0FA78">{data.income}</font>`
	if best and data.oneIn then
		facts ..= `   <font color="#FFD648">{data.oneIn}</font>`
	end
	Kit.text({ Name = "Facts", Text = facts, Size = UDim2.fromOffset(0, 18), AutoX = true, TextSize = 14, Font = "Body", Stroke = 2, Rich = true, LayoutOrder = 2, ZIndex = 4, Parent = lines })

	bill.Parent = part
	return bill
end

return AnimalTag
