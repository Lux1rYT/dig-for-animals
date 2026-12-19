-- Fence levels, dev place, IN PLAY on the Server data model: waits for the walks (up to about 4 minutes).
-- Expected: 18 of 18 PASS with Level4 on every plot.
local P = require(game:GetService("ServerStorage").WorldGen.PlayTests) :: any
for _ = 1, 48 do
	if P.results():sub(1, 4) == "DONE" then break end
	task.wait(5)
end
local r = P.results()
local pass, fail = 0, 0
for line in r:gmatch("[^\n]+") do
	if line:match("^PASS") then pass += 1 elseif line:match("^FAIL") then fail += 1 end
end
local levels = 0
for _, plot in workspace.World.Surface.Plots:GetChildren() do
	if plot:FindFirstChild("FenceLevel") then levels += 1 end
end
return string.format("%s\nPASS %d FAIL %d, plots showing a level %d", r, pass, fail, levels)
