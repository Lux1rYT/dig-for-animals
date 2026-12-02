--!strict
-- Dig for Animals: LevelMath (pure)
-- Install: ReplicatedStorage/Game/Pure/LevelMath (ModuleScript)
--
-- Every biome in three levels (Max, 2026-12-02: "divide each biome in 3 different 'levels' so players can reach
-- different levels at each biome and they dont just reach next biome really fast because this game is supposed to be
-- a grind game"; GameConfig.Levels). A level is a third of the biome's band, measured from the band's top (the
-- world's DigVolume marker; a row's `top`), so the lines sit about 43 and 85 studs above the band's bottom. Level I
-- also holds what lies above the band (biome 1's 8 studs under the resting floor, the crust from the biome above).
-- Dig Power gates each level (a biome row's `levelPower`; level I's gate is the biome's powerRequired), digging stops
-- at the floor of the deepest open level, and each level raises the luck inside its biome by a step.
-- Depth is in studs below the resting floor, as everywhere.
--   bounds(row, count)            { { from, to }, ... } top to bottom
--   at(row, depth, count)         the level a depth lies in (1..count)
--   openLevels(row, power)        how many of the biome's levels Dig Power has opened (0 = the biome is closed)
--   floor(row, power, count)      the depth digging may not pass in that biome (the deepest open level's floor)
--   gate(row, level)              the Dig Power a level needs
--   next(rows, power)             the next gate above `power`: biome index, level, power (nil when all are open)
--   luck(L, level)                the level's luck step (x1 on level I)
--   roman(level)                  "I", "II", "III"
--   validate(rows, L)
-- Status: specs in tests/LevelMath.spec.luau.

local LevelMath = {}

export type Bound = { from: number, to: number }

local ROMAN = { "I", "II", "III", "IV", "V" }

function LevelMath.roman(level: number): string
	return ROMAN[level] or tostring(level)
end

function LevelMath.bounds(row: any, count: number): { Bound }
	local top = if type(row.top) == "number" then row.top else row.from
	local out: { Bound } = {}
	for i = 1, count do
		local from = if i == 1 then row.from else top + (row.to - top) * (i - 1) / count
		local to = if i == count then row.to else top + (row.to - top) * i / count
		table.insert(out, { from = from, to = to })
	end
	return out
end

function LevelMath.at(row: any, depth: number, count: number): number
	local level = 1
	for i, b in LevelMath.bounds(row, count) do
		if depth >= b.from then
			level = i
		end
	end
	return level
end

function LevelMath.gate(row: any, level: number): number
	local list = row.levelPower
	if type(list) == "table" and type(list[level]) == "number" then
		return list[level]
	end
	return row.powerRequired or 0
end

function LevelMath.openLevels(row: any, power: number): number
	local list = row.levelPower
	local count = if type(list) == "table" then #list else 1
	local open = 0
	for level = 1, count do
		if power >= LevelMath.gate(row, level) then
			open = level
		end
	end
	return open
end

function LevelMath.floor(row: any, power: number, count: number): number
	local open = math.clamp(LevelMath.openLevels(row, power), 1, count)
	return LevelMath.bounds(row, count)[open].to
end

function LevelMath.next(rows: { any }, power: number): (number?, number?, number?)
	for index, row in rows do
		if type(row.powerRequired) ~= "number" then
			return nil, nil, nil -- a biome with no animals yet: nothing below it opens
		end
		local list = row.levelPower
		local count = if type(list) == "table" then #list else 1
		for level = 1, count do
			local need = LevelMath.gate(row, level)
			if need > power then
				return index, level, need
			end
		end
	end
	return nil, nil, nil
end

function LevelMath.luck(L: any, level: number): number
	return 1 + (L.luckStep or 0) * (math.max(level, 1) - 1)
end

function LevelMath.validate(rows: { any }, L: any)
	assert(type(L.count) == "number" and L.count >= 1 and L.count == math.floor(L.count), "GameConfig.Levels.count must be a whole number from 1")
	assert(type(L.luckStep) == "number" and L.luckStep >= 0, "GameConfig.Levels.luckStep must be >= 0")
	local last = -math.huge
	for index, row in rows do
		local list = row.levelPower
		if type(list) == "table" then
			assert(#list == L.count, `GameConfig.Biomes[{index}].levelPower needs {L.count} entries`)
			assert(list[1] == row.powerRequired, `GameConfig.Biomes[{index}]: levelPower[1] must equal powerRequired`)
			for level, need in list do
				assert(type(need) == "number" and need > last or (index == 1 and level == 1 and need >= last), `GameConfig.Biomes[{index}].levelPower must rise level by level and biome by biome`)
				last = need
			end
		end
	end
end

return LevelMath
