--!strict
-- Dig for Animals: GearMath (pure)
-- Install: ReplicatedStorage/Game/Pure/GearMath (ModuleScript)
--
-- Gear ladders (shovels, lanterns, cages, boulders) and burrow rooms. Server
-- and client both read these, so the shop shows exactly what the server will
-- charge.
-- Status: run in Studio (specs; shovelLuck and the boulder ladder from a client, 2026-11-26).

local GearMath = {}

-- The next tier after `owned` in a ladder, or nil at the top.
function GearMath.nextTier(ladder: { any }, owned: number): any?
	return ladder[owned + 1]
end

-- The luck of a shovel tier (decision Q18: a shovel's only stat). A bad or
-- out-of-range tier is clamped into the ladder, so this never errors and never
-- returns nil (it is an EggHatch luck source, whose errors would be hidden).
function GearMath.shovelLuck(shovels: { { luck: number? } }, tier: any): number
	local t = if type(tier) == "number" and tier == tier then math.clamp(math.floor(tier), 1, #shovels) else 1
	local luck = shovels[t] and shovels[t].luck
	return if type(luck) == "number" and luck == luck and luck >= 1 then luck else 1
end

-- Price of the next burrow room given the rooms owned, or nil at the maximum.
function GearMath.roomPrice(rooms: number, burrow: { startRooms: number, roomPrices: { number } }): number?
	return burrow.roomPrices[rooms - burrow.startRooms + 1]
end

function GearMath.maxRooms(burrow: { startRooms: number, roomPrices: { number } }): number
	return burrow.startRooms + #burrow.roomPrices
end

-- The plot's fence level (2026-12-18) for a plot space: 1 at the start, one more per level bought, clamped into
-- 1 .. 1 + #roomPrices (a bad or out-of-range space gives the nearest level).
function GearMath.fenceLevel(space: number, burrow: { startRooms: number, animalsPerRoom: number, roomPrices: { number } }): number
	local top = 1 + #burrow.roomPrices
	if type(space) ~= "number" or space ~= space then
		return 1
	end
	local level = math.floor(space / burrow.animalsPerRoom) - burrow.startRooms + 1
	return math.clamp(level, 1, top)
end

-- Errors unless the ladder starts free and both price and `stat` rise every step.
function GearMath.validateLadder(label: string, ladder: { any }, stat: string)
	assert(#ladder >= 1, `{label}: needs at least one tier`)
	assert(ladder[1].price == 0, `{label}: the first tier must be free (everyone starts with it)`)
	for index = 2, #ladder do
		local tier, before = ladder[index], ladder[index - 1]
		assert(type(tier.price) == "number" and tier.price == math.floor(tier.price) and tier.price > before.price, `{label}: tier {index} must cost a whole number above tier {index - 1}`)
		assert(tier[stat] > before[stat], `{label}: tier {index} must have more {stat} than tier {index - 1}`)
	end
end

function GearMath.validateRooms(burrow: { startRooms: number, roomPrices: { number } })
	local last = 0
	for index, price in burrow.roomPrices do
		assert(price == math.floor(price) and price > last, `Burrow.roomPrices[{index}] must be a whole number above the one before`)
		last = price
	end
end

-- The boulder ladder (bought with coins, decision of 2026-11-26): every row has
-- an id, a name and a whole perSmash >= 1; the first is free and price and
-- perSmash rise every step.
function GearMath.validateBoulders(boulders: { any })
	assert(#boulders >= 1, "Smash.boulders: needs at least one boulder")
	for index, boulder in boulders do
		assert(type(boulder.id) == "string" and type(boulder.name) == "string", `Smash.boulders[{index}]: needs an id and a name`)
		local per = boulder.perSmash
		assert(type(per) == "number" and per >= 1 and per == math.floor(per), `Smash.boulders[{index}]: perSmash must be a whole number >= 1`)
	end
	GearMath.validateLadder("Smash.boulders", boulders, "perSmash")
end

return GearMath
