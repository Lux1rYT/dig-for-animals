-- Christmas hand-over, dev place, IN PLAY on the Server data model: waits for the walks (up to about 4 minutes)
-- and returns them. Expected: 18 of 18 PASS.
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
return string.format("%s\nPASS %d FAIL %d, switch still on: %s", r, pass, fail, tostring(workspace.World:GetAttribute("Christmas") == true))
