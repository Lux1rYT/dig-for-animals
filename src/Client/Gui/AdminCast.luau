--!strict
-- Dig for Animals: Gui/AdminCast
-- Install: StarterPlayerScripts/Client/Gui/AdminCast (ModuleScript)
--
-- DIGCAST TX-1, page 2: CAST, messages. A band switch picks BANNER (the game's Announce banner), CHAT (a system line),
-- COUNTDOWN (a banner with a ticking clock, "Restart in 5:00") or POLL. The text field sits in the top of the plate so a
-- phone keyboard does not cover it; SAVED holds stored messages. Messages never confirm: TRANSMIT opens a 3 s abort window
-- instead (the fire key's ABORT state), and the server filters every message. Not wired.
--
-- state.cast = { band, text, style = "INFO" | "HYPE" | "ALERT", seconds, countdown (seconds), sign, savedOpen, saved = { string },
--   poll = { q, options = { string }, seconds, live = { id, votes = { number }, reporting, total, left }? } }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner = Kit.box, Kit.text, Kit.corner
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminCast = {}

local BANDS = { "BANNER", "CHAT", "COUNTDOWN", "POLL" }
local STYLES = { "INFO", "HYPE", "ALERT" }
local STYLE_INK = { INFO = Kit.C.tape, HYPE = Kit.C.amber, ALERT = Kit.C.redGlow }
local SHOW_SECONDS = { 5, 8, 12, 20 }
local COUNTDOWN_SECONDS = { 60, 120, 300, 600 }
local POLL_SECONDS = { 30, 60, 120 }
local MAX_TEXT, MAX_Q, MAX_OPTION = 120, 80, 24

local function nextIn(list: { number }, v: number): number
	local i = table.find(list, v) or 0
	return list[i % #list + 1]
end

function AdminCast.new(deck: Frame, ctx: any)
	local view: any = nil
	local band = "BANNER"
	local style = "INFO"
	local seconds, countdown, pollSeconds = 8, 300, 60
	local sign = false
	local savedOpen = false
	local saved: { string } = {}
	local live: any = nil

	local root = box(deck, "Cast", 0, 0, Kit.W, Kit.H, nil, 3)
	local bandSwitch = Kit.band(root, "Band", 12, 78, 536, BANDS, function(b)
		band = b
		savedOpen = false
		ctx.rerender()
	end, 4)

	-------------------------------------------------------------------- text modes
	local textMode = box(root, "TextMode", 0, 0, Kit.W, Kit.H, nil, 4)
	local message = Kit.field(textMode, "Message", 12, 149, 465, 76, "Type a message for every player in reach", MAX_TEXT, true, 5)
	local savedKey, savedCap, savedLegend = Kit.legendKey(textMode, "Saved", 488, 149, 60, 76, "SAVED", F.key, 18, 5)
	local styleKeys: { [string]: { cap: Frame, legend: TextLabel, button: TextButton } } = {}
	for i, st in STYLES do
		local b, cap, legend = Kit.legendKey(textMode, "Style" .. st, 12 + (i - 1) * 111, 236, 100, 60, st, F.key, 20, 5)
		legend.TextColor3 = STYLE_INK[st]
		styleKeys[st] = { cap = cap, legend = legend, button = b }
		b.Activated:Connect(function()
			style = st
			ctx.rerender()
		end)
	end
	local length = Kit.cycler(textMode, "Length", 345, 236, 100, "SHOW", function()
		if band == "COUNTDOWN" then
			countdown = nextIn(COUNTDOWN_SECONDS, countdown)
		else
			seconds = nextIn(SHOW_SECONDS, seconds)
		end
		ctx.rerender()
	end, 5)
	local signToggle = Kit.toggle(textMode, "Sign", 456, 236, 92, "SIGN", function()
		sign = not sign
		ctx.rerender()
	end, 5)
	local chatNote = text(textMode, "ChatNote", 12, 236, 433, 60, "Goes out as a system line in chat: no style, no length.", F.body, 17, C.dim, LEFT, 5)

	-- the saved messages, in the place of the field and the style row (they hide while it shows): four saved lines,
	-- + SAVE THIS and CLOSE
	local savedWell = box(textMode, "SavedList", 12, 149, 536, 147, C.well, 8)
	corner(savedWell, 8)
	local savedKeys: { { button: TextButton, label: TextLabel } } = {}
	for i = 1, 6 do
		local col = (i - 1) % 3
		local row = (i - 1) // 3
		local b, cap = Kit.key(savedWell, "SavedMsg" .. i, 8 + col * 178, 8 + row * 71, 167, 60, 9)
		cap.BackgroundColor3 = C.tape
		local g = cap:FindFirstChildOfClass("UIGradient")
		if g then
			g.Enabled = false
		end
		local label = text(cap, "Text", 6, 0, 155, 56, "", F.tape, 18, C.tapeInk, CENTER, 11)
		label.TextWrapped = true
		savedKeys[i] = { button = b, label = label }
		b.Activated:Connect(function()
			if i == 5 then
				table.insert(saved, message.box.Text) -- SAVE adds the current text
			elseif i == 6 then
				-- CLOSE
			else
				local t = saved[i]
				if t then
					message.set(t)
				end
			end
			savedOpen = false
			ctx.rerender()
		end)
	end
	savedKey.Activated:Connect(function()
		savedOpen = not savedOpen
		ctx.rerender()
	end)

	-------------------------------------------------------------------- poll mode
	local pollMode = box(root, "PollMode", 0, 0, Kit.W, Kit.H, nil, 4)
	local question = Kit.field(pollMode, "Question", 12, 149, 414, 60, "Ask every player a question", MAX_Q, false, 5)
	local open = Kit.cycler(pollMode, "Open", 437, 149, 111, "OPEN", function()
		pollSeconds = nextIn(POLL_SECONDS, pollSeconds)
		ctx.rerender()
	end, 5)
	local options: { Kit.Field } = {}
	for i = 1, 4 do
		options[i] = Kit.field(pollMode, "Option" .. i, 12 + (i - 1) * 136, 220, 125, 60, "Option " .. i, nil, false, 5)
		options[i].box.TextSize = 18
		options[i].box:GetPropertyChangedSignal("Text"):Connect(function()
			local b = options[i].box
			if #b.Text > MAX_OPTION then
				b.Text = b.Text:sub(1, MAX_OPTION)
			end
		end)
	end
	-- a running poll: bars in place of the option fields
	local bars = box(pollMode, "Live", 12, 220, 536, 76, nil, 6)
	local barRows: { { name: TextLabel, fill: Frame, pct: TextLabel, col: Frame } } = {}
	for i = 1, 4 do
		local col = box(bars, "Bar" .. i, (i - 1) * 136, 0, 125, 76, C.well, 6)
		corner(col, 6)
		local name = text(col, "Name", 8, 4, 109, 22, "", F.bodyBold, 17, C.ink, LEFT, 7)
		local track = box(col, "Track", 8, 32, 109, 12, C.seg, 7)
		corner(track, 3)
		local fill = box(track, "Fill", 0, 0, 0, 12, C.amber, 8)
		corner(fill, 3)
		local pct = text(col, "Pct", 8, 50, 109, 22, "", F.mono, 17, C.amber, LEFT, 7)
		barRows[i] = { name = name, fill = fill, pct = pct, col = col }
	end

	-------------------------------------------------------------------- fire
	local fire = Kit.fireKey(root, "TransmitSlot", 12, 308, 536, function(mode)
		if not view then
			return
		end
		if mode == "abort" then
			ctx.request({ action = "Msg.Abort", scope = view.kind(), args = {} })
			return
		elseif mode ~= "idle" then
			return
		end
		if band == "POLL" then
			if live then
				ctx.request({ action = "Poll.End", scope = view.kind(), args = { id = live.id } })
			else
				local opts = {}
				for _, f in options do
					if f.box.Text ~= "" then
						table.insert(opts, f.box.Text)
					end
				end
				ctx.request({ action = "Poll.Start", scope = view.kind(), args = { q = question.box.Text, options = opts, seconds = pollSeconds } })
			end
		elseif band == "CHAT" then
			ctx.request({ action = "Msg.Chat", scope = view.kind(), args = { text = message.box.Text, sign = sign } })
		elseif band == "COUNTDOWN" then
			ctx.request({ action = "Msg.Countdown", scope = view.kind(), args = { text = message.box.Text, seconds = countdown, sign = sign } })
		else
			ctx.request({ action = "Msg.Banner", scope = view.kind(), args = { text = message.box.Text, style = style, seconds = seconds, sign = sign } })
		end
	end, 4)

	local function render(s: any, v: any)
		view = v
		local cast = s.cast or {}
		live = if cast.poll then cast.poll.live else nil
		bandSwitch.set(band)
		local isPoll = band == "POLL"
		textMode.Visible = not isPoll
		pollMode.Visible = isPoll

		-- text modes
		local isChat = band == "CHAT"
		for st, k in styleKeys do
			k.button.Visible = not isChat
			Kit.latch(k.cap, st == style)
		end
		length.button.Visible = not isChat
		chatNote.Visible = isChat
		if length.caption then
			length.caption.Text = if band == "COUNTDOWN" then "COUNT" else "SHOW"
		end
		length.set(if band == "COUNTDOWN" then Kit.clock(countdown) else tostring(seconds) .. " s")
		signToggle.set(sign)
		savedWell.Visible = savedOpen and not isPoll
		Kit.latch(savedCap, savedOpen)
		savedLegend.TextColor3 = if savedOpen then C.amber else C.ink
		-- the list takes the field's and the style row's place
		if savedOpen then
			for _, k in styleKeys do
				k.button.Visible = false
			end
			length.button.Visible = false
			chatNote.Visible = false
		end
		signToggle.button.Visible = not savedOpen
		savedKey.Visible = not savedOpen
		local messageWell = message.box.Parent :: Frame
		messageWell.Visible = not savedOpen
		for i, k in savedKeys do
			if i == 5 then
				k.label.Text = "+ SAVE THIS"
			elseif i == 6 then
				k.label.Text = "CLOSE"
			else
				k.label.Text = saved[i] or ""
				k.button.Visible = saved[i] ~= nil
			end
		end

		-- poll mode
		open.set(tostring(pollSeconds) .. " s")
		bars.Visible = live ~= nil
		for i, f in options do
			f.box.Parent.Visible = live == nil
			local row = barRows[i]
			if live then
				local votes = live.votes[i]
				row.col.Visible = votes ~= nil
				local sum = 0
				for _, n in live.votes do
					sum += n
				end
				local share = if votes and sum > 0 then votes / sum else 0
				row.name.Text = f.box.Text
				row.fill.Size = UDim2.fromScale(share, 1)
				row.pct.Text = if votes then string.format("%d%% · %s", math.floor(share * 100 + 0.5), Kit.commas(votes)) else ""
			end
		end

		-- the fire key
		local reach = v.reach()
		if isPoll then
			if live then
				fire.set(v.fire("END POLL", string.format("REPORTING %d/%d · %s LEFT", live.reporting, live.total, Kit.clock(live.left))))
			else
				fire.set(v.fire("START POLL", string.format("%d s · %s", pollSeconds, reach)))
			end
		elseif isChat then
			fire.set(v.fire("TRANSMIT", "CHAT · " .. reach))
		elseif band == "COUNTDOWN" then
			fire.set(v.fire("TRANSMIT", string.format("COUNTDOWN · %s · %s", Kit.clock(countdown), reach)))
		else
			fire.set(v.fire("TRANSMIT", string.format("BANNER · %s · %d s · %s", style, seconds, reach)))
		end
	end

	local function set(s: any)
		local cast = s.cast
		if not cast then
			return
		end
		band = cast.band or band
		style = cast.style or style
		seconds = cast.seconds or seconds
		countdown = cast.countdown or countdown
		sign = cast.sign == true
		savedOpen = cast.savedOpen == true
		saved = table.clone(cast.saved or {})
		message.set(cast.text or "")
		local poll = cast.poll
		if poll then
			question.set(poll.q or "")
			pollSeconds = poll.seconds or pollSeconds
			for i, f in options do
				f.set((poll.options or {})[i] or "")
			end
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

return AdminCast
