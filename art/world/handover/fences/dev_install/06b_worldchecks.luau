-- Fence levels, dev place: WorldChecks (the dev place's own Dev and WorldChecks, patched by chunk 04) with the
-- self-test, and the fence levels' own check. Only the summary and any line that is not a PASS come back.
local SS = game:GetService("ServerStorage")
local Dev = require(SS.WorldGen.Dev) :: any
local text = Dev.actions.checks(true)
local pass, found, other = 0, 0, {}
for line in text:gmatch("[^\n]+") do
	if line:match("^PASS") then
		pass += 1
	elseif line:match("^FOUND") then
		found += 1
	else
		table.insert(other, line)
	end
end
return string.format("PASS lines %d, self-test FOUND %d\n%s\n%s", pass, found, table.concat(other, "\n"), (require(SS.WorldGen.PlotFences) :: any).check())
