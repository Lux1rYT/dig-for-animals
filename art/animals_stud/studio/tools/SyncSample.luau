-- Pulls the imaginary-animal sample (py pack_sample.py, then py serve_once.py roblox/StudAnimals_Sample <port> <seconds>)
-- into its own folder, ReplicatedStorage.StudAnimals_Sample (Catalog, Data, Clips). ReplicatedStorage.StudAnimals is not
-- touched: the sample is built with the place's own StudAnimals.Variants. HttpEnabled is switched on for the pull and
-- always set back to false before it returns. Preview place only.
return function(port)
	local Http = game:GetService("HttpService")
	local RS = game:GetService("ReplicatedStorage")
	local BASE = "http://127.0.0.1:" .. port .. "/"
	local log, fails, changed = {}, 0, 0
	local root = RS:FindFirstChild("StudAnimals_Sample")
	if not root then root = Instance.new("Folder"); root.Name = "StudAnimals_Sample"; root.Parent = RS end
	local function folder(name)
		local f = root:FindFirstChild(name)
		if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = root end
		return f
	end
	local Data, Clips = folder("Data"), folder("Clips")
	local function get(path)
		local ok, res
		for _ = 1, 5 do
			ok, res = pcall(function() return Http:GetAsync(BASE .. path, true) end)
			if ok then return res end
			task.wait(0.5)
		end
		fails += 1
		table.insert(log, "FAIL " .. path .. ": " .. tostring(res))
		return nil
	end
	local function put(parent, name, source)
		local m = parent:FindFirstChild(name)
		if not m then m = Instance.new("ModuleScript"); m.Name = name; m.Parent = parent end
		if m.Source ~= source then m.Source = source; changed += 1 end
	end
	Http.HttpEnabled = true
	local ok, err = pcall(function()
		local cat = get("Catalog.luau")
		if not cat then return end
		put(root, "Catalog", cat)
		local names = {}
		for name in string.gmatch(cat, "\n\t([%w_]+) = {") do table.insert(names, name) end
		for _, name in names do
			local d = get("Data/" .. name .. ".luau")
			if d then put(Data, name, d) end
			local c = get("Clips/" .. name .. ".luau")
			if c then put(Clips, name, c) end
		end
		table.insert(log, "catalog names " .. table.concat(names, ", "))
	end)
	Http.HttpEnabled = false
	if not ok then table.insert(log, "ERROR " .. tostring(err)) end
	table.insert(log, string.format("modules changed %d | fails %d | Data %d Clips %d | HttpEnabled back to %s",
		changed, fails, #Data:GetChildren(), #Clips:GetChildren(), tostring(Http.HttpEnabled)))
	return table.concat(log, "\n")
end
