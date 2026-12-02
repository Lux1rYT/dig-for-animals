--!strict
-- Line-of-sight tests on the built biomes (WORLD_BRIEF section 14; edit time only, never gameplay):
--   BandTests.views(cfg, index)      what an eye at the pit centre sees of biome `index` from its top, middle and
--                                    bottom test floors, per element, on a fine grid (rows 0.5 studs, columns 1)
--   BandTests.partlyDug(cfg, index)  the partly dug test: the same eye on the middle floor with the whole pit open,
--                                    then under a plug of undug ground from that floor up to the dig start, with a
--                                    hole 40 and then 12 studs wide down its middle
--   BandTests.plug(cfg, y, hole)     builds that plug and leaves it (for a screenshot); BandTests.clear() removes it
-- What it measures: line of sight from one point to sample points on the pit-facing face of every part that carries
-- an `Element` attribute (View.luau). Only parts that answer rays block a ray: the shell, the floors and the plug.
-- Landmarks and props do not, so a share says "not hidden by the world's shape", not "not hidden by a tree".
-- The marker folder (the unseen pit boundary panels and dig volumes) is left out of the rays.
-- Everything it builds goes under World._Test.
-- Status: run in Studio 2026-11-30 (Phase 2).

local Kit = require(script.Parent.Kit)
local View = require(script.Parent.View)
local Shots = require(script.Parent.Shots)
local Palette = require(script.Parent.BiomePalette) :: any

local BandTests = {}

BandTests.PARAMS = {
	rowEvery = 0.5, -- the fine grid of View.luau v4
	columnEvery = 1,
	holes = { 40, 12 }, -- hole widths of the partly dug test, as at CP1
	plugName = "PartlyDugPlug",
	plugInset = 0.5, -- the plug stays this far inside the pit wall
}

local function need(parent: Instance, name: string): Instance
	local found = parent:FindFirstChild(name)
	assert(found, `{parent:GetFullName()} has no {name}`)
	return found
end

local function biomeFolder(index: number): Instance
	local biomes = need(need(workspace, "World"), "Biomes")
	for _, b in biomes:GetChildren() do
		if b:GetAttribute("Biome") == index then
			return b
		end
	end
	error(`World.Biomes has no biome {index}`)
end

-- What a ray must not stop at: the marker folder (dig volumes and the pit boundary panels are unseen in play).
local function unseen(): { Instance }
	return { need(need(workspace, "World"), "_Markers") }
end

local function eyeAt(cfg: any, y: number): Vector3
	return cfg.ORIGIN + Vector3.new(0, y + Shots.PARAMS.headHeight, 0)
end

local function share(a: number, b: number): number
	return if b > 0 then a / b * 100 else 0
end

-- One line: every element's seen share by face area, then the whole band three ways.
local function summary(samples: { any }, eye: Vector3): string
	local stats, order = View.stats(samples, eye, unseen())
	local parts = {}
	for _, name in order do
		local st = stats[name]
		table.insert(parts, string.format("%s %.0f%%", name, share(st.areaSeen, st.area)))
	end
	local all = stats.ALL
	return string.format("%s | whole band by face area: seen %.1f%%, in a level view %.1f%%, with the camera raised %.1f%% (%d samples)", table.concat(parts, ", "),
		share(all.areaSeen, all.area), share(all.areaLevel, all.area), share(all.areaRaised, all.area), all.total)
end

function BandTests.clear()
	local test = need(need(workspace, "World"), "_Test")
	local old = test:FindFirstChild(BandTests.PARAMS.plugName)
	if old then
		old:Destroy()
	end
end

-- A plug of undug ground from the floor at `y` up to the dig start, with a hole `hole` studs wide down its middle.
function BandTests.plug(cfg: any, y: number, hole: number): Folder
	local P = BandTests.PARAMS
	BandTests.clear()
	local test = need(need(workspace, "World"), "_Test")
	local folder = Kit.folder(test, P.plugName)
	folder:SetAttribute("TestOnly", true)
	folder:SetAttribute("Note", "The partly dug test's plug (WORLD_BRIEF 14). Test only.")
	local index = math.clamp(math.floor((-cfg.SURFACE_THICKNESS - y) / cfg.BIOME_HEIGHT) + 1, 1, #Palette)
	Kit.ringSolid(folder, cfg, "Plug", hole / 2, cfg.PIT_RADIUS - P.plugInset, 0, -y, { color = Palette[index].digBase, query = true })
	return folder
end

-- Biome `index` from its three test floors, the whole pit open.
function BandTests.views(cfg: any, index: number): { string }
	local P = BandTests.PARAMS
	local biome = biomeFolder(index)
	local samples = View.samples(biome, P.rowEvery, P.columnEvery)
	local floors = Shots.floors(cfg, index)
	local lines = { string.format("%s, eye at the pit centre, fine grid (rows %.1f, columns %.0f):", biome.Name, P.rowEvery, P.columnEvery) }
	BandTests.clear()
	for _, level in { "top", "middle", "bottom" } do
		Shots.floor(cfg, floors[level])
		task.wait()
		table.insert(lines, string.format("  %-6s %s", level, summary(samples, eyeAt(cfg, floors[level]))))
	end
	return lines
end

-- The partly dug test on biome `index` (and what is seen of the biome above it, when there is one).
function BandTests.partlyDug(cfg: any, index: number): { string }
	local P = BandTests.PARAMS
	local biome = biomeFolder(index)
	local samples = View.samples(biome, P.rowEvery, P.columnEvery)
	local above = if index > 1 then View.samples(biomeFolder(index - 1), P.rowEvery, P.columnEvery) else nil
	local y = Shots.floors(cfg, index).middle
	local eye = eyeAt(cfg, y)
	Shots.floor(cfg, y)
	local lines = { string.format("%s, partly dug test, eye on the middle floor at the pit centre:", biome.Name) }
	local function row(label: string)
		task.wait()
		local own = View.stats(samples, eye, unseen()).ALL
		local text = string.format("  %-28s own biome seen %.1f%%", label, share(own.areaSeen, own.area))
		if above then
			local up = View.stats(above, eye, unseen()).ALL
			text ..= string.format(", the biome above seen %.1f%%", share(up.areaSeen, up.area))
		end
		table.insert(lines, text)
	end
	BandTests.clear()
	row("the whole pit open")
	for _, hole in P.holes do
		BandTests.plug(cfg, y, hole)
		row(string.format("a hole %d studs wide", hole))
	end
	BandTests.clear()
	return lines
end

return BandTests
