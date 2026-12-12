--!strict
-- Dig for Animals: Gui/AdminNetwork
-- Install: StarterPlayerScripts/Client/Gui/AdminNetwork (ModuleScript)
--
-- DIGCAST TX-1, page 7: NETWORK (full width). Four counters (servers, players, the oldest heartbeat, servers on an old
-- place version) and a switch:
--   BOARD  one cell per server (not a tap): its player count, an occupancy fill from the bottom, a cyan ring on this
--          server, an amber corner on an old version, dimmed with a red dot when its heartbeat is stale, green as its ack
--          arrives after a transmission. Past 48 cells the last one reads +N.
--   TABLE  a row per server: health lamp (green under 30 s, amber stale, red missing), id, HERE, players, uptime, version,
--          TUNE (points THIS at that server: the lamp reads SRV id with an amber outline until untuned) and JOIN.
-- Actions: PING ALL (answered n/m in s), RESTART OLD (servers on old versions, confirms) and RESTART ALL (confirms with a
-- 1.5 s hold, players get a message and the countdown picked here). Not wired.
--
-- state.network = { band, servers = { { id, players, max, here, old, stale, missing, acked, uptime, version, beat } },
--   oldest, ping = { answered, total, seconds }?, warn }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner, circle = Kit.box, Kit.text, Kit.corner, Kit.circle
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminNetwork = {}

local BANDS = { "BOARD", "TABLE" }
local WARNS = { 30, 60, 120 }
local CELL, PITCH, PER_ROW, ROWS = 46, 54, 16, 3

function AdminNetwork.new(deck: Frame, ctx: any)
	local view: any = nil
	local band = "BOARD"
	local warn = 60

	local root = box(deck, "Network", 0, 0, Kit.W, Kit.H, nil, 3)
	local mServers = Kit.meter(root, "Servers", 12, 78, 140, "SERVERS", 4)
	local mPlayers = Kit.meter(root, "Players", 163, 78, 140, "PLAYERS", 4)
	local mOldest = Kit.meter(root, "Oldest", 314, 78, 140, "OLDEST", 4)
	local mOld = Kit.meter(root, "Outdated", 465, 78, 140, "OUTDATED", 4)
	local bandSwitch = Kit.band(root, "Band", 616, 78, 252, BANDS, function(b)
		band = b
		ctx.rerender()
	end, 4)

	-------------------------------------------------------------------- BOARD
	local board = box(root, "Board", 12, 149, 856, ROWS * PITCH, nil, 4)
	local cells: { { frame: Frame, fill: Frame, count: TextLabel, ring: UIStroke, notch: Frame, dot: Frame } } = {}
	for i = 1, PER_ROW * ROWS do
		local col = (i - 1) % PER_ROW
		local row = (i - 1) // PER_ROW
		local cell = box(board, "Cell" .. i, col * (CELL + 8), row * PITCH, CELL, CELL, C.well, 5)
		cell.ClipsDescendants = true
		corner(cell, 4)
		local fill = box(cell, "Fill", 0, CELL, CELL, 0, C.seg, 5)
		local count = text(cell, "Count", 0, 0, CELL, CELL, "", F.mono, 17, C.ink, CENTER, 7)
		local ring = Kit.stroke(cell, 2, C.cyan, 1)
		-- the amber corner: a square whose lower-left half the gradient makes clear (a rotated child would not clip)
		local notch = box(cell, "Notch", CELL - 14, 0, 14, 14, C.amber, 6)
		Kit.make("UIGradient", { Rotation = -45, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.5001, 0), NumberSequenceKeypoint.new(1, 0) }) }, notch)
		local dot = circle(cell, "Stale", 8, 8, 8, C.red, 7)
		cells[i] = { frame = cell, fill = fill, count = count, ring = ring, notch = notch, dot = dot }
	end

	-------------------------------------------------------------------- TABLE
	local tableFrame = box(root, "Table", 0, 0, Kit.W, Kit.H, nil, 4)
	local rows = Kit.list(tableFrame, "Rows", 12, 149, 856, 148, Kit.GAP, 5)

	local function renderTable(list: { any }, tuned: string?)
		Kit.clearList(rows)
		for i, sv in list do
			local row = box(rows, "Row" .. i, 0, 0, 848, 60, C.faceTop, 6)
			row.LayoutOrder = i
			corner(row, 6)
			local lampColor = if sv.missing then C.red elseif sv.stale then C.amber else C.green
			circle(row, "Health", 22, 30, 16, lampColor, 7)
			text(row, "Id", 40, 0, 70, 60, sv.id, F.mono, 20, if sv.id == tuned then C.amber else C.ink, LEFT, 7)
			if sv.here then
				Kit.chip(row, 112, 19, "HERE", "HERE", 7)
			end
			local track = box(row, "Track", 180, 26, 120, 8, C.well, 7)
			corner(track, 4)
			local bar = box(track, "Bar", 0, 0, 120 * math.clamp(sv.players / math.max(1, sv.max), 0, 1), 8, C.amber, 8)
			corner(bar, 4)
			text(row, "Players", 308, 0, 70, 60, string.format("%d/%d", sv.players, sv.max), F.mono, 17, C.ink, LEFT, 7)
			text(row, "Uptime", 384, 0, 90, 60, sv.uptime or "", F.mono, 17, C.dim, LEFT, 7)
			text(row, "Version", 478, 0, 110, 60, (sv.version or "") .. (if sv.old then " OLD" else ""), F.mono, 17, if sv.old then C.amber else C.dim, LEFT, 7)
			local isTuned = sv.id == tuned
			local tune, tuneCap, tuneLegend = Kit.legendKey(row, "Tune" .. i, 596, 0, 120, 60, if isTuned then "UNTUNE" else "TUNE", F.key, 20, 8)
			Kit.latch(tuneCap, isTuned)
			tuneLegend.TextColor3 = if isTuned then C.amber else C.ink
			tune.Activated:Connect(function()
				ctx.request({ action = "Net.Tune", scope = { kind = "THIS" }, args = { server = if isTuned then nil else sv.id } })
			end)
			if not sv.here then
				local join = Kit.legendKey(row, "Join" .. i, 727, 0, 121, 60, "JOIN", F.key, 20, 8)
				join.Activated:Connect(function()
					ctx.request({ action = "Net.Join", scope = { kind = "SERVER", id = sv.id }, args = {} })
				end)
			end
		end
	end

	-------------------------------------------------------------------- actions
	local function twoLineKey(name: string, x: number, w: number, line1: string): (TextButton, TextLabel)
		local b, cap = Kit.key(root, name, x, 308, w, 60, 4)
		text(cap, "Line1", 4, 3, w - 8, 28, line1, F.key, 20, C.ink, CENTER, 6)
		local l2 = text(cap, "Line2", 4, 30, w - 8, 22, "", F.mono, 17, C.dim, CENTER, 6)
		return b, l2
	end
	local ping, pingLine = twoLineKey("PingAll", 12, 200, "PING ALL")
	local restartOld, oldLine = twoLineKey("RestartOld", 223, 200, "RESTART OLD")
	local warnCycler = Kit.cycler(root, "Warn", 434, 308, 110, "WARN", function()
		local i = table.find(WARNS, warn) or 0
		warn = WARNS[i % #WARNS + 1]
		ctx.rerender()
	end, 4)
	local restartAll = Kit.fireKey(root, "RestartSlot", 555, 308, 313, function(mode)
		if mode == "idle" then
			ctx.request({ action = "Server.RestartAll", scope = { kind = "ALL" }, args = { warnSeconds = warn } })
		end
	end, 4)
	ping.Activated:Connect(function()
		ctx.request({ action = "Server.Ping", scope = { kind = "ALL" }, args = {} })
	end)
	restartOld.Activated:Connect(function()
		ctx.request({ action = "Server.RestartOld", scope = { kind = "ALL" }, args = { warnSeconds = warn } })
	end)

	local function render(s: any, v: any)
		view = v
		local n = s.network or {}
		local list = n.servers or {}
		bandSwitch.set(band)
		board.Visible = band == "BOARD"
		tableFrame.Visible = band == "TABLE"
		local players, old = 0, 0
		for _, sv in list do
			players += sv.players
			if sv.old then
				old += 1
			end
		end
		mServers.Text = (if s.countStale then "~" else "") .. tostring(#list)
		mPlayers.Text = Kit.commas(players)
		mOldest.Text = tostring(n.oldest or 0) .. " s"
		mOld.Text = tostring(old)

		if band == "BOARD" then
			local shown = #list
			local over = shown > #cells
			for i, c in cells do
				local sv = list[i]
				local plus = over and i == #cells
				c.frame.Visible = sv ~= nil
				if sv then
					c.count.Text = if plus then "+" .. tostring(shown - #cells + 1) else tostring(sv.players)
					local frac = if plus then 0 else math.clamp(sv.players / math.max(1, sv.max), 0, 1)
					c.fill.Size = UDim2.fromOffset(CELL, CELL * frac)
					c.fill.Position = UDim2.fromOffset(0, CELL * (1 - frac))
					c.fill.BackgroundColor3 = if sv.acked then C.greenDeep else C.seg
					c.ring.Transparency = if sv.here and not plus then 0 else 1
					c.ring.Color = if sv.id == v.tuned then C.amber else C.cyan
					c.notch.Visible = sv.old == true and not plus
					c.dot.Visible = (sv.stale or sv.missing) == true and not plus
					c.count.TextColor3 = if sv.acked then C.green elseif sv.stale or sv.missing then C.dim else C.ink
				end
			end
		else
			renderTable(list, v.tuned)
		end
		local p = n.ping
		pingLine.Text = if p then string.format("%d/%d IN %.1f s", p.answered, p.total, p.seconds) else "NOT YET"
		pingLine.TextColor3 = if p then Kit.resultColor(string.format("%d/%d", p.answered, p.total)) else C.dim
		oldLine.Text = string.format("%d SERVER%s", old, if old == 1 then "" else "S")
		warnCycler.set(tostring(warn) .. " s")
		local fv = v.fire("RESTART ALL", string.format("%d s WARNING · %d SRV", warn, #list))
		fv.all = true
		restartAll.set(fv)
	end

	local function set(s: any)
		local n = s.network
		if not n then
			return
		end
		band = n.band or band
		warn = n.warn or warn
	end

	return {
		root = root,
		full = true,
		render = render,
		set = set,
		tick = function(t: number)
			restartAll.tick(t)
		end,
	}
end

return AdminNetwork
