-- Christmas hand-over, dev place, IN PLAY on the Server data model: the switch on, then the 18 walks
-- (gen/PlayTests, the dev place's copy). Game code's clock may turn the switch off during Play; chunk 12 reports
-- whether it stayed on. Nothing done in Play is kept. The walks put their movable dig floor in Workspace.World._Test,
-- which the dev place does not have (rehearsal 2026-12-18): the chunk makes that folder in the Play server only, so it
-- is thrown away when Play stops. Make it before the walks start: a failed start leaves PlayTests marked running
-- until Play stops.
local SS = game:GetService("ServerStorage")
assert(game:GetService("RunService"):IsRunning(), "run this in Play, on the Server data model")
local W = workspace.World
if not W:FindFirstChild("_Test") then
	local f = Instance.new("Folder")
	f.Name = "_Test"
	f:SetAttribute("Note", "Play only: the walk rig's dig floor (thrown away when Play stops).")
	f.Parent = W
end
local on = (require(SS.WorldXmas.XmasHub) :: any).set(true)
local P = require(SS.WorldGen.PlayTests) :: any
return on .. "\n" .. P.startWalks(require(SS.WorldGen.WorldConfig))
