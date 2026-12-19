-- Solid pass, dev place, IN PLAY on the Server data model: the 18 walks as fences/dev_install/07 runs them, with game
-- code's rest floor (Workspace.GameWorld.RestFloor.Disc, top y -8) sunk out of the way first. The walk rig means the
-- pit to be out of reach during walks (it sinks its own dig floor, PlayTests.PARAMS.deepFloor), so the routes are hub
-- walks, as in the world place; with the rest floor up, the planner takes routes across the pit floor and the
-- no-jump walker can stick at old pit-edge spots (measured 2026-12-19, see HANDOVER.md). Every plot shows Level4.
-- Nothing done in Play is kept. Then fences/dev_install/08_walks_results.luau as before.
local SS = game:GetService("ServerStorage")
assert(game:GetService("RunService"):IsRunning(), "run this in Play, on the Server data model")
local W = workspace.World
if not W:FindFirstChild("_Test") then
	local f = Instance.new("Folder")
	f.Name = "_Test"
	f:SetAttribute("Note", "Play only: the walk rig's dig floor (thrown away when Play stops).")
	f.Parent = W
end
local gw = workspace:FindFirstChild("GameWorld")
local rest = gw and gw:FindFirstChild("RestFloor")
local disc = rest and rest:FindFirstChild("Disc")
local floorNote = "no GameWorld.RestFloor.Disc found"
if disc and disc:IsA("BasePart") then
	local y = disc.Position.Y
	if y > -500 then
		disc.CFrame = disc.CFrame - Vector3.new(0, 1300, 0)
	end
	floorNote = string.format("rest floor sunk for the walks (centre y %.1f, now %.1f)", y, disc.Position.Y)
end
local shown = (require(SS.WorldGen.PlotFences) :: any).preview(4)
local P = require(SS.WorldGen.PlayTests) :: any
local boxes = 0
for _, d in W.Surface:GetDescendants() do
	if d.Name == "Collide_Solid" then
		boxes += 1
	end
end
return floorNote .. "\n" .. shown .. "\nboxes in Play " .. boxes .. "\n" .. P.startWalks(require(SS.WorldGen.WorldConfig))
