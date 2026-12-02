--!strict
-- Dig for Animals: ShaftService
-- Install: ServerScriptService/Game/Services/ShaftService (ModuleScript)
--
-- What a shaft contains during one dive: WHERE the dens sit. It places dens
-- along a layer (depth in metres, left or right wall); DiveService rolls what
-- lives in each one. The shaft itself is static geometry (GreyboxMap) and its
-- dirt is drawn by clients from the diver's Depth, so "resetting the shaft"
-- after a dive is simply the next dive starting with a fresh list.
-- The loop below runs at most DigMath.maxDens times per layer; keep the two in
-- step (DigMath.validateLayers relies on that bound).
-- Status: run in Studio (Phase 1; denMargin with the Q18 dives, 2026-11-26).

local ShaftService = {}

export type Placement = { depth: number, side: string, species: string?, easy: boolean? }

type LayerDef = { from: number, to: number, denSpacing: number }
type DiveDef = { denJitter: number, firstDenAt: number, denMargin: number }

local function fill(out: { Placement }, layer: LayerDef, dive: DiveDef, rng: Random, start: number)
	local at = start
	while at < layer.to - dive.denMargin do
		local jitter = rng:NextNumber(-dive.denJitter, dive.denJitter) * layer.denSpacing
		local depth = math.clamp(at + jitter, layer.from + 0.5, layer.to - dive.denMargin)
		-- Keep dens in ascending order even with jitter.
		local last = out[#out]
		if not last or depth > last.depth + 0.5 then
			table.insert(out, { depth = math.floor(depth * 10 + 0.5) / 10, side = if #out % 2 == 0 then "L" else "R" })
		end
		at += layer.denSpacing
	end
end

-- Dens for one layer of a normal dive.
function ShaftService.place(layer: LayerDef, dive: DiveDef, rng: Random): { Placement }
	local out: { Placement } = {}
	fill(out, layer, dive, rng, layer.from + layer.denSpacing * dive.firstDenAt)
	return out
end

-- Dens for the first layer of a brand-new player's first dive: the scripted
-- ones at their exact depths, then normal placement below them.
function ShaftService.scripted(script: { any }, layer: LayerDef, dive: DiveDef, rng: Random): { Placement }
	local out: { Placement } = {}
	local deepest = layer.from
	for _, entry in script do
		if entry.depth > deepest and entry.depth < layer.to - dive.denMargin then
			table.insert(out, { depth = entry.depth, side = if #out % 2 == 0 then "L" else "R", species = entry.species, easy = entry.easy == true })
			deepest = entry.depth
		end
	end
	fill(out, layer, dive, rng, deepest + layer.denSpacing)
	return out
end

return ShaftService
