--!strict
-- Dig for Animals: BiomeBands (pure)
-- Install: ReplicatedStorage/Game/Pure/BiomeBands (ModuleScript)
--
-- Turns the world's bands (from its DigVolume markers: Biome, BiomeName, Top, Bottom, plus each biome's reveal
-- ceiling) and GameConfig.Biomes (the gameplay numbers) into the rows every dig rule uses: one row per playable biome,
-- in studs of depth below the pit's resting floor. Server and client build the same rows from the same inputs.
--   depth = restY - y        (restY: the resting floor's top, the surface marker's Top, 8 studs under the rim)
--   row.from, row.to         the biome's depth range; biome 1 also holds the surface section above its own top
--   row.revealAt             the depth at which the floor has entered the biome (its ceiling, under the trim band)
--   row.denSpacing           (to - from) / densPerBiome
-- The rows keep the old layer fields (id, name, from, to, color as { r, g, b }, powerRequired, swings, denSpacing,
-- tiers), so DigMath, DenTables and the dive code work on them unchanged.
-- Status: run in Studio 2026-12-02 (specs, and the live rows from the world's markers: reveals at 16, 144, 272, 400).

local BiomeBands = {}

export type Band = {
	index: number, -- the world's Biome attribute (1 = the first biome under the surface)
	name: string,
	top: number, -- world Y of the band's top
	bottom: number, -- world Y of its bottom
	ceiling: number?, -- world Y of the biome's ceiling (under the transition band); nil = its top
	color: { number }?, -- the dig colour { r, g, b }
}

export type Row = {
	id: string,
	index: number,
	name: string,
	from: number,
	to: number,
	revealAt: number,
	color: { number },
	powerRequired: number,
	levelPower: { number }?, -- the Dig Power each level needs (GameConfig.Biomes; Pure/LevelMath)
	top: number, -- the band's own top (the world's marker), for the levels: biome 1's sits under the resting floor
	swings: number,
	denSpacing: number,
	luck: number,
	tiers: any,
}

local GREY = { 150, 150, 150 }

-- Errors with a clear message unless the bands are usable: indexes 1..n in order, each band below the last with no
-- gap or overlap, the first band at or below the resting floor, and at least as many bands as configured biomes.
function BiomeBands.validate(bands: { Band }, restY: number, biomeCount: number)
	assert(type(restY) == "number" and restY == restY, "BiomeBands: restY must be a number")
	assert(#bands >= biomeCount, `BiomeBands: GameConfig.Biomes has {biomeCount} biomes but the world has {#bands}`)
	for i, band in bands do
		assert(band.index == i, `BiomeBands: band {i} carries Biome = {band.index}`)
		assert(band.bottom < band.top, `BiomeBands: band {i} has its bottom at or above its top`)
		if i == 1 then
			assert(band.top <= restY, "BiomeBands: the first band starts above the resting floor")
		else
			assert(band.top == bands[i - 1].bottom, `BiomeBands: band {i} does not start where band {i - 1} ends`)
		end
		if band.ceiling ~= nil then
			assert(band.ceiling <= band.top and band.ceiling > band.bottom, `BiomeBands: band {i}'s ceiling is outside it`)
		end
	end
end

-- The dig rows for every configured biome. `biomes` is GameConfig.Biomes; `bands` the world's, sorted by index.
function BiomeBands.rows(biomes: { any }, bands: { Band }, restY: number): { Row }
	BiomeBands.validate(bands, restY, #biomes)
	local rows: { Row } = {}
	for i, biome in biomes do
		local band = bands[i]
		local from = if i == 1 then 0 else restY - band.top
		local to = restY - band.bottom
		local per = biome.densPerBiome
		assert(type(per) == "number" and per > 0, `GameConfig.Biomes[{i}]: densPerBiome must be above 0`)
		table.insert(rows, {
			id = biome.id,
			index = i,
			name = band.name,
			from = from,
			to = to,
			revealAt = math.clamp(restY - (band.ceiling or band.top), from, to),
			color = band.color or GREY,
			powerRequired = biome.powerRequired,
			levelPower = biome.levelPower,
			top = math.clamp(restY - band.top, from, to),
			swings = biome.swings,
			denSpacing = (to - from) / per,
			luck = biome.luck or 1,
			tiers = biome.tiers,
		})
	end
	return rows
end

-- World Y of a depth, and back.
function BiomeBands.y(restY: number, depth: number): number
	return restY - depth
end

function BiomeBands.depth(restY: number, y: number): number
	return restY - y
end

-- The biome whose reveal is due when a floor moves from depth `before` to `after` (deeper), if one is not in `seen`.
-- Returns the deepest such biome (a fast move across two ceilings reveals only where it lands). Only biomes up to
-- `open` count: a closed biome whose ceiling is the open one's floor is never revealed at the Limit (S1 review).
function BiomeBands.revealDue(rows: { Row }, before: number, after: number, seen: { [number]: boolean }, open: number?): number?
	local due: number? = nil
	for _, row in rows do
		if row.index > (open or math.huge) then
			break
		end
		if not seen[row.index] and row.revealAt > before - 1e-6 and row.revealAt <= after + 1e-6 then
			due = row.index
		end
	end
	return due
end

return BiomeBands
