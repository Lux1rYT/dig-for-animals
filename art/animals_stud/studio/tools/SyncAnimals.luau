-- Pulls the packed modules from the local file server (py serve_once.py roblox/StudAnimals <port> <seconds>) into
-- ReplicatedStorage.StudAnimals. HttpEnabled is switched on for the pull and put back before it returns.
return function(port)
	local Http = game:GetService("HttpService")
	local SA = game:GetService("ReplicatedStorage").StudAnimals
	local BASE = "http://127.0.0.1:" .. port .. "/"
	local was = Http.HttpEnabled
	Http.HttpEnabled = true
	local log, fails, changed = {}, 0, 0
	local function get(path)
		local ok, res
		for try = 1, 5 do
			ok, res = pcall(function() return Http:GetAsync(BASE .. path, true) end)
			if ok then return res end
			task.wait(0.5)
		end
		fails += 1
		table.insert(log, "FAIL " .. path .. ": " .. tostring(res))
		return nil
	end
	local function put(folder, name, source)
		local m = folder:FindFirstChild(name)
		if not m then m = Instance.new("ModuleScript"); m.Name = name; m.Parent = folder end
		if m.Source ~= source then m.Source = source; changed += 1 end
	end
	local ok, err = pcall(function()
		for _, name in { "Catalog", "Variants", "Addons", "VariantConfig", "ModelBuild", "ModelAnimator" } do
			local s = get(name .. ".luau")
			if s then put(SA, name, s) end
		end
		local names = {}
		for name in string.gmatch(SA.Catalog.Source, "\n\t([%w_]+) = {") do table.insert(names, name) end
		for i, name in names do
			local d = get("Data/" .. name .. ".luau")
			if d then put(SA.Data, name, d) end
			local c = get("Clips/" .. name .. ".luau")
			if c then put(SA.Clips, name, c) end
			if i % 8 == 0 then task.wait() end
		end
		table.insert(log, string.format("catalog names %d", #names))
	end)
	Http.HttpEnabled = was
	if not ok then table.insert(log, "ERROR " .. tostring(err)) end
	table.insert(log, string.format("modules changed %d | fails %d | Data %d Clips %d | HttpEnabled back to %s", changed, fails, #SA.Data:GetChildren(), #SA.Clips:GetChildren(), tostring(Http.HttpEnabled)))
	return table.concat(log, "\n")
end
