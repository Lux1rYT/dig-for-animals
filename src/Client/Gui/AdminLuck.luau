--!strict
-- Dig for Animals: Gui/AdminLuck
-- Install: StarterPlayerScripts/Client/Gui/AdminLuck (ModuleScript)
--
-- DIGCAST TX-1, page 4: SERVER LUCK (the approved sample, G36). Two detent faders (MULTIPLIER x2 x3 x5 x10 x?, DURATION
-- 5m to 2h), the admin's own luck maths, and TRANSMIT. x? swaps the multiplier row for a thumbwheel (x1.5 to x20 in 0.5
-- steps; the server clamps it again). If server luck already runs in the reach, the readout says what it replaces.
-- Sends { action = "Luck.Set", scope, args = { mult, minutes } }. Not wired; untested in a live game.
--
-- state.luck = { now, left?, cap (GameConfig.Roll.maxLuck; 1e6 or more reads UNCAPPED), stops = { 2, 3, 5, 10 }, pick, minuteStops, minutes, shovel, snack, replaces?,
--   customMin?, customMax? }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner = Kit.box, Kit.text, Kit.corner
local LEFT, CENTER, RIGHT = Kit.LEFT, Kit.CENTER, Kit.RIGHT

local AdminLuck = {}

function AdminLuck.new(deck: Frame, ctx: any)
	local state: any = nil
	local pick, minutes = 3, 15
	local custom = false -- the x? thumbwheel is out
	local view: any = nil

	local root = box(deck, "Luck", 0, 0, Kit.W, Kit.H, nil, 3)
	Kit.tape(root, "Tape", 12, 78, 176, 32, "SERVER LUCK", F.tape, 20, -1.5, nil, nil, C.faceTop, 4)
	local readout = box(root, "Readout", 202, 78, 346, 32, C.well, 4)
	corner(readout, 4)
	local nowText = Kit.vfd(readout, "Now", 10, 0, 220, 32, 17, LEFT, 5)
	local capText = Kit.vfd(readout, "Cap", 230, 0, 106, 32, 17, RIGHT, 5)
	local replaceText = text(readout, "Replaces", 10, 0, 326, 32, "", F.mono, 17, C.amber, LEFT, 6)

	local function fader(name: string, y: number, label: string, onPick: (number) -> ()): { [string]: any }
		text(root, name .. "Label", 12, y - 20, 220, 18, label, F.silk, 17, C.dim, LEFT, 4)
		local row = box(root, name, 12, y, 536, 60, nil, 4)
		local groove = box(row, "Groove", 12, 27, 512, 6, C.well, 4)
		corner(groove, 3)
		box(row, "GrooveShine", 12, 33, 512, 1, C.bevel, 4)
		local o: { [string]: any } = { labels = {}, patches = {}, buttons = {}, row = row }
		for i = 1, 5 do
			local cx = 48 + 107 * (i - 1)
			box(row, "TickUp" .. i, cx - 1, 6, 2, 8, C.dim, 4)
			box(row, "TickDown" .. i, cx - 1, 46, 2, 8, C.dim, 4)
			local patch = box(row, "Patch" .. i, cx - 32, 16, 64, 28, C.faceTop, 5)
			corner(patch, 4)
			o.patches[i] = patch
			o.labels[i] = text(patch, "Text", 0, 0, 64, 28, "", F.mono, 22, C.dim, CENTER, 6)
			local b: TextButton = Kit.make("TextButton", { Name = name .. "Stop" .. i, Position = UDim2.fromOffset(cx - 48, 0), Size = UDim2.fromOffset(96, 60), BackgroundTransparency = 1, Text = "", ZIndex = 8 }, row)
			b.Activated:Connect(function()
				onPick(i)
			end)
			o.buttons[i] = b
		end
		local capHolder = box(row, "Cap", 0, 4, 96, 52, nil, 7)
		local capDepth = box(capHolder, "Depth", 0, 4, 96, 48, C.depth, 7)
		corner(capDepth, 6)
		local cap = box(capHolder, "Face", 0, 0, 96, 48, C.faderTop, 7)
		corner(cap, 6)
		Kit.grad(cap, C.faderTop, C.faderBottom)
		box(cap, "Grip", 18, 40, 60, 2, C.depth, 7)
		o.capText = text(cap, "Text", 0, 2, 96, 36, "", F.mono, 22, C.amber, CENTER, 7)
		o.cap = capHolder
		return o
	end

	local multFader = fader("Multiplier", 134, "MULTIPLIER", function(i)
		local s = state
		if s then
			local v = s.luck.stops[i]
			if v then
				pick = v
			else
				custom = true -- x?: the thumbwheel
				if pick < (s.luck.customMin or 1.5) then
					pick = s.luck.customMin or 1.5
				end
			end
			ctx.rerender()
		end
	end)
	local minuteFader = fader("Duration", 218, "DURATION", function(i)
		local s = state
		if s then
			minutes = s.luck.minuteStops[i] or minutes
			ctx.rerender()
		end
	end)

	-- the x? thumbwheel: [-] x7 [+] and STOPS (back to the detents)
	local wheel = box(root, "Wheel", 12, 134, 536, 60, nil, 4)
	wheel.Visible = false
	local minus, minusCap = Kit.key(wheel, "Minus", 0, 0, 96, 60, 5)
	text(minusCap, "Text", 0, 0, 96, 56, "-0.5", F.mono, 22, C.ink, CENTER, 7)
	local wheelWell = box(wheel, "Well", 107, 0, 204, 60, C.well, 5)
	corner(wheelWell, 6)
	local wheelText = Kit.vfd(wheelWell, "Value", 0, 0, 204, 60, 24, CENTER, 6)
	local plus, plusCap = Kit.key(wheel, "Plus", 322, 0, 96, 60, 5)
	text(plusCap, "Text", 0, 0, 96, 56, "+0.5", F.mono, 22, C.ink, CENTER, 7)
	local back, backCap = Kit.key(wheel, "Stops", 429, 0, 107, 60, 5)
	text(backCap, "Text", 0, 0, 107, 56, "STOPS", F.silk, 17, C.ink, CENTER, 7)
	local function nudge(d: number)
		local s = state
		if s then
			pick = math.clamp(pick + d, s.luck.customMin or 1.5, s.luck.customMax or 20)
			ctx.rerender()
		end
	end
	minus.Activated:Connect(function()
		nudge(-0.5)
	end)
	plus.Activated:Connect(function()
		nudge(0.5)
	end)
	back.Activated:Connect(function()
		custom = false
		local s = state
		if s and not table.find(s.luck.stops, pick) then
			pick = s.luck.stops[1]
		end
		ctx.rerender()
	end)

	local maths = text(root, "Maths", 12, 282, 536, 20, "", F.body, 17, C.dim, LEFT, 4)

	local fire = Kit.fireKey(root, "TransmitSlot", 12, 308, 536, function(mode)
		if mode == "idle" and view then
			ctx.request({ action = "Luck.Set", scope = view.kind(), args = { mult = pick, minutes = minutes } })
		end
	end, 4)

	local function setFader(o: { [string]: any }, values: { number }, chosen: number, fmt: (number) -> string)
		local at = 5 -- a value off the detents sits on x?
		for i, v in values do
			if v == chosen then
				at = i
			end
		end
		for i = 1, 5 do
			local v = values[i]
			o.labels[i].Text = if v then fmt(v) else "x?"
			o.patches[i].Visible = i ~= at
		end
		o.cap.Position = UDim2.fromOffset(107 * (at - 1), 4)
		o.capText.Text = if at == 5 and not values[5] then fmt(chosen) else fmt(values[at] or chosen)
	end

	local function render(s: any, v: any)
		view = v
		local luck = s.luck
		replaceText.Text = if luck.replaces then "REPLACES " .. luck.replaces else ""
		nowText.Visible = luck.replaces == nil
		nowText.Text = if luck.now > 1 then "NOW " .. Kit.mult(luck.now) .. " · " .. (if luck.left then Kit.clock(luck.left) else "ON") else "NOW x1 · OFF"
		-- the cap is what the server reports (GameConfig.Roll.maxLuck). Since D3's rarest-first roll that is only the 1e15
		-- sanity ceiling, so the readout says UNCAPPED and the maths leaves the cap out
		local capped = luck.cap ~= nil and luck.cap < 1e6
		capText.Text = if capped then "CAP " .. Kit.mult(luck.cap) else "UNCAPPED"
		multFader.row.Visible = not custom
		wheel.Visible = custom
		wheelText.Text = Kit.mult(pick)
		setFader(multFader, luck.stops, pick, Kit.mult)
		setFader(minuteFader, luck.minuteStops, minutes, Kit.minutesText)
		local total = luck.shovel * luck.snack * pick
		if capped then
			total = math.min(total, luck.cap)
			maths.Text = string.format("Shovel %s · snack %s · server %s = %s · cap %s", Kit.mult(luck.shovel), Kit.mult(luck.snack), Kit.mult(pick), Kit.mult(total), Kit.mult(luck.cap))
		else
			maths.Text = string.format("Shovel %s · snack %s · server %s = %s", Kit.mult(luck.shovel), Kit.mult(luck.snack), Kit.mult(pick), Kit.mult(total))
		end
		fire.set(v.fire("TRANSMIT", string.format("%s LUCK · %d MIN · %s", Kit.mult(pick), minutes, v.reach())))
	end

	local function set(s: any)
		state = s
		local luck = s.luck
		if luck then
			pick = luck.pick
			minutes = luck.minutes
			custom = luck.custom == true or not table.find(luck.stops, pick)
		end
	end

	return {
		root = root,
		full = false,
		render = render,
		set = set,
		tick = fire.tick,
	}
end

return AdminLuck
