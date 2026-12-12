--!strict
-- Dig for Animals: Gui/AdminLog
-- Install: StarterPlayerScripts/Client/Gui/AdminLog (ModuleScript)
--
-- DIGCAST TX-1, page 8: LOG (full width). Filters ALL, LUCK, SKY, CAST, EVENTS, MOD, NET and ISSUES (partial, refused,
-- failed), and MINE (only your own). A row: time, admin and role, scope chip (ALL red, THIS cyan, SRV amber, UNIVERSE
-- plum), what was done, and the result as a Dymo strip tilted a little by its request id (42/42 green, 41/42 amber,
-- REFUSED red, FAILED black); a late ack restamps it. Tap a row to open it: the raw arguments and per-server result, and
-- RESEND MISSING (safe to repeat), REPEAT (runs the preview again) and STOP while it is still on air. The server keeps
-- the last 500 entries; rows from other admins arrive live. Not wired.
--
-- state.logAll = { filter, mine, open, rows = { { id, t, admin, role, scope, kind, what, result, args, detail, live,
--   mine, effect } } }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner = Kit.box, Kit.text, Kit.corner
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminLog = {}

local FILTERS = { "ALL", "LUCK", "SKY", "CAST", "EVENTS", "MOD", "NET", "ISSUES" }

local function isIssue(result: string): boolean
	if result == "REFUSED" or result == "FAILED" then
		return true
	end
	local a, b = result:match("^(%d+)/(%d+)$")
	return a ~= nil and a ~= b
end

-- a small, stable tilt from the request id (-2..+2 degrees)
local function tiltOf(id: string): number
	local h = 0
	for i = 1, #id do
		h = (h * 31 + string.byte(id, i)) % 1000
	end
	return (h % 5) - 2
end

-- the result as a Dymo strip, right-aligned at x1: green when all applied, amber when some, red refused, black failed
local function resultStrip(parent: Instance, x1: number, y: number, result: string, tilt: number, z: number)
	if result == "REFUSED" or result == "FAILED" then
		local w = math.ceil(Kit.monoWidth(result, 17)) + 10
		Kit.dymo(parent, x1 - w, y, result, z, tilt)
		return
	end
	local w = math.ceil(Kit.monoWidth(result, 17)) + 10
	local good = Kit.resultColor(result) == C.green
	local stamp = box(parent, "Dymo", x1 - w, y, w, 22, if good then C.greenDeep else C.amberDeep, z)
	stamp.Rotation = tilt
	corner(stamp, 2)
	text(stamp, "Text", 0, 0, w, 22, result, F.mono, 17, if good then C.green else C.amber, CENTER, z + 1)
end

function AdminLog.new(deck: Frame, ctx: any)
	local filter = "ALL"
	local mine = false
	local open: string? = nil

	local root = box(deck, "Log", 0, 0, Kit.W, Kit.H, nil, 3)
	local filterBand = Kit.band(root, "Filter", 12, 78, 745, FILTERS, function(f)
		filter = f
		ctx.rerender()
	end, 4)
	local mineToggle = Kit.toggle(root, "Mine", 768, 78, 100, "MINE", function()
		mine = not mine
		ctx.rerender()
	end, 4)
	local rows = Kit.list(root, "Rows", 12, 149, 856, 219, Kit.GAP, 4)
	local empty = text(root, "Empty", 12, 149, 856, 60, "Nothing logged for this filter.", F.body, 17, C.dim, CENTER, 4)

	local function renderRows(list: { any })
		Kit.clearList(rows)
		local n = 0
		for _, r in list do
			local keep = (filter == "ALL" or r.kind == filter or (filter == "ISSUES" and isIssue(r.result))) and (not mine or r.mine == true)
			if keep then
				n += 1
				local expanded = r.id == open
				local row = box(rows, "Row" .. n, 0, 0, 848, if expanded then 131 else 60, C.faceTop, 5)
				row.LayoutOrder = n
				corner(row, 6)
				local head: TextButton = Kit.make("TextButton", { Name = "Head" .. n, Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(848, 60), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 6 }, row)
				text(head, "Time", 12, 0, 62, 60, r.t, F.monoMed, 17, C.dim, LEFT, 7)
				text(head, "Admin", 80, 4, 140, 28, r.admin, F.bodyBold, 17, C.ink, LEFT, 7)
				text(head, "Role", 80, 32, 140, 22, r.role, F.mono, 17, C.dim, LEFT, 7)
				local kind = if r.scope == "ALL" or r.scope == "THIS" or r.scope == "UNIVERSE" then r.scope else "SRV"
				local cw = Kit.chip(head, 228, 19, r.scope, kind, 7)
				local whatX = 238 + cw
				text(head, "What", whatX, 0, 700 - whatX, 60, r.what, F.body, 18, C.ink, LEFT, 7)
				resultStrip(head, 836, 19, r.result, tiltOf(r.id), 7)
				head.Activated:Connect(function()
					open = if open == r.id then nil else r.id
					ctx.rerender()
				end)
				if expanded then
					local detail = text(row, "Detail", 12, 64, 450, 64, (r.args or "") .. "\n" .. (r.detail or ""), F.monoMed, 17, C.dim, LEFT, 6)
					detail.TextWrapped = true
					detail.TextYAlignment = Enum.TextYAlignment.Top
					local a, b = (r.result or ""):match("^(%d+)/(%d+)$")
					if a and b and a ~= b then
						local resend = Kit.legendKey(row, "Resend", 472, 71, 160, 60, "RESEND MISSING", F.key, 20, 6)
						resend.Activated:Connect(function()
							ctx.request({ action = "Log.ResendMissing", scope = { kind = "ALL" }, args = { id = r.id } })
						end)
					end
					local repeatKey = Kit.legendKey(row, "Repeat", 643, 71, 100, 60, "REPEAT", F.key, 20, 6)
					repeatKey.Activated:Connect(function()
						ctx.request({ action = "Log.Repeat", scope = { kind = r.scope }, args = { id = r.id } })
					end)
					if r.live and r.effect then
						Kit.stopKey(row, "Stop", 754, 71, function()
							ctx.stop(r.effect)
						end, 6)
					end
				end
			end
		end
		empty.Visible = n == 0
	end

	local function render(s: any, _v: any)
		local l = s.logAll or {}
		filterBand.set(filter)
		mineToggle.set(mine)
		renderRows(l.rows or {})
	end

	local function set(s: any)
		local l = s.logAll
		if not l then
			return
		end
		filter = l.filter or filter
		mine = l.mine == true
		open = l.open
	end

	return {
		root = root,
		full = true,
		render = render,
		set = set,
	}
end

return AdminLog
