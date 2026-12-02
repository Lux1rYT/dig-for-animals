--!strict
-- Dig for Animals: IncomeMath (pure)
-- Install: ReplicatedStorage/Game/Pure/IncomeMath (ModuleScript)
--
-- Coins per second for one animal and what releasing it pays. Server and
-- client call the same functions, so a label can never disagree with what the
-- server pays.
-- Status: run in Studio (specs).

local IncomeMath = {}

export type Traits = { M: string?, S: string? }
export type TraitDef = { id: string, income: number }

-- { {id=..}, ... } -> { [id] = entry }
function IncomeMath.byId(list: { any }): { [string]: any }
	local map = {}
	for _, entry in list do
		map[entry.id] = entry
	end
	return map
end

-- income = animal.income * min(mutation multiplier * size multiplier, traitCap).
-- Unknown or missing traits count as x1, so old saves never break.
function IncomeMath.income(animal: { income: number }, traits: Traits?, mutations: { [string]: TraitDef }, sizes: { [string]: TraitDef }, traitCap: number?): number
	local factor = 1
	if traits then
		local mutation = traits.M and mutations[traits.M]
		local size = traits.S and sizes[traits.S]
		if mutation then
			factor *= mutation.income
		end
		if size then
			factor *= size.income
		end
	end
	if traitCap and factor > traitCap then
		factor = traitCap
	end
	return animal.income * factor
end

-- Whole coins for releasing an animal (at least 1).
function IncomeMath.releaseCoins(income: number, releaseCoinsPerIncome: number): number
	return math.max(1, math.floor(income * releaseCoinsPerIncome))
end

-- Coins paid for time away (decision Q9): a share of the live rate, for at
-- most maxSeconds, nothing for absences shorter than minSeconds.
function IncomeMath.offline(perSecond: number, secondsAway: number, c: { offlineShare: number, offlineMaxSeconds: number, offlineMinSeconds: number }): number
	if perSecond ~= perSecond or perSecond <= 0 or secondsAway ~= secondsAway or secondsAway < c.offlineMinSeconds then
		return 0
	end
	local seconds = math.min(secondsAway, c.offlineMaxSeconds)
	return math.floor(perSecond * c.offlineShare * seconds)
end

return IncomeMath
