--!strict
-- Dig for Animals: Gui/AdminSky
-- Install: StarterPlayerScripts/Client/Gui/AdminSky (ModuleScript)
--
-- DIGCAST TX-1, page 3: SKY, weather (full width: twelve event keys need two rows of six). A band switch picks:
--   EVENTS    force one of GameConfig.SkyEvents' eleven events, or CLEAR SKY (back to the natural clock). Each key has a
--             spine in its mutation's colour, the mutation and its boost, and a drawn time mark (day disc, night crescent,
--             any: half disc). AUTO TIME sets Day or Night to suit the event; off, a mismatch turns the mark amber and the
--             confirm warns. A forced event starts on every server at one shared time; after it the seeded clock resumes.
--   CYCLE     set the phase (Dawn, Day, Dusk, Night) and hold it, or resume the natural cycle.
--   SCHEDULE  the next natural events from the seeded clock, each with SKIP and SWAP; queued admin actions with CANCEL.
-- Not wired.
--
-- state.sky = { band, phase, phaseLeft, now = { name, left }?, next = { name, startsIn }, events = { { id, name, mutation,
--   color, when, boost } }, pick, minutes, auto, live = { [id] = seconds left }, cyclePick, hold,
--   schedule = { { at, startsIn, id, name, color, when, mutation, queued? } } }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner, circle = Kit.box, Kit.text, Kit.corner, Kit.circle
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminSky = {}

local BANDS = { "EVENTS", "CYCLE", "SCHEDULE" }
local LENGTHS = { 1, 3, 5, 10, 15 }
local HOLDS = { 5, 10, 30 }
local PHASES = { "Dawn", "Day", "Dusk", "Night" }
local PHASE_COLORS = {
	Dawn = { Kit.C.dawnTop, Kit.C.dawnBottom },
	Day = { Kit.C.dayTop, Kit.C.dayBottom },
	Dusk = { Kit.C.duskTop, Kit.C.duskBottom },
	Night = { Kit.C.nightTop, Kit.C.nightBottom },
}
local CART_W = (856 - 5 * Kit.GAP) / 6

local function nextIn(list: { number }, v: number): number
	local i = table.find(list, v) or 0
	return list[i % #list + 1]
end

-- the drawn time mark, 14 units: day an amber disc, night a crescent (a disc with a cap-coloured disc over it), any a
-- half disc
local function timeMark(parent: Instance, x: number, y: number, when: string, color: Color3, cutColor: Color3, z: number): { Frame }
	local parts = {}
	if when == "Any" then
		local clip = box(parent, "Mark", x, y, 7, 14, nil, z)
		clip.ClipsDescendants = true
		table.insert(parts, circle(clip, "Disc", 7, 7, 14, color, z))
	else
		table.insert(parts, circle(parent, "Mark", x + 7, y + 7, 14, color, z))
		if when == "Night" then
			table.insert(parts, circle(parent, "Cut", x + 11, y + 5, 12, cutColor, z + 1))
		end
	end
	return parts
end

function AdminSky.new(deck: Frame, ctx: any)
	local view: any = nil
	local band = "EVENTS"
	local pick = "Aurora"
	local minutes = 3
	local auto = true
	local cyclePick = "Night"
	local hold = 10

	local root = box(deck, "Sky", 0, 0, Kit.W, Kit.H, nil, 3)
	local bandSwitch = Kit.band(root, "Band", 12, 78, 330, BANDS, function(b)
		band = b
		ctx.rerender()
	end, 4)
	local readout = box(root, "Readout", 353, 78, 243, 60, C.well, 4)
	corner(readout, 6)
	local read1 = text(readout, "Line1", 10, 6, 223, 22, "", F.mono, 17, C.amber, LEFT, 5)
	local read2 = text(readout, "Line2", 10, 32, 223, 22, "", F.mono, 17, C.dim, LEFT, 5)

	-------------------------------------------------------------------- EVENTS
	local events = box(root, "Events", 0, 0, Kit.W, Kit.H, nil, 4)
	local autoToggle = Kit.toggle(events, "AutoTime", 607, 78, 140, "AUTO TIME", function()
		auto = not auto
		ctx.rerender()
	end, 5)
	local lengthCycler = Kit.cycler(events, "Length", 758, 78, 110, "LENGTH", function()
		minutes = nextIn(LENGTHS, minutes)
		ctx.rerender()
	end, 5)
	local carts: { [string]: { button: TextButton, cap: Frame, stroke: UIStroke, line2: TextLabel, liveDot: Frame, marks: { Frame }, when: string } } = {}
	local cartOrder: { string } = {}
	local cartHolder = box(events, "Carts", 0, 0, Kit.W, Kit.H, nil, 5)
	local info = text(events, "Info", 12, 282, 856, 22, "", F.body, 17, C.dim, LEFT, 5)
	local fire = Kit.fireKey(events, "ForceSlot", 12, 308, 536, function(mode)
		if mode ~= "idle" or not view then
			return
		end
		if pick == "Clear" then
			ctx.request({ action = "Sky.Clear", scope = view.kind(), args = {} })
		else
			ctx.request({ action = "Sky.Force", scope = view.kind(), args = { eventId = pick, minutes = minutes, autoTime = auto } })
		end
	end, 5)
	local extendKey, _, extendLegend = Kit.legendKey(events, "Extend", 559, 308, 149, 60, "+3 MIN", F.mono, 20, 5)
	extendLegend.TextColor3 = C.amber
	local stopKey, stopCap, stopLegend = Kit.legendKey(events, "StopForced", 719, 308, 149, 60, "STOP", F.silk, 17, 5)
	Kit.stroke(stopCap, 2, C.stopEdge)
	stopLegend.TextColor3 = C.redGlow
	local afterNote = text(events, "AfterNote", 559, 308, 309, 60, "After a forced event the natural clock resumes.", F.body, 17, C.dim, LEFT, 5)
	afterNote.TextWrapped = true
	extendKey.Activated:Connect(function()
		if view then
			ctx.request({ action = "Sky.Extend", scope = view.kind(), args = { eventId = pick, minutes = 3 } })
		end
	end)
	stopKey.Activated:Connect(function()
		if view then
			ctx.request({ action = "Sky.Clear", scope = view.kind(), args = { eventId = pick } })
		end
	end)

	local function buildCarts(list: { any })
		cartHolder:ClearAllChildren()
		table.clear(carts)
		table.clear(cartOrder)
		local all = table.clone(list)
		table.insert(all, { id = "Clear", name = "CLEAR SKY", when = "", color = C.dim })
		for i, e in all do
			local col = (i - 1) % 6
			local row = (i - 1) // 6
			local b, cap = Kit.key(cartHolder, "Sky" .. e.id, 12 + col * (CART_W + Kit.GAP), 149 + row * 71, CART_W, 60, 6)
			local spine = box(cap, "Spine", 0, 0, 6, 56, e.color, 8)
			corner(spine, 3)
			local s = Kit.stroke(cap, 2, C.amber, 1)
			local nameX = 12
			if e.id == "Clear" then
				for _, r in { 45, -45 } do
					local bar = Kit.make("Frame", { Name = "X", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(20, 16), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = C.ink, Rotation = r, ZIndex = 9 }, cap)
					corner(bar, 1)
				end
				nameX = 32
			end
			text(cap, "Name", nameX, 4, CART_W - nameX - 6, 24, string.upper(e.name), F.key, 18, C.ink, LEFT, 9)
			local line2 = text(cap, "Line2", 12, 30, CART_W - 40, 22, "", F.mono, 17, C.dim, LEFT, 9)
			local liveDot = circle(cap, "Live", 18, 41, 10, C.red, 9)
			liveDot.Visible = false
			local marks = if e.when ~= "" then timeMark(cap, CART_W - 24, 34, e.when, C.amber, C.capBottom, 9) else {}
			carts[e.id] = { button = b, cap = cap, stroke = s, line2 = line2, liveDot = liveDot, marks = marks, when = e.when }
			table.insert(cartOrder, e.id)
			b.Activated:Connect(function()
				pick = e.id
				ctx.rerender()
			end)
		end
	end

	-------------------------------------------------------------------- CYCLE
	local cycle = box(root, "Cycle", 0, 0, Kit.W, Kit.H, nil, 4)
	local holdCycler = Kit.cycler(cycle, "Hold", 607, 78, 261, "HOLD FOR", function()
		hold = nextIn(HOLDS, hold)
		ctx.rerender()
	end, 5)
	local phaseKeys: { [string]: { cap: Frame, legend: TextLabel, now: Frame } } = {}
	local phaseW = (856 - 3 * Kit.GAP) / 4
	for i, ph in PHASES do
		local b, cap = Kit.key(cycle, "Phase" .. ph, 12 + (i - 1) * (phaseW + Kit.GAP), 149, phaseW, 128, 5)
		local swatch = box(cap, "Horizon", 8, 8, phaseW - 16, 70, C.well, 7)
		corner(swatch, 4)
		Kit.grad(swatch, PHASE_COLORS[ph][1], PHASE_COLORS[ph][2])
		local legend = text(cap, "Legend", 8, 84, phaseW - 16, 34, string.upper(ph), F.key, 20, C.ink, CENTER, 7)
		local nowChip = box(cap, "Now", 14, 14, 52, 22, C.well, 8)
		corner(nowChip, 4)
		text(nowChip, "Text", 0, 0, 52, 22, "NOW", F.mono, 17, C.amber, CENTER, 9)
		phaseKeys[ph] = { cap = cap, legend = legend, now = nowChip }
		b.Activated:Connect(function()
			cyclePick = ph
			ctx.rerender()
		end)
	end
	local cycleFire = Kit.fireKey(cycle, "SetSlot", 12, 308, 536, function(mode)
		if mode == "idle" and view then
			ctx.request({ action = "Cycle.Set", scope = view.kind(), args = { phase = cyclePick, minutes = hold } })
		end
	end, 5)
	local resume = Kit.legendKey(cycle, "Resume", 559, 308, 309, 60, "RESUME NATURAL CYCLE", F.key, 20, 5)
	resume.Activated:Connect(function()
		if view then
			ctx.request({ action = "Cycle.Resume", scope = view.kind(), args = {} })
		end
	end)

	-------------------------------------------------------------------- SCHEDULE
	local schedule = box(root, "Schedule", 0, 0, Kit.W, Kit.H, nil, 4)
	text(schedule, "Note", 607, 78, 261, 60, "The seeded clock, the same on every server.", F.body, 17, C.dim, LEFT, 5).TextWrapped = true
	local rows = Kit.list(schedule, "Rows", 12, 149, 856, 219, Kit.GAP, 5)

	local function renderSchedule(list: { any })
		Kit.clearList(rows)
		for i, r in list do
			local row = box(rows, "Row" .. i, 0, 0, 848, 60, C.faceTop, 6)
			row.LayoutOrder = i
			corner(row, 6)
			text(row, "At", 14, 0, 70, 60, r.at, F.mono, 20, C.amber, LEFT, 7)
			text(row, "In", 90, 0, 120, 60, if r.queued then "QUEUED" else "in " .. Kit.clock(r.startsIn), F.mono, 17, if r.queued then C.amber else C.dim, LEFT, 7)
			local spine = box(row, "Spine", 214, 8, 6, 44, r.color or C.dim, 7)
			corner(spine, 3)
			text(row, "Name", 230, 0, 210, 60, r.name, F.bodyBold, 18, C.ink, LEFT, 7)
			if r.queued then
				text(row, "What", 440, 0, 300, 60, r.queued, F.body, 17, C.dim, LEFT, 7)
				local cancel = Kit.legendKey(row, "Cancel" .. i, 752, 0, 96, 60, "CANCEL", F.key, 20, 8)
				cancel.Activated:Connect(function()
					if view then
						ctx.request({ action = "Schedule.Cancel", scope = view.kind(), args = { id = r.id } })
					end
				end)
			else
				timeMark(row, 446, 23, r.when, C.amber, C.faceTop, 8)
				text(row, "When", 468, 0, 70, 60, string.upper(r.when), F.mono, 17, C.dim, LEFT, 7)
				text(row, "Mutation", 544, 0, 100, 60, r.mutation or "", F.mono, 17, C.dim, LEFT, 7)
				local skip = Kit.legendKey(row, "Skip" .. i, 645, 0, 96, 60, "SKIP", F.key, 20, 8)
				local swap = Kit.legendKey(row, "Swap" .. i, 752, 0, 96, 60, "SWAP", F.key, 20, 8)
				skip.Activated:Connect(function()
					if view then
						ctx.request({ action = "Sky.Skip", scope = view.kind(), args = { occurrence = r.at } })
					end
				end)
				swap.Activated:Connect(function()
					if view then
						ctx.request({ action = "Sky.Swap", scope = view.kind(), args = { occurrence = r.at, eventId = pick } })
					end
				end)
			end
		end
	end

	local function render(s: any, v: any)
		view = v
		local sky = s.sky or {}
		bandSwitch.set(band)
		events.Visible = band == "EVENTS"
		cycle.Visible = band == "CYCLE"
		schedule.Visible = band == "SCHEDULE"
		read1.Text = if sky.now then string.format("NOW %s %s", sky.now.name, Kit.clock(sky.now.left)) else string.format("NOW %s · %s", sky.phase or "Day", Kit.clock(sky.phaseLeft or 0))
		read2.Text = if sky.next then string.format("NEXT %s %s", sky.next.name, Kit.clock(sky.next.startsIn)) else ""
		local reach = v.reach(true)

		if band == "EVENTS" then
			autoToggle.set(auto)
			lengthCycler.set(tostring(minutes) .. " MIN")
			local live = sky.live or {}
			local picked: any = nil
			for _, e in sky.events or {} do
				if e.id == pick then
					picked = e
				end
			end
			for id, c in carts do
				local on = id == pick
				Kit.latch(c.cap, on)
				c.stroke.Transparency = if on then 0 else 1
				local left = live[id]
				c.liveDot.Visible = left ~= nil
				local e: any = nil
				for _, ev in sky.events or {} do
					if ev.id == id then
						e = ev
					end
				end
				if left then
					c.line2.Position = UDim2.fromOffset(28, 30)
					c.line2.Text = Kit.clock(left)
					c.line2.TextColor3 = C.red
				else
					c.line2.Position = UDim2.fromOffset(12, 30)
					c.line2.Text = if e then string.format("%s x%d", e.mutation, e.boost or 4) else "natural"
					c.line2.TextColor3 = C.dim
				end
				-- off AUTO TIME, an event whose time does not match now gets an amber mark
				local mismatch = not auto and e ~= nil and e.when ~= "Any" and e.when ~= (if sky.phase == "Night" then "Night" else "Day")
				for _, m in c.marks do
					if m.Name == "Cut" then
						m.BackgroundColor3 = if on then C.capDown else C.capBottom
					else
						m.BackgroundColor3 = if mismatch then C.redGlow else C.amber
					end
				end
			end
			local liveLeft = live[pick]
			extendKey.Visible = liveLeft ~= nil
			stopKey.Visible = liveLeft ~= nil
			afterNote.Visible = liveLeft == nil
			if pick == "Clear" then
				info.Text = "CLEAR SKY ends a forced event and hands the sky back to the natural clock."
				info.TextColor3 = C.dim
				fire.set(v.fire("CLEAR SKY", "BACK TO THE NATURAL CLOCK · " .. reach))
			elseif picked then
				local whenText = if picked.when == "Any" then "any time" else string.lower(picked.when) .. " event"
				local mismatch = not auto and picked.when ~= "Any" and picked.when ~= (if sky.phase == "Night" then "Night" else "Day")
				if mismatch then
					info.Text = string.format("%s is a %s and it is %s now: AUTO TIME is off, so the confirm will warn.", string.upper(picked.name), whenText, sky.phase or "Day")
					info.TextColor3 = C.amber
				else
					info.Text = string.format("%s: %s x%d as likely · %s%s", string.upper(picked.name), picked.mutation, picked.boost or 4, whenText, if auto and picked.when ~= "Any" then " · AUTO TIME sets " .. picked.when else "")
					info.TextColor3 = C.dim
				end
				fire.set(v.fire("FORCE", string.format("%s · %d MIN · %s", string.upper(picked.name), minutes, reach)))
			end
		elseif band == "CYCLE" then
			holdCycler.set(tostring(hold) .. " MIN")
			for ph, k in phaseKeys do
				local on = ph == cyclePick
				Kit.latch(k.cap, on)
				k.legend.TextColor3 = if on then C.amber else C.ink
				k.now.Visible = ph == sky.phase
			end
			cycleFire.set(v.fire("SET PHASE", string.format("%s · HOLD %d MIN · %s", string.upper(cyclePick), hold, reach)))
		else
			renderSchedule(sky.schedule or {})
		end
	end

	local function set(s: any)
		local sky = s.sky
		if not sky then
			return
		end
		band = sky.band or band
		pick = sky.pick or pick
		minutes = sky.minutes or minutes
		auto = sky.auto ~= false
		cyclePick = sky.cyclePick or cyclePick
		hold = sky.hold or hold
		buildCarts(sky.events or {})
	end

	return {
		root = root,
		full = true,
		render = render,
		set = set,
		tick = function(t: number)
			fire.tick(t)
			cycleFire.tick(t)
		end,
	}
end

return AdminSky
