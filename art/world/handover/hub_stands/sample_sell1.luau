-- Task C sample (2026-12-18, world chat): one stand cleaned up, for Max's look check. Run in the WORLD place only
-- (art/world/studio/DigForAnimals_World.rbxl), never in the dev place. Ran once on 2026-12-18; pictures in pictures/.
-- (After that run the two UICorner lines were rewritten as the corner() helper: same calls, this form not run.)
-- Reach measured with these walls: the nearest root position behind the stand is 10.46 studs from the prompt point,
-- beside it 8.63 (root 3 up, body 2 wide). So Stations.reach 8 shows the prompt only in front; reach 14 (now) would
-- still show it from behind.
-- What it does to Workspace.World.Surface.Stations.Station2_Sell1 (a copy of the original goes to
-- ServerStorage._TaskC_Sell1Backup first):
--   * removes both ground squares (PromptZonePath, PromptZonePit);
--   * adds PromptAnchor: a hidden 0.2 part on the front counter (4.75 up, 4.4 out from the centre, toward the path),
--     tag StationPrompt, attribute StationId, with an Attachment PromptPoint. StationService as it is puts its prompt
--     on any part tagged StationPrompt, so the prompt moves to the counter with no code change;
--   * closes the back and sides: four invisible collision walls in the stand (Collide_Block*), 10 studs high, back and
--     sides from the ground, the front one above the counter only (nobody stands on the counter or jumps in);
--   * removes the back texts (SignTextBack "SELL", PanelWordText "Sell Your Animals") and covers their white plates
--     with plain wood boards (BackCoverTop, BackCoverPanel);
--   * the front plate's line becomes "Sell your animals for coins" (TextSize 21, placeholder wording: GUI's call);
--   * a placeholder prompt card for the picture only (_PlaceholderPrompt; GUI styles the real one).
-- Undo: destroy Station2_Sell1, clone ServerStorage._TaskC_Sell1Backup back in as Station2_Sell1.

local SS = game:GetService("ServerStorage")
local CS = game:GetService("CollectionService")
local s = workspace.World.Surface.Stations.Station2_Sell1
if s:FindFirstChild("PromptAnchor") then
	return "already built"
end
if not SS:FindFirstChild("_TaskC_Sell1Backup") then
	local b = s:Clone()
	b.Name = "_TaskC_Sell1Backup"
	b.Parent = SS
end
local p = s:GetPivot()
local template = s.SellHubStand.Collide_CounterFront
-- walls, given by their box in the station's space (x across, y up, z toward the pit)
local function wall(name, x0, x1, y0, y1, z0, z1)
	local w = template:Clone()
	w.Name = name
	w.Size = Vector3.new(x1 - x0, y1 - y0, z1 - z0)
	w.CFrame = p * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2)
	w.Parent = s.SellHubStand
end
wall("Collide_BlockBack", -7.06, 6.94, 0.15, 10.15, 4.46, 4.91)
wall("Collide_BlockSideL", 6.95, 7.40, 0.15, 10.15, -4.23, 4.91)
wall("Collide_BlockSideR", -7.51, -7.06, 0.15, 10.15, -4.23, 4.91)
wall("Collide_BlockFront", -7.06, 6.94, 3.76, 9.95, -4.23, -3.78)
s.PromptZonePath:Destroy()
s.PromptZonePit:Destroy()
local a = Instance.new("Part")
a.Name = "PromptAnchor"
a.Size = Vector3.new(0.2, 0.2, 0.2)
a.Transparency = 1
a.Anchored = true
a.CanCollide = false
a.CanQuery = false
a.CanTouch = false
a.CastShadow = false
a.CFrame = p * CFrame.new(-0.06, 4.75, -4.4)
a:SetAttribute("StationId", "Sell1")
CS:AddTag(a, "StationPrompt")
local att = Instance.new("Attachment")
att.Name = "PromptPoint"
att.Parent = a
a.Parent = s
local wood = Color3.fromRGB(120, 78, 44)
local function cover(name, x, y, z, w, h)
	local c = Instance.new("Part")
	c.Name = name
	c.Size = Vector3.new(w, h, 0.1)
	c.CFrame = p * CFrame.new(x, y, z)
	c.Color = wood
	c.Material = Enum.Material.SmoothPlastic
	c.Anchored = true
	c.CanCollide = false
	c.CanQuery = false
	c.CanTouch = false
	c.CastShadow = false
	c.Parent = s
end
cover("BackCoverTop", -0.06, 15.39, 2.62, 7.35, 1.75)
cover("BackCoverPanel", -0.06, 7.28, 4.24, 8.35, 1.68)
s.SignTextBack:Destroy()
s.PanelWordText:Destroy()
local label = s.LabelPlateText.Sign_Front.Label
label.Text = "Sell your animals for coins"
label.TextScaled = false
label.TextSize = 21
-- placeholder prompt card (AlwaysOnTop off: Studio's capture does not draw always-on-top billboards)
local g = Instance.new("BillboardGui")
g.Name = "_PlaceholderPrompt"
g.Size = UDim2.fromOffset(176, 64)
g.AlwaysOnTop = false
g.LightInfluence = 0
g.Parent = a
local f = Instance.new("Frame")
f.Size = UDim2.fromScale(1, 1)
f.BackgroundColor3 = Color3.new(0, 0, 0)
f.BackgroundTransparency = 0.45
f.Parent = g
local function corner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end
corner(f, 10)
local key = Instance.new("TextLabel")
key.Size = UDim2.fromOffset(44, 44)
key.Position = UDim2.fromOffset(10, 10)
key.BackgroundColor3 = Color3.new(1, 1, 1)
key.Text = "F"
key.Font = Enum.Font.GothamBold
key.TextSize = 24
key.TextColor3 = Color3.new(0, 0, 0)
key.Parent = f
corner(key, 8)
local obj = Instance.new("TextLabel")
obj.BackgroundTransparency = 1
obj.Position = UDim2.fromOffset(64, 10)
obj.Size = UDim2.fromOffset(104, 18)
obj.TextXAlignment = Enum.TextXAlignment.Left
obj.Font = Enum.Font.GothamMedium
obj.TextSize = 14
obj.TextColor3 = Color3.fromRGB(200, 200, 200)
obj.Text = "Sell Stand"
obj.Parent = f
local act = obj:Clone()
act.Position = UDim2.fromOffset(64, 28)
act.Size = UDim2.fromOffset(104, 26)
act.TextSize = 22
act.TextColor3 = Color3.new(1, 1, 1)
act.Text = "Sell"
act.Parent = f
return "sample built"
