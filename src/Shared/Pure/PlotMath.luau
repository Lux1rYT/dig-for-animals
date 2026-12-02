--!strict
-- Dig for Animals: PlotMath (pure)
-- Install: ReplicatedStorage/Game/Pure/PlotMath (ModuleScript)
--
-- The backpack rule (phase D1, the throw loop; Max chose the backpack in the GUI chat and approved its rules with D1,
-- 2026-12-02). The animals on the plot's spots earn; the rest wait in the backpack and earn nothing until put out.
--   * A throw's animal goes onto a free plot spot, else into the backpack. With both full the throw is refused
--     (nothing is ever sold on its own: a rare roll is never lost); the "backpack full" message offers SELL WEAKEST.
--   * EQUIP BEST keeps the `spots` best earners on the plot. The GUI's MyAnimals.bestPlan is the same rule (rate first;
--     on a tie the one already on the plot, then the rarer one, then the uid, so it never flips between equals).
--   * SELL WEAKEST names the lowest earner (on a tie the one in the backpack, then the less rare one, then the uid).
--   place(plotUsed, spots, packUsed, packSize)   "plot", "pack" or nil
--   room(plotUsed, spots, packUsed, packSize)    free places, plot and backpack together
--   bestPlan(animals, spots)                     { [uid] = true } for the plot, and how many of them wait in the backpack now
--   weakest(animals)                             the animal SELL WEAKEST names (nil: none)
-- An animal here is { uid: string, rate: number, onPlot: boolean, rank: number } (rank: GameConfig.RarityOrder index).
-- Status: specs in tests/PlotMath.spec.luau.

local PlotMath = {}

export type Animal = { uid: string, rate: number, onPlot: boolean, rank: number }

function PlotMath.place(plotUsed: number, spots: number, packUsed: number, packSize: number): string?
	if plotUsed < spots then
		return "plot"
	elseif packUsed < packSize then
		return "pack"
	end
	return nil
end

function PlotMath.room(plotUsed: number, spots: number, packUsed: number, packSize: number): number
	return math.max(spots - plotUsed, 0) + math.max(packSize - packUsed, 0)
end

local function better(a: Animal, b: Animal): boolean
	if a.rate ~= b.rate then
		return a.rate > b.rate
	end
	if a.onPlot ~= b.onPlot then
		return a.onPlot
	end
	if a.rank ~= b.rank then
		return a.rank > b.rank
	end
	return a.uid < b.uid
end

function PlotMath.bestPlan(animals: { Animal }, spots: number): ({ [string]: boolean }, number)
	local order = table.clone(animals)
	table.sort(order, better)
	local best: { [string]: boolean } = {}
	local changes = 0
	for i = 1, math.min(math.max(spots, 0), #order) do
		local a = order[i]
		best[a.uid] = true
		if not a.onPlot then
			changes += 1
		end
	end
	return best, changes
end

function PlotMath.weakest(animals: { Animal }): Animal?
	local pick: Animal? = nil
	for _, a in animals do
		if not pick then
			pick = a
		else
			local p = pick :: Animal
			local weaker
			if a.rate ~= p.rate then
				weaker = a.rate < p.rate
			elseif a.onPlot ~= p.onPlot then
				weaker = not a.onPlot
			elseif a.rank ~= p.rank then
				weaker = a.rank < p.rank
			else
				weaker = a.uid < p.uid
			end
			if weaker then
				pick = a
			end
		end
	end
	return pick
end

return PlotMath
