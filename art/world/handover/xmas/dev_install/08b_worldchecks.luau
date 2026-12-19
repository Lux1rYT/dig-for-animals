-- Christmas hand-over, dev place: WorldChecks with the switch on (the dev place's own Dev and WorldChecks), with
-- the self-test. Expected: ALL CHECKS PASS and every planted fault FOUND. Only the summary and any line that is not a
-- PASS come back.
local Dev = require(game:GetService("ServerStorage").WorldGen.Dev) :: any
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
return string.format("PASS lines %d, self-test FOUND %d\n%s", pass, found, table.concat(other, "\n"))
