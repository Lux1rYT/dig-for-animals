--!strict
-- Dig for Animals: Gui/AdminEvents
-- Install: StarterPlayerScripts/Client/Gui/AdminEvents (ModuleScript)
--
-- DIGCAST TX-1, page 5: EVENTS (beside the ON AIR bay, x 12..548). A band switch picks:
--   GOLD RUSH   RANDOM or one of the five biomes, and a length; the game's Gold Rush banner shows it. Gold Rush has no
--               rules in GameConfig yet, so what it does in a biome is the game-code chat's to define.
--   LUCKY BOOST gives every player in reach the game's Lucky Boost (GameConfig.LuckyHour: x2 for 15 min); stacks add time.
--               A toggle also gives it to players who join while it runs.
--   SCHEDULE    queued actions (kept in MemoryStore, so they run even if this server closes), each with CANCEL; QUEUE
--               repeats a recent action from the log after a delay.
-- Not wired.
--
-- state.events = { band, biome, minutes, biomes = { { id, name, color } }, lucky = { mult, minutes, stacks, joiners },
--   recent = { { id, label } }, recentPick, delay, queue = { { id, at, startsIn, label, scope } } }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner = Kit.box, Kit.text, Kit.corner
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminEvents = {}

local BANDS = { "GOLD RUSH", "LUCKY BOOST", "SCHEDULE" }
local LENGTHS = { 1, 3, 5, 10, 15 }
local DELAYS = { 5, 15, 30, 60, 120, 240 }
local STACK_LABELS = { "1 STACK", "2 STACKS", "3 STACKS", "4 STACKS" }

local function nextIn(list: { number }, v: number): number
	local i = table.find(list, v) or 0
	return list[i % #list + 1]
end

function AdminEvents.new(deck: Frame, ctx: any)
	local view: any = nil
	local band = "GOLD RUSH"
	local biome = "RANDOM"
	local minutes = 3
	local stacks = 1
	local joiners = true
	local recentPick = 1
	local delay = 30
	local data: any = {}

	local root = box(deck, "Events", 0, 0, Kit.W, Kit.H, nil, 3)
	local bandSwitch = Kit.band(root, "Band", 12, 78, 536, BANDS, function(b)
		band = b
		ctx.rerender()
	end, 4)
	local info = text(root, "Info", 12, 282, 536, 22, "", F.body, 17, C.dim, LEFT, 5)

	-------------------------------------------------------------------- GOLD RUSH
	local gold = box(root, "GoldRush", 0, 0, Kit.W, Kit.H, nil, 4)
	local biomeHolder = box(gold, "Biomes", 0, 0, Kit.W, Kit.H, nil, 5)
	local biomeKeys: { [string]: { cap: Frame, legend: TextLabel } } = {}
	local biomeW = (536 - 2 * Kit.GAP) / 3
	local goldFire = Kit.fireKey(gold, "GoldSlot", 12, 308, 414, function(mode)
		if mode == "idle" and view then
			ctx.request({ action = "Event.GoldRush", scope = view.kind(), args = { biome = biome, minutes = minutes } })
		end
	end, 5)
	local goldLength = Kit.cycler(gold, "Length", 437, 308, 111, "LENGTH", function()
		minutes = nextIn(LENGTHS, minutes)
		ctx.rerender()
	end, 5)

	local function buildBiomes(list: { any })
		biomeHolder:ClearAllChildren()
		table.clear(biomeKeys)
		local all = { { id = "RANDOM", name = "RANDOM", color = C.dim } }
		for _, b in list do
			table.insert(all, b)
		end
		for i, b in all do
			if i > 6 then
				break
			end
			local col = (i - 1) % 3
			local row = (i - 1) // 3
			local k, cap = Kit.key(biomeHolder, "Biome" .. b.id:gsub("%W", ""), 12 + col * (biomeW + Kit.GAP), 149 + row * 71, biomeW, 60, 6)
			local spine = box(cap, "Spine", 0, 0, 6, 56, b.color or C.dim, 8)
			corner(spine, 3)
			local legend = text(cap, "Legend", 12, 0, biomeW - 18, 56, string.upper(b.name), F.key, 20, C.ink, CENTER, 9)
			biomeKeys[b.id] = { cap = cap, legend = legend }
			k.Activated:Connect(function()
				biome = b.id
				ctx.rerender()
			end)
		end
	end

	-------------------------------------------------------------------- LUCKY BOOST
	local lucky = box(root, "LuckyHour", 0, 0, Kit.W, Kit.H, nil, 4)
	local stackBand = Kit.band(lucky, "Stacks", 12, 149, 536, STACK_LABELS, function(label)
		stacks = table.find(STACK_LABELS, label) or 1
		ctx.rerender()
	end, 5)
	local joinToggle = Kit.toggle(lucky, "Joiners", 12, 220, 300, "ALSO WHO JOINS", function()
		joiners = not joiners
		ctx.rerender()
	end, 5)
	local luckyWell = box(lucky, "Readout", 323, 220, 225, 60, C.well, 5)
	corner(luckyWell, 6)
	local luckyValue = Kit.vfd(luckyWell, "Value", 8, 4, 209, 30, 24, CENTER, 6)
	text(luckyWell, "Caption", 4, 34, 217, 22, "EACH PLAYER", F.silk, 17, C.dim, CENTER, 6)
	local luckyFire = Kit.fireKey(lucky, "LuckySlot", 12, 308, 536, function(mode)
		if mode == "idle" and view then
			ctx.request({ action = "Event.LuckyHour", scope = view.kind(), args = { stacks = stacks, joiners = joiners } })
		end
	end, 5)

	-------------------------------------------------------------------- SCHEDULE
	local schedule = box(root, "Schedule", 0, 0, Kit.W, Kit.H, nil, 4)
	local rows = Kit.list(schedule, "Rows", 12, 149, 536, 148, Kit.GAP, 5)
	local emptyQueue = text(schedule, "Empty", 12, 149, 536, 131, "Nothing queued. Pick a recent action and a delay, then QUEUE.", F.body, 17, C.dim, CENTER, 5)
	emptyQueue.TextWrapped = true
	local actionCycler = Kit.cycler(schedule, "Action", 12, 308, 200, "REPEAT", function()
		local n = #(data.recent or {})
		if n > 0 then
			recentPick = recentPick % n + 1
		end
		ctx.rerender()
	end, 5)
	local delayCycler = Kit.cycler(schedule, "Delay", 223, 308, 100, "IN", function()
		delay = nextIn(DELAYS, delay)
		ctx.rerender()
	end, 5)
	local queueFire = Kit.fireKey(schedule, "QueueSlot", 334, 308, 214, function(mode)
		local r = (data.recent or {})[recentPick]
		if mode == "idle" and view and r then
			ctx.request({ action = "Schedule.Add", scope = view.kind(), args = { fromLog = r.id, delayMinutes = delay } })
		end
	end, 5)

	local function renderQueue(list: { any })
		Kit.clearList(rows)
		emptyQueue.Visible = #list == 0
		for i, q in list do
			local row = box(rows, "Row" .. i, 0, 0, 528, 60, C.faceTop, 6)
			row.LayoutOrder = i
			corner(row, 6)
			text(row, "At", 12, 4, 80, 28, q.at, F.mono, 20, C.amber, LEFT, 7)
			text(row, "In", 12, 32, 80, 22, "in " .. Kit.minutesText(math.ceil((q.startsIn or 0) / 60)), F.mono, 17, C.dim, LEFT, 7)
			local cw = Kit.chip(row, 98, 19, q.scope, if q.scope == "ALL" or q.scope == "THIS" then q.scope else "SRV", 7)
			text(row, "What", 108 + cw, 0, 310 - cw, 60, q.label, F.bodyBold, 18, C.ink, LEFT, 7)
			local cancel = Kit.legendKey(row, "Cancel" .. i, 422, 0, 106, 60, "CANCEL", F.key, 20, 8)
			cancel.Activated:Connect(function()
				if view then
					ctx.request({ action = "Schedule.Cancel", scope = view.kind(), args = { id = q.id } })
				end
			end)
		end
	end

	local function render(s: any, v: any)
		view = v
		data = s.events or {}
		bandSwitch.set(band)
		gold.Visible = band == "GOLD RUSH"
		lucky.Visible = band == "LUCKY BOOST"
		schedule.Visible = band == "SCHEDULE"
		info.Visible = band ~= "SCHEDULE"
		local reach = v.reach(true)

		if band == "GOLD RUSH" then
			local name = "RANDOM"
			for id, k in biomeKeys do
				local on = id == biome
				Kit.latch(k.cap, on)
				k.legend.TextColor3 = if on then C.amber else C.ink
			end
			for _, b in data.biomes or {} do
				if b.id == biome then
					name = string.upper(b.name)
				end
			end
			goldLength.set(tostring(minutes) .. " MIN")
			info.Text = if biome == "RANDOM" then "The server picks the biome; the Gold Rush banner names it." else "The game's Gold Rush banner names " .. name .. "."
			goldFire.set(v.fire("GOLD RUSH", string.format("%s · %d MIN · %s", name, minutes, reach)))
		elseif band == "LUCKY BOOST" then
			local l = data.lucky or {}
			local per = l.minutes or 15
			stackBand.set(STACK_LABELS[stacks])
			joinToggle.set(joiners)
			luckyValue.Text = string.format("%s · %d MIN", Kit.mult(l.mult or 2), stacks * per)
			info.Text = string.format("%s luck from the game's Lucky Boost. Each stack adds %d min.", Kit.mult(l.mult or 2), per)
			luckyFire.set(v.fire("LUCKY BOOST", string.format("%s · %d MIN%s · %s", Kit.mult(l.mult or 2), stacks * per, if joiners then " · +JOINERS" else "", reach)))
		else
			local recent = data.recent or {}
			local r = recent[recentPick]
			actionCycler.set(if r then r.label else "NO ACTIONS")
			delayCycler.set(Kit.minutesText(delay))
			renderQueue(data.queue or {})
			local fv = v.fire("QUEUE", reach)
			if not r then
				fv.mode = "off"
			end
			queueFire.set(fv)
		end
	end

	local function set(s: any)
		local e = s.events
		if not e then
			return
		end
		band = e.band or band
		biome = e.biome or biome
		minutes = e.minutes or minutes
		stacks = (e.lucky and e.lucky.stacks) or stacks
		joiners = if e.lucky and e.lucky.joiners ~= nil then e.lucky.joiners else joiners
		recentPick = e.recentPick or recentPick
		delay = e.delay or delay
		buildBiomes(e.biomes or {})
	end

	return {
		root = root,
		full = false,
		render = render,
		set = set,
		tick = function(t: number)
			goldFire.tick(t)
			luckyFire.tick(t)
			queueFire.tick(t)
		end,
	}
end

return AdminEvents
