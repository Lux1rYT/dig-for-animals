-- Run in Studio (edit mode) through the Studio MCP or the command bar.
-- Pulls build/sync/bundle.json from the local sync server and creates or
-- updates the scripts it lists. It never deletes anything.
--   python tools/make_bundle.py test.project.json
--   python -m http.server 34999 --bind 127.0.0.1   (in build/sync)
local HttpService = game:GetService("HttpService")
local bundle = HttpService:JSONDecode(HttpService:GetAsync("http://127.0.0.1:34999/bundle.json", true))
local created, updated, same = 0, 0, 0
for _, entry in bundle.entries do
	local parent: Instance = game:GetService(entry.path[1])
	for i = 2, #entry.path - 1 do
		local nextParent = parent:FindFirstChild(entry.path[i])
		if not nextParent then
			nextParent = Instance.new("Folder")
			nextParent.Name = entry.path[i]
			nextParent.Parent = parent
		end
		parent = nextParent
	end
	local name = entry.path[#entry.path]
	local existing = nil
	for _, child in parent:GetChildren() do
		if child.Name == name and child.ClassName == entry.class then
			existing = child
			break
		end
	end
	if not existing then
		existing = Instance.new(entry.class)
		existing.Name = name
		existing.Source = entry.source
		existing.Parent = parent
		created += 1
	elseif existing.Source ~= entry.source then
		existing.Source = entry.source
		updated += 1
	else
		same += 1
	end
end
return { created = created, updated = updated, same = same }
