-- Fence levels, dev place, IN PLAY on the Server data model: every plot shows Level4 (the walks' worst case: the
-- widest fence, its corner caps 8 x 8), then the 18 walks. The dev place has no Workspace.World._Test for the walks' dig floor: made here in
-- the Play server only. Nothing done in Play is kept.
local SS = game:GetService("ServerStorage")
assert(game:GetService("RunService"):IsRunning(), "run this in Play, on the Server data model")
local W = workspace.World
if not W:FindFirstChild("_Test") then
	local f = Instance.new("Folder")
	f.Name = "_Test"
	f:SetAttribute("Note", "Play only: the walk rig's dig floor (thrown away when Play stops).")
	f.Parent = W
end
local shown = (require(SS.WorldGen.PlotFences) :: any).preview(4)
local P = require(SS.WorldGen.PlayTests) :: any
return shown .. "\n" .. P.startWalks(require(SS.WorldGen.WorldConfig))
