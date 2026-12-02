--!strict
-- Dig for Animals: DigMath (pure)
-- Install: ReplicatedStorage/Game/Pure/DigMath (ModuleScript)
--
-- Every conversion between depth in METRES (the game's number, owned by the
-- server) and STUDS on the cliff (where things are drawn), dig speed, and the
-- Dig Power gate. Each layer is the same height on the cliff, so one metre is
-- a different number of studs in each layer. Server and client share these
-- functions.
-- Decision Q18: Dig Power is the only thing that opens layers (openLayer), and
-- every layer takes the same number of swings to dig through, whatever the
-- gear (swingMetres). validateLayers proves the starter lantern can dig
-- through any open layer, so lantern time never adds depth.
-- Status: run in Studio (specs and live dives, 2026-11-26).

local DigMath = {}

export type Layer = { from: number, to: number, swings: number?, powerRequired: number?, denSpacing: number?, tiers: any? }
export type DiveRules = { denJitter: number, firstDenAt: number, denMargin: number, skipAllowanceSeconds: number }

-- Index of the layer containing `metres` (the last layer for anything deeper).
-- The floor of a layer (metres == layer.to) belongs to the NEXT layer: callers
-- that stop at a floor must cap the result themselves.
function DigMath.layerIndex(metres: number, layers: { Layer }): number
	for index, layer in layers do
		if metres < layer.to then
			return index
		end
	end
	return #layers
end

-- Studs below the surface for a depth in metres.
function DigMath.studs(metres: number, layers: { Layer }, layerStuds: number): number
	local m = math.max(metres, 0)
	local index = DigMath.layerIndex(m, layers)
	local layer = layers[index]
	local within = math.clamp((m - layer.from) / (layer.to - layer.from), 0, 1)
	return (index - 1 + within) * layerStuds
end

-- The reverse of studs(): metres for a number of studs below the surface.
function DigMath.metres(studsDown: number, layers: { Layer }, layerStuds: number): number
	local s = math.clamp(studsDown, 0, #layers * layerStuds)
	local index = math.min(math.floor(s / layerStuds) + 1, #layers)
	local layer = layers[index]
	local within = s / layerStuds - (index - 1)
	return layer.from + within * (layer.to - layer.from)
end

-- Metres one swing digs in a layer: its length over its swings. No gear,
-- snack, rebirth or Dig Power term (decision Q18).
function DigMath.swingMetres(layer: Layer): number
	return (layer.to - layer.from) / (layer.swings :: number)
end

-- Index of the deepest layer that can be dug into (the last one with tiers,
-- counting from the top without gaps).
function DigMath.deepestPlayable(layers: { { tiers: any? } }): number
	local deepest = 0
	for index, layer in layers do
		if layer.tiers == nil then
			break
		end
		deepest = index
	end
	return deepest
end

-- The deepest layer this much Dig Power has opened: layers open in order,
-- each at its powerRequired. Layer 1 is always open; NaN or a negative value
-- opens only layer 1.
function DigMath.openLayer(power: number?, layers: { Layer }): number
	local p = if type(power) == "number" and power == power then power else 0
	local open = 1
	for index = 2, #layers do
		local layer = layers[index]
		local need = layer.powerRequired
		if layer.tiers == nil or type(need) ~= "number" or p < need then
			break
		end
		open = index
	end
	return open
end

-- The next layer to open, or nil when every playable layer is open.
function DigMath.nextLayer(power: number?, layers: { Layer }): number?
	local nextIndex = DigMath.openLayer(power, layers) + 1
	local layer = layers[nextIndex]
	if layer and layer.tiers ~= nil and type(layer.powerRequired) == "number" then
		return nextIndex
	end
	return nil
end

-- A saved Dig Power made safe: not a number, NaN or below 0 becomes
-- startPower; above maxPower becomes maxPower. Dig Power is the depth key, so
-- a bad value must never strand a player or open every layer.
function DigMath.cleanPower(power: any, dig: { startPower: number, maxPower: number }): number
	if type(power) ~= "number" or power ~= power or power < 0 then
		return dig.startPower
	end
	return math.min(power, dig.maxPower)
end

-- An upper bound on the dens ShaftService.place puts in a layer (its loop
-- runs at most this many times; jitter can only drop dens, never add them).
function DigMath.maxDens(layer: Layer, dive: DiveRules): number
	local spacing = layer.denSpacing :: number
	local first = layer.from + spacing * dive.firstDenAt
	return math.max(0, math.floor((layer.to - dive.denMargin - first) / spacing) + 1)
end

-- The longest it can take to dig through a layer from its top: every swing at
-- the server's rate, plus an allowance for each den skipped on the way.
function DigMath.crossSeconds(layer: Layer, dive: DiveRules, swingsPerSecond: number): number
	return (layer.swings :: number) / swingsPerSecond + DigMath.maxDens(layer, dive) * dive.skipAllowanceSeconds
end

-- Errors with a clear message unless every playable layer is well formed and
-- the starter lantern can dig through it while skipping every den. That is
-- the testable form of "lanterns, cages and time never add depth".
function DigMath.validateLayers(layers: { Layer }, dive: DiveRules, starterSeconds: number, swingsPerSecond: number)
	local deepest = DigMath.deepestPlayable(layers :: any)
	assert(deepest >= 1, "Layers: the first layer needs tiers")
	local at, lastNeed = 0, -1
	for index = 1, deepest do
		local layer = layers[index]
		assert(layer.from == at, `Layers[{index}]: must start at {at} m (where the layer above ends)`)
		assert(layer.to > layer.from, `Layers[{index}]: 'to' must be deeper than 'from'`)
		local need = layer.powerRequired
		assert(type(need) == "number" and need == need and need >= 0 and need < math.huge, `Layers[{index}]: powerRequired must be a number >= 0`)
		if index == 1 then
			assert(need == 0, "Layers[1]: powerRequired must be 0 (everyone can dig the first layer)")
		else
			assert(need > lastNeed, `Layers[{index}]: powerRequired must be above layer {index - 1}'s`)
		end
		local swings = layer.swings
		assert(type(swings) == "number" and swings >= 1 and swings == math.floor(swings), `Layers[{index}]: swings must be a whole number >= 1`)
		assert(type(layer.denSpacing) == "number" and (layer.denSpacing :: number) > 0, `Layers[{index}]: denSpacing must be above 0`)
		local cross = DigMath.crossSeconds(layer, dive, swingsPerSecond)
		assert(cross <= starterSeconds, string.format("Layers[%d]: digging through it can take %.2f s (swings plus skipped dens), more than the starter lantern's %.2f s; lower swings or raise denSpacing", index, cross, starterSeconds))
		at, lastNeed = layer.to, need
	end
end

return DigMath
