--!strict
-- Dig for Animals: RebirthMath (pure)
-- Install: ReplicatedStorage/Game/Pure/RebirthMath (ModuleScript)
--
-- The one place the rebirth formulas live; the server charges with them and
-- the rebirth panel shows them (vault: Rebirth and Prestige System End to End,
-- "formulas typed twice" is the mistake to avoid).
--   cost(n)       = floor(baseCost * costGrowth ^ n)     n = rebirths already done
--   multiplier(n) = multiplierBase ^ n
-- Status: run in Studio (specs).

local RebirthMath = {}

export type Config = { baseCost: number, costGrowth: number, multiplierBase: number, maxRebirths: number, needsBiome: number?, needsLevel: number? }

-- Coins needed for the next rebirth after n, or nil when n is at the maximum.
function RebirthMath.cost(n: number, c: Config): number?
	if n >= c.maxRebirths then
		return nil
	end
	return math.floor(c.baseCost * c.costGrowth ^ n)
end

function RebirthMath.multiplier(n: number, c: Config): number
	return c.multiplierBase ^ math.max(0, n)
end

-- Errors with a clear message when the numbers cannot work. Call at startup.
function RebirthMath.validate(c: Config, ceiling: number)
	assert(c.baseCost >= 1 and c.baseCost == math.floor(c.baseCost), "Rebirth: baseCost must be a whole number >= 1")
	assert(c.costGrowth > 1 and c.costGrowth < 100, "Rebirth: costGrowth must be between 1 and 100")
	assert(c.multiplierBase >= 1, "Rebirth: multiplierBase must be at least 1")
	-- A multiplier that grows as fast as the cost makes rebirths a fixed or
	-- shrinking loop; slightly slower keeps each one a little longer.
	assert(c.multiplierBase < c.costGrowth, "Rebirth: multiplierBase must be below costGrowth")
	assert(c.maxRebirths >= 1 and c.maxRebirths == math.floor(c.maxRebirths), "Rebirth: maxRebirths must be a whole number >= 1")
	local last = RebirthMath.cost(c.maxRebirths - 1, c) :: number
	assert(last < ceiling, `Rebirth: the last rebirth costs {last}, above the coin ceiling {ceiling}; lower maxRebirths`)
end

return RebirthMath
