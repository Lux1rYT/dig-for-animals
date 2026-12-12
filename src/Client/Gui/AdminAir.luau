--!strict
-- Dig for Animals: Gui/AdminAir
-- Install: StarterPlayerScripts/Client/Gui/AdminAir (ModuleScript)
--
-- DIGCAST TX-1, page 1: AIR, the home page (full width; the bay's list is here at full size). Left: everything on air as
-- cartridges with +TIME and STOP, and STOP ALL (two taps; in ALL it goes through the confirm). Right: the server, player
-- and this-server counters, the sky clock (Dawn, Day, Dusk, Night as GameConfig.Sky's phases, a needle at now), what the
-- sky does next, and six quick keys that run the same Preview and confirm as their full pages. Not wired.
--
-- state.air = { phase = "Night", phaseAt = 0..1 (where the needle sits in the whole day), phases = { { id, seconds } },
--   nextSky = "Lava Moon", nextIn = seconds, quick = { { id, line1, line2 } } }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner = Kit.box, Kit.text, Kit.corner
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminAir = {}

local PHASE_COLORS = {
	Dawn = { Kit.C.dawnTop, Kit.C.dawnBottom },
	Day = { Kit.C.dayTop, Kit.C.dayBottom },
	Dusk = { Kit.C.duskTop, Kit.C.duskBottom },
	Night = { Kit.C.nightTop, Kit.C.nightBottom },
}
AdminAir.PHASE_COLORS = PHASE_COLORS

function AdminAir.new(deck: Frame, ctx: any)
	local view: any = nil
	local root = box(deck, "Air", 0, 0, Kit.W, Kit.H, nil, 3)

	-------------------------------------------------------------------- left: on air now
	Kit.label(root, "OnAirLabel", 12, 80, 300, "ON AIR NOW", 4)
	local list = Kit.list(root, "Carts", 12, 104, 420, 194, 6, 4)
	local empty = text(root, "Empty", 12, 104, 420, 194, "Nothing on air. Sky runs on its own clock.", F.body, 17, C.dim, CENTER, 4)
	local carts: { Kit.Cart } = {}

	-- STOP ALL: red outline, two taps (the first arms it for 3 s)
	local stopAll, stopCap = Kit.key(root, "StopAll", 12, 308, 420, 60, 4)
	Kit.stroke(stopCap, 2, C.stopEdge)
	local stopLine1 = text(stopCap, "Line1", 16, 3, 388, 28, "STOP ALL", F.silk, 24, C.redGlow, LEFT, 6)
	local stopLine2 = text(stopCap, "Line2", 16, 32, 388, 20, "", F.mono, 17, C.dim, LEFT, 6)
	local armedAt = -math.huge

	-------------------------------------------------------------------- right: counters, sky clock, quick keys
	local servers = Kit.meter(root, "Servers", 444, 78, 132, "SRV", 4)
	local players = Kit.meter(root, "Players", 590, 78, 132, "PL", 4)
	local here = Kit.meter(root, "Here", 736, 78, 132, "HERE", 4)

	Kit.label(root, "SkyLabel", 444, 146, 200, "SKY CLOCK", 4)
	local clockBar = box(root, "SkyClock", 444, 168, 424, 30, C.well, 4)
	corner(clockBar, 4)
	clockBar.ClipsDescendants = true
	local segments = box(clockBar, "Segments", 0, 0, 424, 30, nil, 4)
	local needle = box(clockBar, "Needle", 0, -2, 4, 34, C.amber, 6)
	local skyNext = text(root, "SkyNext", 444, 202, 424, 22, "", F.mono, 17, C.amber, LEFT, 4)

	local quickKeys: { { button: TextButton, l1: TextLabel, l2: TextLabel } } = {}
	local quickIds: { string } = {}
	for i = 1, 6 do
		local col = (i - 1) % 3
		local row = (i - 1) // 3
		local b, cap = Kit.key(root, "Quick" .. i, 444 + col * 146, 237 + row * 71, 132, 60, 4)
		local l1 = text(cap, "Line1", 4, 4, 124, 26, "", F.key, 20, C.ink, CENTER, 6)
		local l2 = text(cap, "Line2", 4, 30, 124, 22, "", F.mono, 17, C.dim, CENTER, 6)
		quickKeys[i] = { button = b, l1 = l1, l2 = l2 }
		b.Activated:Connect(function()
			local id = quickIds[i]
			if id and view then
				ctx.request({ action = "Quick." .. id, scope = view.kind(), args = {} })
			end
		end)
	end

	stopAll.Activated:Connect(function()
		local now = os.clock()
		if now - armedAt <= Kit.T.arm then
			armedAt = -math.huge
			if view then
				ctx.request({ action = "Effect.StopAll", scope = view.kind(), args = {} })
			end
			ctx.rerender()
		else
			armedAt = now
			stopLine1.Text = "TAP AGAIN"
			task.delay(Kit.T.arm, function()
				if os.clock() - armedAt >= Kit.T.arm - 0.05 then
					ctx.rerender()
				end
			end)
		end
	end)

	local function render(s: any, v: any)
		view = v
		local air = s.air or {}
		-- the list
		Kit.clearList(list)
		table.clear(carts)
		for i, e in s.effects do
			table.insert(carts, Kit.cart(list, i, e, 408, true, ctx.stop, ctx.extend, 5))
		end
		empty.Visible = #s.effects == 0
		stopAll.Visible = #s.effects > 0
		if os.clock() - armedAt > Kit.T.arm then
			stopLine1.Text = "STOP ALL"
		end
		stopLine2.Text = string.format("%d ON AIR · %s", #s.effects, v.reach())

		-- the counters
		servers.Text = (if s.countStale then "~" else "") .. tostring(s.servers)
		players.Text = Kit.commas(s.players)
		here.Text = "#" .. s.here.id .. "·" .. tostring(s.here.players)

		-- the sky clock
		segments:ClearAllChildren()
		local phases = air.phases or {}
		local total = 0
		for _, p in phases do
			total += p.seconds
		end
		local x = 0
		for i, p in phases do
			local w = 424 * p.seconds / math.max(1, total)
			local seg = box(segments, "Phase" .. i, x, 0, w - (if i < #phases then 2 else 0), 30, C.well, 4)
			local cols = PHASE_COLORS[p.id]
			if cols then
				Kit.grad(seg, cols[1], cols[2])
			end
			x += w
		end
		needle.Position = UDim2.fromOffset(math.clamp(424 * (air.phaseAt or 0) - 2, 0, 420), -2)
		skyNext.Text = string.format("NOW %s · NEXT SKY %s %s", air.phase or "Day", air.nextSky or "?", Kit.clock(air.nextIn or 0))

		-- the quick keys
		local quick = air.quick or {}
		for i, q in quickKeys do
			local d = quick[i]
			q.button.Visible = d ~= nil
			quickIds[i] = if d then d.id else ""
			q.l1.Text = if d then d.line1 else ""
			q.l2.Text = if d then d.line2 else ""
		end
	end

	return {
		root = root,
		full = true,
		render = render,
		tick = function(t: number)
			Kit.tickCarts(carts, t)
		end,
	}
end

return AdminAir
