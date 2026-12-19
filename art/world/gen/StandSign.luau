--!strict
-- Dig for Animals: art/ui/stands/StandSign.luau
-- GUI chat, 2026-12-18. Status: reviewed, not run.
--
-- A hub stand's name sign and its "what it's for" line, in the GUI's dig-site style: a wooden plank with nails and a
-- white Luckiest Guy title in an ink outline (Kit.sign's look), and under it a tunnel-brown band with the line in
-- Fredoka One. It is a plain SurfaceGui built once in the place by the world chat: no module to require, no image
-- ids, no client code. The values are Theme.luau's, copied here so the file stands alone.
--
-- Use (the command bar, or the world chat's own build script):
--   local S = <the table this file returns>
--   S.sign(board, Enum.NormalId.Front, "SELL", "Animals for coins", S.ACCENT.Sell)
--   S.sign(nameBoard, Enum.NormalId.Front, "SELL", nil, nil) -- a name board alone
--   S.sign(lineBoard, Enum.NormalId.Front, nil, "Animals for coins", S.ACCENT.Sell) -- the line on its own board
-- board is a flat part (the wooden board itself); the sign fills the chosen face. Running it again on the same
-- face replaces the SurfaceGui it made before (named "StandSign_<Face>") and nothing else.
--
-- The four stands:
--   StationId   title        line (short: best on phones)     line (long)                      accent
--   Sell1..3    SELL         Animals for coins                Sell your animals for coins      Sell
--   Upgrade     UPGRADES     Shovels and gear                 Shovels, gear and upgrades       Upgrade
--   Rebirth     REBIRTH      Reset for more coins             Reset to earn more coins         Rebirth
--   Index       INDEX        Animals you found                Every animal you have found      Index
-- "Shovels and gear" is true once the Upgrade stand also opens the shovels (see the GUI chat's note to the master
-- chat). Until then the line is "Backpack, habitat and fence".
--
-- Sizes. A board with both parts: the title plank takes the top 62% of its height, the line the bottom 34%.
-- On the smallest phone (Galaxy A16, 360 px tall, field of view 70) one stud is 257 / d pixels, d being the camera's
-- distance in studs (the camera sits about 12 studs behind the player). Text needs 12 px, so text reads up to
--   d = 21 x the text's height in studs.
-- The title's text is 0.55 of the plank's height, the line's 0.5 of its band. Some sizes:
--   board 12 x 5 studs   title 1.7 studs: reads to 36 studs    line 0.85 studs: reads to 18 studs
--   board 14 x 7 studs   title 2.4 studs: reads to 50 studs    line 1.2 studs: reads to 25 studs
--   a name board 12 x 4 studs alone: title 2.2 studs: reads to 46 studs
-- Measured in Studio (2026-12-18, two 12 x 5 boards, 48 px a stud): title 81 px = 1.69 studs, line 42 px = 0.875
-- studs. A 27-letter line ("Sell your animals for coins") is 453 px in a 515 px band, so it keeps its full height
-- on a board 12 studs wide; a longer line, or a narrower board, shrinks to fit the band's width.

local INK = Color3.fromRGB(34, 22, 30)
local WHITE = Color3.new(1, 1, 1)
local WOOD_TOP = Color3.fromRGB(232, 172, 106)
local WOOD_BOTTOM = Color3.fromRGB(184, 118, 64)
local WOOD_LIP = Color3.fromRGB(122, 72, 38)
local NAIL = Color3.fromRGB(96, 92, 104)
local BAND_TOP = Color3.fromRGB(66, 47, 37)
local BAND_BOTTOM = Color3.fromRGB(41, 29, 24)
local PAPER = Color3.fromRGB(252, 240, 214)
local DISPLAY = Font.new("rbxasset://fonts/families/LuckiestGuy.json")
local BODY = Font.new("rbxasset://fonts/families/FredokaOne.json")

-- the line's colour per stand (the GUI's button colours: green sells, blue upgrades, purple is the rebirth's)
local ACCENT = {
	Sell = Color3.fromRGB(140, 238, 74),
	Upgrade = Color3.fromRGB(102, 204, 255),
	Rebirth = Color3.fromRGB(206, 128, 255),
	Index = Color3.fromRGB(255, 238, 100),
}

local function make(class: string, props: { [string]: any }, parent: Instance?): any
	local inst: any = Instance.new(class)
	for key, value in props do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function corner(parent: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function outline(parent: Instance, thickness: number)
	make("UIStroke", { Color = INK, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function frame(props: { [string]: any }, parent: Instance): Frame
	props.BorderSizePixel = 0
	if props.BackgroundColor3 == nil then
		props.BackgroundColor3 = WHITE
	end
	return make("Frame", props, parent)
end

-- text that fills its box up to maxSize pixels, in an ink outline
local function words(text: string, font: Font, color: Color3, maxSize: number, props: { [string]: any }, parent: Instance): TextLabel
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	props.Text = text
	props.FontFace = font
	props.TextColor3 = color
	props.TextScaled = true
	props.TextWrapped = false
	local label: TextLabel = make("TextLabel", props, parent)
	make("UITextSizeConstraint", { MinTextSize = 8, MaxTextSize = maxSize }, label)
	make("UIStroke", { Color = INK, Thickness = math.max(2, maxSize * 0.075), ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, LineJoinMode = Enum.LineJoinMode.Round }, label)
	return label
end

local function faceSize(part: BasePart, face: Enum.NormalId): (number, number)
	local size = part.Size
	if face == Enum.NormalId.Front or face == Enum.NormalId.Back then
		return size.X, size.Y
	elseif face == Enum.NormalId.Left or face == Enum.NormalId.Right then
		return size.Z, size.Y
	end
	return size.X, size.Z
end

local function standSign(part: BasePart, face: Enum.NormalId, title: string?, line: string?, accent: Color3?): SurfaceGui
	assert(title or line, "standSign: give a title, a line or both")
	local name = "StandSign_" .. face.Name
	local old = part:FindFirstChild(name)
	if old and old:IsA("SurfaceGui") then
		old:Destroy()
	end
	local widthStuds, heightStuds = faceSize(part, face)
	-- Roblox draws text at 100 px at most: the title plank is kept about 150 px tall (its text 83 px), a band alone
	-- about 110 px
	local leadStuds = if title then heightStuds * (if line then 0.62 else 1) else heightStuds
	local pps = math.clamp(math.floor((if title then 150 else 110) / leadStuds), 12, 50)
	local W, H = math.floor(widthStuds * pps), math.floor(heightStuds * pps)

	local gui = Instance.new("SurfaceGui")
	gui.Name = name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = pps
	gui.LightInfluence = 0.25 -- as the plot's signs (Gui/PlotSign)
	gui.MaxDistance = 220
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ResetOnSpawn = false
	gui.Adornee = part

	if title then
		local plank = if line then math.floor(H * 0.62) else H
		local stroke = math.max(3, math.floor(plank * 0.045))
		local margin = stroke + 2 -- the outline is drawn outside the frame: kept inside the board's edge
		local h = plank - margin * 2
		local lip = math.max(4, math.floor(h * 0.1))
		local r = math.floor(h * 0.2)
		local pad = math.floor(h * 0.5)
		local sign = frame({ Name = "Title", Position = UDim2.fromOffset(margin, margin), Size = UDim2.fromOffset(W - margin * 2, h), BackgroundColor3 = WOOD_LIP }, gui)
		corner(sign, r)
		outline(sign, stroke)
		local wood = frame({ Name = "Face", Size = UDim2.new(1, 0, 1, -lip) }, sign)
		corner(wood, r)
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(WOOD_TOP, WOOD_BOTTOM) }, wood)
		frame({ Name = "Groove", Position = UDim2.new(0, r, 0.5, -1), Size = UDim2.new(1, -r * 2, 0, math.max(2, math.floor(h * 0.02))), BackgroundColor3 = WOOD_LIP, BackgroundTransparency = 0.45 }, wood)
		local shine = frame({ Name = "Shine", Position = UDim2.fromOffset(math.floor(r * 0.7), math.max(3, math.floor(h * 0.05))), Size = UDim2.new(1, -math.floor(r * 1.4), 0, math.max(3, math.floor(h * 0.09))), BackgroundTransparency = 0.55 }, wood)
		corner(shine, math.floor(h * 0.05))
		local n = math.max(6, math.floor(h * 0.15))
		for _, side in { 0, 1 } do
			local x = math.floor(pad * 0.42)
			local nail = frame({ Name = "Nail", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(side, if side == 0 then x else -x, 0.5, 0), Size = UDim2.fromOffset(n, n), BackgroundColor3 = NAIL, ZIndex = 2 }, wood)
			corner(nail, n)
			outline(nail, math.max(1.5, n * 0.14))
			local dot = frame({ Name = "Dot", Position = UDim2.fromScale(0.2, 0.18), Size = UDim2.fromScale(0.38, 0.38), BackgroundTransparency = 0.25, ZIndex = 2 }, nail)
			corner(dot, n)
		end
		words(string.upper(title), DISPLAY, WHITE, math.min(100, math.floor(h * 0.62)), {
			Name = "Text",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 1),
			Size = UDim2.new(1, -pad * 2, 0.74, 0),
			ZIndex = 3,
		}, wood)
	end

	if line then
		local top = if title then math.floor(H * 0.66) else 0
		local band = H - top
		local stroke = math.max(3, math.floor(band * 0.07))
		local margin = stroke + 2
		local h = band - margin * 2
		local strip = frame({ Name = "Line", Position = UDim2.fromOffset(margin, top + margin), Size = UDim2.fromOffset(W - margin * 2, h) }, gui)
		corner(strip, math.floor(h * 0.28))
		outline(strip, stroke)
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(BAND_TOP, BAND_BOTTOM) }, strip)
		words(line, BODY, accent or PAPER, math.min(100, math.floor(h * 0.62)), {
			Name = "Text",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, -math.floor(h * 0.7), 0.78, 0),
		}, strip)
	end

	gui.Parent = part
	return gui
end

return { sign = standSign, ACCENT = ACCENT }
