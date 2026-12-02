--!strict
-- Dig for Animals: Gui/Guide
-- Install: StarterPlayerScripts/Client/Gui/Guide (ModuleScript)
--
-- The first minute's guide (draft, round 7, 2026-12-02), drawn to the vault note "Dig for Animals -
-- First 60 Seconds": no reading required, one short line at a time, always paired with one glowing
-- target; nothing sold or offered; one button on mobile; returning players skip it all.
--   line     the one line, on a paper strip at the top centre, under Roblox's top bar (it pops when it
--            changes)
--   point    a HUD button to press: two gold rings pulse round it and a gloved hand taps toward it from
--            the screen's middle
--   beacon   a place to go: a gold arrow bobbing over it with how far it is; when it is off the screen,
--            an arrow at the screen's edge points the way, with the distance
-- The HUD shows only what the minute needs (Hud.setOnly: { "Dig" } at first, the coins after the first
-- catch). The guide draws what the controller asks; the controller owns the steps and when they end.
-- Not wired into the game yet.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)
local Device = require(script.Parent.Device)

local Guide = {}

export type Guide = {
	say: (string?) -> (), -- nil hides the line
	point: (GuiObject?) -> (), -- nil stops pointing
	beacon: (Vector3?, boolean?) -> (), -- the place (nil clears); alwaysOnTop (default true)
	layout: (Device.Profile) -> (),
	destroy: () -> (),
	lineBottom: () -> number?, -- the line's lower edge on the screen (absolute px), nil when hidden
	below: (number?) -> (), -- keep the line under this screen line (bigger screens: the dig bar), nil frees it
}

local GOLD = Color3.fromRGB(255, 206, 60)
local EDGE_MARGIN = 70 -- px kept between the edge arrow and the screen's edge
local HAND = 96 -- the hand's size, units

-- the hand art points left (icon_hand); this turns it to point along (dx, dy)
local function handRotation(dx: number, dy: number): number
	return math.deg(math.atan2(dy, dx)) + 180
end

function Guide.new(gui: ScreenGui): Guide
	local fit = 1
	local connections: { RBXScriptConnection } = {}

	-------------------------------------------------------------------- the line
	local line = Kit.frame({ Name = "GuideLine", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 66), AutomaticSize = Enum.AutomaticSize.XY, BackgroundColor3 = Theme.Color.Paper, Visible = false, ZIndex = 40, Parent = gui })
	-- one UIScale only (a second one on the same object is ignored): the pop animates it too
	local lineFit = Kit.new("UIScale", { Name = "Fit", Parent = line })
	Kit.corner(line, 16)
	Kit.stroke(line, 3.5)
	Kit.padding(line, 18, 10, 22, 10)
	local lineRow = Kit.frame({ Size = UDim2.new(), AutomaticSize = Enum.AutomaticSize.XY, ZIndex = 41, Parent = line })
	Kit.list(lineRow, true, 10)
	Kit.image("icon_paw", { Size = UDim2.fromOffset(40, 40), LayoutOrder = 1, ZIndex = 42, Parent = lineRow })
	local lineText = Kit.text({ Name = "Text", Text = "", Size = UDim2.new(), TextSize = 28, Font = "Display", Color = Theme.Color.PaperInk, Stroke = 0, Wrap = true, LayoutOrder = 2, ZIndex = 42, Parent = lineRow })
	lineText.AutomaticSize = Enum.AutomaticSize.XY
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(520, 140), Parent = lineText })
	-- the tape holds the strip's top-left corner, over the paw (at the top centre it covered the first
	-- row's letters, and at the right corner a long row's last letter)
	Kit.tape(line, UDim2.new(0, 14, 0, 2), 58, -26, 43)

	-------------------------------------------------------------------- the pointer (round a HUD button)
	local pointRoot = Kit.frame({ Name = "GuidePoint", Visible = false, ZIndex = 38, Parent = gui })
	local rings: { UIScale } = {}
	local ringStrokes: { UIStroke } = {}
	for i = 1, 2 do
		local ring = Kit.frame({ Name = "Ring" .. i, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 10, 1, 10), ZIndex = 38, Parent = pointRoot })
		Kit.round(ring)
		ringStrokes[i] = Kit.stroke(ring, 7, GOLD)
		rings[i] = Kit.new("UIScale", { Parent = ring })
	end
	local hand = Kit.image("icon_hand", { Name = "Hand", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(HAND, HAND), ZIndex = 44, Parent = gui })
	hand.Visible = false
	local pointTarget: GuiObject? = nil
	local bob = 0

	-------------------------------------------------------------------- the beacon (a place in the world)
	local beaconPart: BasePart? = nil
	local beaconBill: BillboardGui? = nil
	local beaconDistance: TextLabel? = nil
	local beaconArrow: ImageLabel? = nil
	local beaconTarget: Vector3? = nil
	local edge = Kit.frame({ Name = "GuideEdge", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(96, 96), Visible = false, ZIndex = 45, Parent = gui })
	local edgeFit = Kit.new("UIScale", { Name = "Fit", Parent = edge })
	local edgeDisc = Kit.frame({ Name = "Disc", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(78, 78), BackgroundColor3 = Theme.Color.BodyBottom, BackgroundTransparency = 0.15, ZIndex = 45, Parent = edge })
	Kit.round(edgeDisc)
	Kit.stroke(edgeDisc, 3.5, GOLD)
	local edgeArrow = Kit.image("icon_upgrade", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(60, 60), ZIndex = 46, Parent = edge })
	-- the distance sits on the arrow's inner side, toward the screen's middle (under it, it ran off the
	-- bottom edge on the iPhone 7 capture)
	local edgeDistance = Kit.text({ Name = "Distance", Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(120, 30), TextSize = 22, Font = "Display", Color = GOLD, Stroke = 3, ZIndex = 46, Parent = edge })

	local function distanceTo(target: Vector3): number
		local player = game:GetService("Players").LocalPlayer
		local character = player and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			return (root.Position - target).Magnitude
		end
		local camera = Workspace.CurrentCamera
		return if camera then (camera.CFrame.Position - target).Magnitude else 0
	end

	-------------------------------------------------------------------- per frame: follow the target, the edge arrow
	local clock = 0
	local function frame(dt: number)
		bob = (bob + dt * 2.4) % (2 * math.pi)
		-- the rings pulse out and fade, half a beat apart (driven here so they stay in step)
		clock = (clock + dt) % 1.1
		for i, scale in rings do
			local phase = ((clock / 1.1) + (i - 1) * 0.5) % 1
			scale.Scale = 1 + 0.6 * phase
			ringStrokes[i].Transparency = phase
		end
		local target = pointTarget
		if target and target.Parent and target.AbsoluteSize.X > 0 then
			local origin = gui.AbsolutePosition
			local centre = target.AbsolutePosition + target.AbsoluteSize / 2 - origin
			local size = math.max(target.AbsoluteSize.X, target.AbsoluteSize.Y)
			pointRoot.Size = UDim2.fromOffset(size, size)
			pointRoot.Position = UDim2.fromOffset(centre.X - size / 2, centre.Y - size / 2)
			-- the hand comes from the screen's middle side, tapping toward the button
			local away = (gui.AbsoluteSize / 2 - centre)
			away = if away.Magnitude > 1 then away.Unit else Vector2.new(-1, -1).Unit
			local reach = size / 2 + HAND * fit * 0.42 + math.sin(bob) * 9 * fit
			local at = centre + away * reach
			hand.Position = UDim2.fromOffset(at.X, at.Y)
			hand.Rotation = handRotation(-away.X, -away.Y)
			hand.Size = UDim2.fromOffset(HAND * fit, HAND * fit)
			pointRoot.Visible = true
			hand.Visible = true
		else
			pointRoot.Visible = false
			hand.Visible = false
		end

		local place = beaconTarget
		local camera = Workspace.CurrentCamera
		if place and camera then
			local meters = math.floor(distanceTo(place) * 0.28 + 0.5) -- 1 stud = 0.28 m (Roblox's character scale)
			local text = `{meters} m`
			if beaconDistance then
				beaconDistance.Text = text
			end
			if beaconArrow then
				beaconArrow.Position = UDim2.new(0.5, 0, 0, 40 + math.sin(bob) * 8)
			end
			local screen, visible = camera:WorldToScreenPoint(place)
			local origin, area = gui.AbsolutePosition, gui.AbsoluteSize
			if visible then
				edge.Visible = false
			else
				-- off the screen (or behind): an arrow on the edge, pointing the way
				local centre = area / 2
				local dir = Vector2.new(screen.X, screen.Y) - origin - centre
				if screen.Z < 0 then
					dir = -dir
				end
				if dir.Magnitude < 1 then
					dir = Vector2.new(0, 1)
				end
				local half = centre - Vector2.new(EDGE_MARGIN, EDGE_MARGIN) * fit
				local scale = math.min(half.X / math.max(math.abs(dir.X), 1e-3), half.Y / math.max(math.abs(dir.Y), 1e-3))
				local at = centre + dir * scale
				edge.Position = UDim2.fromOffset(at.X, at.Y)
				edgeArrow.Rotation = math.deg(math.atan2(dir.Y, dir.X)) + 90 -- the arrow art points up
				local inward = -dir.Unit
				edgeDistance.Position = UDim2.new(0.5, inward.X * 64, 0.5, inward.Y * 58)
				edgeDistance.Text = text
				edge.Visible = true
			end
		else
			edge.Visible = false
		end
	end
	table.insert(connections, RunService.RenderStepped:Connect(frame))

	-------------------------------------------------------------------- API
	local function say(text: string?)
		if text == nil or text == "" then
			line.Visible = false
			return
		end
		local changed = lineText.Text ~= text or not line.Visible
		lineText.Text = string.upper(text)
		line.Visible = true
		if changed then
			lineFit.Scale = fit * 0.82
			Kit.tween(lineFit, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = fit })
		end
	end

	local function point(target: GuiObject?)
		pointTarget = target
	end

	local function beacon(target: Vector3?, alwaysOnTop: boolean?)
		beaconTarget = target
		if not target then
			if beaconPart then
				beaconPart:Destroy()
			end
			beaconPart, beaconBill, beaconDistance, beaconArrow = nil, nil, nil, nil
			return
		end
		if not beaconPart then
			local part = Instance.new("Part")
			part.Name = "GuideBeacon"
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.Transparency = 1
			part.Size = Vector3.new(1, 1, 1)
			-- a BillboardGui sized in pixels: the arrow keeps its size at any distance
			local bill = Instance.new("BillboardGui")
			bill.Name = "Beacon"
			bill.Size = UDim2.fromOffset(120, 140)
			bill.StudsOffsetWorldSpace = Vector3.new(0, 5, 0)
			bill.LightInfluence = 0
			bill.MaxDistance = 2000
			bill.ResetOnSpawn = false
			bill.Adornee = part
			bill.Parent = part
			-- the distance on top, the arrow under it with its tip toward the spot (under the arrow, the
			-- ground hid the distance whenever the billboard was not drawn on top)
			local distance = Kit.text({ Name = "Distance", Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(120, 34), TextSize = 26, Font = "Display", Color = GOLD, Stroke = 3, Parent = bill })
			local arrow = Kit.image("icon_upgrade", { Name = "Arrow", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 40), Size = UDim2.fromOffset(88, 88), Rotation = 180, Parent = bill })
			part.Parent = Workspace
			beaconPart, beaconBill, beaconDistance, beaconArrow = part, bill, distance, arrow
		end
		local part, bill = beaconPart, beaconBill
		if part and bill then
			part.Position = target
			-- in the game the arrow shows through walls; Studio's screen_capture leaves out AlwaysOnTop
			-- billboards, so the preview passes false
			bill.AlwaysOnTop = alwaysOnTop ~= false
		end
	end

	local insetTop = 58
	local belowAbs: number? = nil
	-- under Roblox's top bar, centred in the safe area; under the dig bar when it stands there too
	local function placeLine()
		local y = insetTop + 10 * math.max(fit, 1)
		local under = belowAbs
		if under then
			y = math.max(y, under - gui.AbsolutePosition.Y + 8)
		end
		line.Position = UDim2.new(0.5, 0, 0, y)
	end

	local function layout(p: Device.Profile)
		fit = p.hud
		lineFit.Scale = p.hud
		edgeFit.Scale = p.hud
		insetTop = p.insetTop or 58
		placeLine()
	end

	local function below(absY: number?)
		belowAbs = absY
		placeLine()
	end

	local function destroy()
		for _, c in connections do
			c:Disconnect()
		end
		beacon(nil)
		line:Destroy()
		pointRoot:Destroy()
		hand:Destroy()
		edge:Destroy()
	end

	local function lineBottom(): number?
		if not line.Visible then
			return nil
		end
		-- from the line's set position (AbsolutePosition lags a frame after a move) and its settled
		-- size (the pop scales it for a moment)
		return gui.AbsolutePosition.Y + line.Position.Y.Offset + line.AbsoluteSize.Y * (fit / math.max(lineFit.Scale, 0.01))
	end

	return { say = say, point = point, beacon = beacon, layout = layout, destroy = destroy, lineBottom = lineBottom, below = below }
end

return Guide
