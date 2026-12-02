-- A temporary stage for looking at the stud shovels in Studio: every shovel built by ShovelBuild on a stepped stand,
-- with name signs, plus two plain R15 characters that hold one in the game's own hold (ShovelController with
-- ArtConfig.Shovels.holdPitch 14 and holdShift 0.25): one seen from the front, one from behind.
-- The caller loads this file from the local file server and calls the returned function with:
--   package   the folder that holds ShovelBuild, Catalog and Data
--   origin    where the middle of the first row stands (the ground's top)
--   heldIds   two shovel ids for the two characters
--   first, last   optional: only these tiers (for a close look at one row)
-- Tier 1 stands on the LEFT for someone looking from the front (from -Z toward +Z), so x runs the other way.
-- It returns the stage Folder (parented to Workspace as "_ShovelStage"); destroy it when done.
-- Status: run in Studio (Edit) on 2026-12-02 for captures.
local Players = game:GetService("Players")

local PER_ROW, DX, DZ, STEP = 6, 7, 7, 2.5
local RARITY = {
	Common = Color3.fromRGB(190, 190, 190), Uncommon = Color3.fromRGB(96, 200, 96), Rare = Color3.fromRGB(80, 150, 240),
	Epic = Color3.fromRGB(170, 100, 240), Legendary = Color3.fromRGB(250, 180, 50), Mythic = Color3.fromRGB(240, 70, 90), Secret = Color3.fromRGB(40, 40, 48),
}
local FACES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }

-- The named child, or a clear error when it is missing.
local function need(parent: Instance, name: string): Instance
	local child = parent:FindFirstChild(name)
	if not child then
		error(`{parent:GetFullName()} has no child named {name}`)
	end
	return child
end

local function block(name: string, size: Vector3, cf: CFrame, color: Color3, studTop: boolean, parent: Instance): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = if studTop then Enum.Material.Plastic else Enum.Material.SmoothPlastic
	local faces: any = p
	for _, f in FACES do
		faces[f] = Enum.SurfaceType.Smooth
	end
	if studTop then
		p.TopSurface = Enum.SurfaceType.Studs
	end
	p.Anchored = true
	p.CanCollide = false
	p.Parent = parent
	return p
end

local function sign(text: string, cf: CFrame, color: Color3, parent: Instance)
	local p = block("Sign", Vector3.new(5, 1.5, 0.25), cf, color, false, parent)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = p
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(20, 20, 30)
	label.Parent = gui
end

-- A plain R15 character standing at `feet`, right arm raised straight forward (the stock tool pose), every part
-- anchored. Returns the model and the hand's tool frame in the world.
local function character(feet: CFrame, parent: Instance): (Model, CFrame)
	local rig = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	rig.Name = "Holder"
	local hum = rig:FindFirstChildOfClass("Humanoid")
	if not hum then
		error("the rig has no Humanoid")
	end
	local root = need(rig, "HumanoidRootPart") :: BasePart
	local rootCF = feet * CFrame.new(0, hum.HipHeight + root.Size.Y / 2, 0)
	local placed: { [string]: CFrame } = { HumanoidRootPart = rootCF }
	local function join(parentName: string, childName: string, attachment: string, pose: CFrame?)
		local a0 = need(need(rig, parentName), attachment) :: Attachment
		local a1 = need(need(rig, childName), attachment) :: Attachment
		placed[childName] = placed[parentName] * a0.CFrame * (pose or CFrame.new()) * a1.CFrame:Inverse()
	end
	join("HumanoidRootPart", "LowerTorso", "RootRigAttachment")
	join("LowerTorso", "UpperTorso", "WaistRigAttachment")
	join("UpperTorso", "Head", "NeckRigAttachment")
	for _, side in { "Left", "Right" } do
		join("UpperTorso", side .. "UpperArm", side .. "ShoulderRigAttachment", if side == "Right" then CFrame.Angles(math.rad(90), 0, 0) else nil)
		join(side .. "UpperArm", side .. "LowerArm", side .. "ElbowRigAttachment")
		join(side .. "LowerArm", side .. "Hand", side .. "WristRigAttachment")
		join("LowerTorso", side .. "UpperLeg", side .. "HipRigAttachment")
		join(side .. "UpperLeg", side .. "LowerLeg", side .. "KneeRigAttachment")
		join(side .. "LowerLeg", side .. "Foot", side .. "AnkleRigAttachment")
	end
	for _, d in rig:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.Color = Color3.fromRGB(196, 202, 216)
			local cf = placed[d.Name]
			if cf then
				d.CFrame = cf
			end
		elseif d:IsA("Motor6D") or d:IsA("Script") or d:IsA("LocalScript") then
			d:Destroy()
		end
	end
	rig.Parent = parent
	local hand = need(rig, "RightHand") :: BasePart
	local grip = need(hand, "RightGripAttachment") :: Attachment
	return rig, hand.CFrame * grip.CFrame
end

return function(package: Instance, origin: Vector3, heldIds: { string }, first: number?, last: number?): Folder
	local Build = require(need(package, "ShovelBuild") :: ModuleScript) :: any
	local catalog = require(need(package, "Catalog") :: ModuleScript) :: any
	local dataFolder = need(package, "Data")
	local old = workspace:FindFirstChild("_ShovelStage")
	if old then
		old:Destroy()
	end
	local stage = Instance.new("Folder")
	stage.Name = "_ShovelStage"
	local from, to = first or 1, last or #catalog
	local rows = math.ceil((to - from + 1) / PER_ROW)
	local width = PER_ROW * DX + 4
	block("Ground", Vector3.new(width + 60, 2, rows * DZ + 60), CFrame.new(origin + Vector3.new(0, -1, (rows - 1) * DZ / 2)), Color3.fromRGB(84, 199, 51), true, stage)
	for i = from, to do
		local entry = catalog[i]
		local r = (i - from) // PER_ROW
		local c = (i - from) % PER_ROW
		local h = r * STEP
		local x = -(c - (PER_ROW - 1) / 2) * DX
		local z = r * DZ
		if c == 0 and h > 0 then
			block("Step" .. r, Vector3.new(width, h, DZ), CFrame.new(origin + Vector3.new(0, h / 2, z)), Color3.fromRGB(219, 204, 168), true, stage)
		end
		local data = require(need(dataFolder, entry.Id) :: ModuleScript) :: any
		Build.build(data, CFrame.new(origin + Vector3.new(x, h + data.GripHeight, z))).Parent = stage
		sign(`{entry.Tier}  {entry.Name}\nx{entry.Luck} luck`, CFrame.new(origin + Vector3.new(x, h + 0.5, z - DZ / 2 + 0.5)) * CFrame.Angles(math.rad(50), 0, 0), RARITY[entry.Rarity], stage) -- lies back like a plaque, so it never hides the blade
	end
	-- two characters holding a shovel the way the game does: the first faces the camera side (-Z), the second away
	local spots = {
		CFrame.new(origin + Vector3.new(width / 2 + 6, 0, -4)),
		CFrame.new(origin + Vector3.new(-(width / 2) - 6, 0, -4)) * CFrame.Angles(0, math.pi, 0),
	}
	for i, id in heldIds do
		local _, tool = character(spots[i], stage)
		local data = require(need(dataFolder, id) :: ModuleScript) :: any
		local hold = tool * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.new(0, -0.25, 0)
		local model = Build.build(data, hold)
		model.Name = "Held_" .. id
		model.Parent = stage
		local body = model.PrimaryPart
		if not body then
			error("the built shovel has no PrimaryPart")
		end
		local tip = need(body, "Tip") :: Attachment
		stage:SetAttribute("TipHeight_" .. id, tip.WorldPosition.Y - origin.Y)
	end
	stage.Parent = workspace
	return stage
end
