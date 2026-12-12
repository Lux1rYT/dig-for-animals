--!strict
-- Dig for Animals: Gui/AdminPanel
-- Install: StarterPlayerScripts/Client/Gui/AdminPanel (ModuleScript)
--
-- DIGCAST TX-1, the admin desk (round 31). Max (2026-12-05): "make an admin panel that i can send messages, change
-- weather events, change server luck and etc on ALL servers ... The GUI doesnt have to match the games theme just make it
-- unique and good, come up with ur own designs and more buttons if that is needed."
-- Picked by a design workflow (three directions and a judge): a warm graphite broadcast transmitter. A key-switch sets the
-- reach (THIS SERVER or ALL SERVERS). In ALL the frame turns red, a hazard tape runs under the header and every verb names
-- the reach. Running effects sit as cartridges in the ON AIR bay, each with a countdown and a STOP key.
-- The sample (the LUCK page) was approved as G36 on 2026-12-07 ("Yes, build the rest"); this is the whole desk: the shell
-- here and one module per page (AdminLuck, AdminAir, AdminCast, AdminSky, AdminEvents, AdminPlayers, AdminNetwork,
-- AdminLog) plus the SETUP drawer (AdminSetup), all built from AdminKit.
-- It renders what set() is given. Every action is a request: the server checks the admin (a list of user ids in config,
-- Max's choice 2026-12-07), the role and the limits, does the work and reports back; the GUI never decides an outcome.
-- Not wired; untested in a live game. Its own look (Max exempted it from the game's style): AdminKit, not Theme.
-- Canvas 880 x 448 units with one UIScale (0.749 on an iPhone 7, 0.737 on a Galaxy A16). The deck pages beside the bay use
-- x 12..548; AIR, SKY, PLAYERS, NETWORK and LOG use the full width (the bay hides): the 448-unit canvas leaves 290 units
-- of height per page, too little for their controls in 536 units.

local Motion = require(script.Parent.Motion)
local Kit = require(script.Parent.AdminKit)

local C, F = Kit.C, Kit.F
local W, H = Kit.W, Kit.H
local box, text, circle, corner, stroke, grad = Kit.box, Kit.text, Kit.circle, Kit.corner, Kit.stroke, Kit.grad
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminPanel = {}

-- the pages and the modules that draw them
local PAGE_MODULES = {
	AIR = "AdminAir",
	CAST = "AdminCast",
	SKY = "AdminSky",
	LUCK = "AdminLuck",
	EVENTS = "AdminEvents",
	PLAYERS = "AdminPlayers",
	NETWORK = "AdminNetwork",
	LOG = "AdminLog",
}

export type Handlers = {
	request: ((req: { [string]: any }) -> ())?, -- every action: { action, scope = { kind, id? }, args }
	execute: (() -> ())?, -- the confirm's hold finished
	stop: ((id: string) -> ())?,
	extend: ((id: string) -> ())?,
}

-- The state set() takes (the server's Hello and Push, gathered by the controller). Each page reads its own part:
--   scope "ALL" | "THIS"; tuned (a server id when NETWORK's TUNE points the reach at one server); servers, players,
--   here { id, players }; page; view ("idle" | "confirm" | "sent" | "partial" | "abort" | "undo": the current page's
--   fire key); confirm { summary, facts, hold }; tx { acks, total }; partial { applied, total }; window { left, length };
--   effects { Kit.Effect }; log { { t, scope, what, result } }; drawer (SETUP open); setup { ... }; dryRun;
--   luck, air, cast, sky, events, people (PLAYERS), network, logAll: see each page module.
export type State = { [string]: any }

export type Ctx = {
	request: (req: { [string]: any }) -> (),
	stop: (id: string) -> (),
	extend: (id: string) -> (),
	go: (page: string) -> (),
	rerender: () -> (),
	drawer: (open: boolean) -> (), -- the SETUP drawer (its scrim closes it)
}

-- what a page gets each render
export type View = {
	scope: string,
	all: boolean,
	tuned: string?,
	reach: (short: boolean?) -> string,
	fire: (line1: string, line2: string) -> Kit.FireView,
	kind: () -> { [string]: any },
}

function AdminPanel.new(gui: ScreenGui, handlers: Handlers?)
	local h: Handlers = handlers or {}
	local state: State? = nil
	local scope = "THIS" -- the reach of the next request (the panel opens on THIS)
	local page = "LUCK"
	local drawer = false
	local render: () -> ()

	local root = Kit.make("Frame", { Name = "DigcastTX", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.body, ZIndex = 1 }, gui)
	corner(root, 12)
	local frameStroke = stroke(root, 2, C.cyan)
	local uiScale = Kit.make("UIScale", { Scale = 0.749 }, root)

	-- screws: one in the header's free corner (CLOSE fills the other), two at the bank's ends
	for i, p in { { 8, 8, 12 }, { 3, 408, 140 }, { 865, 408, 33 } } do
		local s = circle(root, "Screw" .. i, p[1] + 6, p[2] + 6, 12, C.screw, 4)
		local slotMark = box(s, "Slot", 1, 5, 10, 2, C.slot, 4)
		slotMark.Rotation = p[3]
	end

	-------------------------------------------------------------------- header
	local header = box(root, "Header", 0, 0, W, 64, C.faceTop, 2)
	corner(header, 12)
	grad(header, C.faceTop, C.faceBottom)
	box(header, "Square", 0, 52, W, 12, C.faceBottom, 2) -- square bottom corners
	box(header, "Shine", 14, 0, W - 28, 1, C.bevel, 3)
	-- the vent grille lies under Roblox's own top-left buttons on phones (decoration only, never a tap)
	for i = 0, 4 do
		box(header, "Vent" .. i, 24, 13 + i * 8, 182, 4, C.well, 3)
		box(header, "VentShine" .. i, 24, 17 + i * 8, 182, 1, C.bevel, 3)
	end
	text(header, "Brand", 218, 7, 92, 24, "DIGCAST", F.silk, 18, C.ink, LEFT, 3)
	text(header, "Model", 312, 7, 60, 24, "TX-1", F.mono, 18, C.amber, LEFT, 3)
	local srvLine = text(header, "Server", 218, 33, 168, 22, "", F.mono, 17, C.dim, LEFT, 3)
	-- DRY RUN: a tape over the model tag (TX-1) while the server only rehearses
	local dryTape = Kit.tape(header, "DryRun", 314, 4, 76, 26, "DRY RUN", F.mono, 17, 3, C.amber, C.tapeInk, nil, 6)
	dryTape.Visible = false

	-- the scope key-switch
	local switch: TextButton = Kit.make("TextButton", { Name = "Scope", Position = UDim2.fromOffset(392, 2), Size = UDim2.fromOffset(248, 60), BackgroundColor3 = C.well, Text = "", AutoButtonColor = false, ZIndex = 3 }, header)
	corner(switch, 10)
	stroke(switch, 2, C.housingEdge)
	local function lamp(name: string, x: number, line1: string): (Frame, TextLabel, TextLabel, UIStroke)
		local l = box(switch, name, x, 6, 84, 48, C.lampOff, 4)
		corner(l, 6)
		local s = stroke(l, 2, C.cyan, 1)
		local a = text(l, "Line1", 0, 3, 84, 24, line1, F.silk, 18, C.dim, CENTER, 5)
		local b = text(l, "Line2", 0, 25, 84, 20, "", F.mono, 17, C.dim, CENTER, 5)
		return l, a, b, s
	end
	local thisLamp, thisA, thisB, thisStroke = lamp("ThisLamp", 4, "THIS")
	local allLamp, allA, allB, allStroke = lamp("AllLamp", 160, "ALL")
	local knob = circle(switch, "Knob", 124, 30, 56, C.knobTop, 4)
	grad(knob, C.knobTop, C.knobBottom)
	stroke(knob, 2, C.knobEdge)
	local slotBar = Kit.make("Frame", { Name = "Slot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(28, 28), Size = UDim2.fromOffset(8, 34), BackgroundColor3 = C.knobSlot, ZIndex = 5 }, knob)
	corner(slotBar, 4)
	circle(slotBar, "Index", 4, 4, 4, C.ink, 6)
	-- MOD actions act on the whole universe: a tape locks the switch while the MOD band is open
	local lockTape, lockText = Kit.tape(switch, "Lock", 8, 16, 232, 28, "", F.mono, 17, -1, C.plum, C.ink, nil, 8)
	lockTape.Visible = false

	-- TX and RX lamps (not taps)
	local tx = circle(header, "TX", 666, 23, 20, C.txIdle, 3)
	local rx = circle(header, "RX", 698, 23, 20, C.rxIdle, 3)
	text(header, "TXLabel", 651, 35, 30, 22, "TX", F.silk, 17, C.dim, CENTER, 3)
	text(header, "RXLabel", 683, 35, 30, 22, "RX", F.silk, 17, C.dim, CENTER, 3)

	local setButton, setCap = Kit.key(header, "Setup", 722, 2, 60, 60, 3)
	text(setCap, "Text", 0, 0, 60, 56, "SET", F.silk, 17, C.ink, CENTER, 5)
	local closeButton, closeCap = Kit.key(header, "Close", 814, 2, 60, 60, 3)
	for _, r in { 45, -45 } do
		local bar = Kit.make("Frame", { Name = "X", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(30, 28), Size = UDim2.fromOffset(4, 28), BackgroundColor3 = C.ink, Rotation = r, ZIndex = 5 }, closeCap)
		corner(bar, 2)
	end

	-------------------------------------------------------------------- scope tape
	local tapeHolder = box(root, "ScopeTape", 0, 64, W, 8, C.depth, 2)
	local hazardClip, hazardStrip = Kit.hazard(tapeHolder, "Hazard", 0, 0, W, 8, 3)
	local scopeLine = box(tapeHolder, "ThisLine", 0, 3, W, 2, C.cyan, 3)

	-------------------------------------------------------------------- plate (the deck and the bay)
	local plate = box(root, "Plate", 0, 72, W, 308, C.faceTop, 2)
	grad(plate, C.faceTop, C.faceBottom)
	local deck = box(root, "Deck", 0, 0, W, H, nil, 3) -- deck positions use the root's units

	-------------------------------------------------------------------- the ON AIR bay
	local bay = box(root, "Bay", 560, 78, 308, 296, C.well, 3)
	corner(bay, 8)
	stroke(bay, 1, C.bayEdge)
	local airDot = circle(bay, "AirDot", 18, 16, 12, C.red, 4)
	text(bay, "OnAir", 30, 4, 150, 24, "ON AIR", F.silk, 17, C.ink, LEFT, 4)
	local countChip = circle(bay, "Count", 283, 16, 26, C.red, 4)
	local countText = text(countChip, "Text", 0, 0, 26, 26, "", F.mono, 17, C.ink, CENTER, 5)
	local cartList = Kit.list(bay, "Carts", 12, 30, 290, 158, 6, 4)
	local emptyBay = text(bay, "Empty", 12, 30, 284, 158, "Nothing on air.", F.body, 17, C.dim, CENTER, 4)
	local logButton: TextButton = Kit.make("TextButton", { Name = "LogTail", Position = UDim2.fromOffset(12, 192), Size = UDim2.fromOffset(284, 102), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 4 }, bay)
	text(logButton, "Title", 0, 0, 120, 22, "LOG", F.silk, 17, C.dim, LEFT, 5)
	local logLines = box(logButton, "Lines", 0, 22, 284, 80, nil, 5)

	-------------------------------------------------------------------- preset bank
	local bank = box(root, "Bank", 0, 380, W, 68, nil, 2)
	box(bank, "Shine", 12, 0, W - 24, 2, C.bevel, 2)
	local presets: { [string]: { button: TextButton, cap: Frame, legend: TextLabel, pip: Frame } } = {}
	for i, name in Kit.PAGES do
		local b, cap = Kit.key(bank, "Preset" .. name, 17.5 + 107 * (i - 1), 4, 96, 60, 3)
		text(cap, "Num", 8, 3, 20, 18, tostring(i), F.mono, 17, C.dim, LEFT, 5)
		local pip = box(cap, "Pip", 70, 10, 18, 5, C.pipOff, 5)
		corner(pip, 2)
		local legend = text(cap, "Legend", 0, 22, 96, 30, name, F.key, 20, C.ink, CENTER, 5)
		presets[name] = { button = b, cap = cap, legend = legend, pip = pip }
		b.Activated:Connect(function()
			page = name
			drawer = false
			render()
		end)
	end
	local badge = circle(presets.AIR.button, "Badge", 91, 5, 26, C.red, 7)
	local badgeText = text(badge, "Text", 0, 0, 26, 26, "", F.mono, 17, C.ink, CENTER, 8)

	-------------------------------------------------------------------- the pages
	local ctx: Ctx = {
		request = function(req)
			local handler = h.request
			if handler then
				handler(req)
			end
		end,
		stop = function(id)
			local handler = h.stop
			if handler then
				handler(id)
			end
		end,
		extend = function(id)
			local handler = h.extend
			if handler then
				handler(id)
			end
		end,
		go = function(name)
			page = name
			drawer = false
			render()
		end,
		rerender = function()
			render()
		end,
		drawer = function(o)
			drawer = o
			render()
		end,
	}
	local pages: { [string]: any } = {}
	for name, moduleName in PAGE_MODULES do
		local m = script.Parent:FindFirstChild(moduleName)
		if m and m:IsA("ModuleScript") then
			pages[name] = (require(m) :: any).new(deck, ctx)
		end
	end

	-- the SETUP drawer slides over the bay
	local setupModule = script.Parent:FindFirstChild("AdminSetup")
	local setup: any = if setupModule and setupModule:IsA("ModuleScript") then (require(setupModule) :: any).new(root, ctx) else nil

	-------------------------------------------------------------------- the confirm cover (dims the plate and the bank only)
	local cover: TextButton = Kit.make("TextButton", { Name = "DetailCover", Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(W, H - 72), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, ZIndex = 40, Visible = false }, root)
	local card = box(cover, "Card", 160, 52, 560, 272, nil, 41)
	Kit.hazard(card, "Ring", 0, 0, 560, 272, 41)
	local inner = box(card, "Inner", 10, 10, 540, 252, C.cardFill, 42)
	local _, stampText = Kit.tape(inner, "Stamp", 16, 8, 250, 30, "CONFIRM BROADCAST", F.silk, 17, 1, C.refused, C.refusedInk, nil, 43)
	local statement: TextLabel = Kit.make("TextLabel", { Name = "Statement", Position = UDim2.fromOffset(16, 44), Size = UDim2.fromOffset(508, 70), BackgroundTransparency = 1, Text = "", FontFace = F.bodyBold, TextSize = 28, TextColor3 = C.ink, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Center, ZIndex = 43 }, inner)
	local factRows: { { TextLabel } } = {}
	for i = 1, 3 do
		local y = 116 + (i - 1) * 22
		factRows[i] = { text(inner, "FactKey" .. i, 16, y, 90, 22, "", F.mono, 17, C.dim, LEFT, 43), text(inner, "FactValue" .. i, 106, y, 418, 22, "", F.mono, 17, C.ink, LEFT, 43) }
	end
	local cancelButton, cancelCap = Kit.key(inner, "Cancel", 16, 186, 180, 60, 43)
	text(cancelCap, "Text", 0, 0, 180, 56, "CANCEL", F.silk, 17, C.ink, CENTER, 45)
	local holdButton: TextButton = Kit.make("TextButton", { Name = "Hold", Position = UDim2.fromOffset(210, 186), Size = UDim2.fromOffset(314, 60), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 43 }, inner)
	local holdDepth = box(holdButton, "Depth", 0, 4, 314, 56, C.redDeep, 43)
	corner(holdDepth, 8)
	local holdCap = box(holdButton, "Cap", 0, 0, 314, 56, C.red, 44)
	holdCap.ClipsDescendants = true
	corner(holdCap, 8)
	grad(holdCap, C.red, C.redDeep)
	stroke(holdCap, 2, C.redGlow)
	local holdFill = box(holdCap, "Fill", 0, 0, 0, 56, C.amber, 45)
	holdFill.BackgroundTransparency = 0.35
	local holdText = text(holdCap, "Text", 0, 0, 314, 56, "HOLD TO TRANSMIT", F.silk, 17, C.redText, CENTER, 46)

	-- holding: the fill grows over the server's hold time, then the request goes; let go early and it drains
	local holding = false
	local holdStart = 0
	local holdSeconds = 0.8
	holdButton.InputBegan:Connect(function(input)
		if Kit.tapped(input) then
			holding = true
			holdStart = Motion.now()
			holdText.Text = "KEEP HOLDING"
			Motion.run(function()
				if not holding then
					return true
				end
				local a = math.clamp((Motion.now() - holdStart) / holdSeconds, 0, 1)
				holdFill.Size = UDim2.fromOffset(314 * a, 56)
				if a >= 1 then
					holding = false
					local handler = h.execute
					if handler then
						handler()
					end
					return true
				end
				return false
			end, holdButton)
		end
	end)
	holdButton.InputEnded:Connect(function(input)
		if Kit.tapped(input) and holding then
			holding = false
			holdText.Text = "HOLD TO TRANSMIT"
			game:GetService("TweenService"):Create(holdFill, TweenInfo.new(0.15), { Size = UDim2.fromOffset(0, 56) }):Play()
		end
	end)

	-------------------------------------------------------------------- the closed puck
	local puck: TextButton = Kit.make("TextButton", { Name = "OpenPuck", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(60, 60), BackgroundColor3 = C.capTop, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 1 }, gui)
	corner(puck, 10)
	stroke(puck, 2, C.depth)
	local puckScale = Kit.make("UIScale", { Scale = 0.749 }, puck)
	Kit.waves(puck, 22, 30, C.ink, 2)
	local puckDot = circle(puck, "OnAir", 50, 10, 12, C.red, 3)

	---------------------------------------------------------------------------
	-- rendering
	---------------------------------------------------------------------------

	local function setLamp(l: Frame, a: TextLabel, b: TextLabel, s: UIStroke, lit: boolean, color: Color3, deep: Color3, ink: Color3, thick: number, transparency: number)
		l.BackgroundColor3 = if lit then deep else C.lampOff
		s.Color = color
		s.Thickness = thick
		s.Transparency = if lit then transparency else 1
		a.TextColor3 = if lit then ink else C.dim
		b.TextColor3 = if lit then ink else C.dim
	end

	local carts: { Kit.Cart } = {}

	local function renderCarts(s: State)
		Kit.clearList(cartList)
		table.clear(carts)
		for i, e in s.effects do
			table.insert(carts, Kit.cart(cartList, i, e, 280, false, ctx.stop, nil, 4))
		end
		emptyBay.Visible = #s.effects == 0
	end

	local function renderLog(s: State)
		logLines:ClearAllChildren()
		local adv = 17 * Kit.MONO_ADVANCE
		for i, l in s.log do
			if i > 4 then
				break
			end
			local y = (i - 1) * 20
			local x = 0
			local function seg(str: string, color: Color3)
				local w = Kit.monoWidth(str, 17)
				text(logLines, "Seg", x, y, w + 2, 20, str, F.monoMed, 17, color, LEFT, 6)
				x += w + adv
			end
			seg(l.t, C.dim)
			seg(l.scope, if l.scope == "ALL" then C.red elseif l.scope == "THIS" then C.cyan else C.amber)
			seg(l.what, C.ink)
			if l.result == "REFUSED" or l.result == "FAILED" then
				Kit.dymo(logLines, x - 2, y, l.result, 6)
			else
				seg(l.result, Kit.resultColor(l.result))
			end
		end
	end

	-- what each page gets: the reach and a fire key view for its own state
	local function makeView(s: State): View
		local all = scope == "ALL"
		local tuned: string? = if not all then s.tuned else nil
		local function reach(short: boolean?): string
			return Kit.reach(scope, s.servers, s.here.id, tuned, short)
		end
		return {
			scope = scope,
			all = all,
			tuned = tuned,
			reach = reach,
			fire = function(line1: string, line2: string): Kit.FireView
				local mine = (s.page or "LUCK") == page
				local v = if mine then (s.view or "idle") else "idle"
				local tx = s.tx
				local partial = s.partial
				local window = s.window
				if v == "sent" and tx then
					return { mode = "sent", all = all, line1 = "TRANSMITTING", line2 = string.format("SENT · ACK %d/%d", tx.acks, tx.total), acks = tx.acks, total = tx.total }
				elseif v == "partial" and partial then
					return { mode = "partial", all = all, line1 = line1, line2 = line2, applied = partial.applied, total = partial.total }
				elseif v == "abort" and window then
					return { mode = "abort", all = all, line1 = string.format("SENDING IN %d", math.ceil(window.left)), line2 = "TAP TO ABORT", left = window.left, window = window.length }
				elseif v == "undo" and window then
					return { mode = "undo", all = all, line1 = string.format("UNDO · %d s", math.ceil(window.left)), line2 = "DONE ON " .. reach(true) .. " · TAP TO UNDO", left = window.left, window = window.length }
				end
				return { mode = "idle", all = all, line1 = line1, line2 = line2 }
			end,
			kind = function()
				if all then
					return { kind = "ALL" }
				elseif tuned then
					return { kind = "SERVER", id = tuned }
				end
				return { kind = "THIS" }
			end,
		}
	end

	render = function()
		local s = state
		if not s then
			return
		end
		local all = scope == "ALL"
		local tuned: string? = if not all then s.tuned else nil
		local view = s.view or "idle"
		-- the frame says the reach: the key, the lamps, the stroke and the tape (amber when tuned to one server)
		frameStroke.Color = if all then C.red elseif tuned then C.amber else C.cyan
		slotBar.Rotation = if all then 40 else -40
		setLamp(thisLamp, thisA, thisB, thisStroke, not all, if tuned then C.amber else C.cyan, if tuned then C.amberDeep else C.cyanDeep, C.lampThisText, 2, 0)
		setLamp(allLamp, allA, allB, allStroke, all, C.redGlow, C.redDeep, C.lampAllText, 3, 0.2)
		thisA.Text = if tuned then "SRV" else "THIS"
		thisB.Text = if tuned then tuned else "#" .. s.here.id
		allB.Text = (if s.countStale then "~" else "") .. tostring(s.servers) .. " SRV"
		hazardClip.Visible = all
		scopeLine.Visible = not all
		scopeLine.BackgroundColor3 = if tuned then C.amber else C.cyan
		srvLine.Text = string.format("SRV %s · %d ON", s.here.id, s.here.players)
		dryTape.Visible = s.dryRun == true

		-- the page, and the bay beside it unless the page takes the full width or the drawer covers it
		local current = pages[page]
		local full = current ~= nil and current.full == true
		local v = makeView(s)
		for name, p in pages do
			p.root.Visible = name == page
		end
		if current then
			current.render(s, v)
		end
		local lock: string? = if current and current.lock then current.lock() else nil
		lockTape.Visible = lock ~= nil
		lockText.Text = lock or ""
		bay.Visible = not full and not drawer
		if setup then
			setup.root.Visible = drawer
			if drawer then
				setup.render(s, v)
			end
		end
		Kit.latch(setCap, drawer)

		-- the confirm cover
		local c = s.confirm
		cover.Visible = view == "confirm" and c ~= nil
		if view == "confirm" and c then
			stampText.Text = c.stamp or "CONFIRM BROADCAST"
			statement.Text = c.summary
			for i, row in factRows do
				local f = c.facts[i]
				row[1].Text = if f then f[1] else ""
				row[2].Text = if f then f[2] else ""
			end
			holdSeconds = c.seconds or 0.8
			holdFill.Size = UDim2.fromOffset(314 * math.clamp(c.hold, 0, 1), 56)
			holdText.Text = if c.hold > 0 then "KEEP HOLDING" else (c.verb or "HOLD TO TRANSMIT")
		end

		-- the bay
		renderCarts(s)
		renderLog(s)
		local n = #s.effects
		countText.Text = tostring(n)
		countChip.Visible = n > 0
		airDot.Visible = n > 0
		puckDot.Visible = n > 0

		-- the preset bank: the page's key latched, a pulsing pip on pages with something on air
		badgeText.Text = tostring(n)
		badge.Visible = n > 0
		for name, preset in presets do
			local on = name == page
			Kit.latch(preset.cap, on)
			preset.legend.TextColor3 = if on then C.amber else C.ink
			preset.pip.BackgroundColor3 = if on then C.amber else C.pipOff
			preset.pip:SetAttribute("Live", false)
		end
		for _, e in s.effects do
			local preset = if e.page then presets[e.page] else nil
			if preset and e.page ~= page then
				preset.pip:SetAttribute("Live", true)
			end
		end
	end

	-- one loop while shown: the hazard tape, the ON AIR dot, the live pips, the countdowns, TX and the pages' own motion
	Motion.idle(root, function(t)
		hazardStrip.Position = UDim2.fromOffset(-((t * Kit.T.tapeSpeed) % Kit.T.tile), 0)
		local pulse = 0.2 - 0.2 * math.cos(t * math.pi * 2 / Kit.T.pulse)
		airDot.BackgroundTransparency = pulse
		for _, preset in presets do
			if preset.pip:GetAttribute("Live") then
				preset.pip.BackgroundColor3 = C.amber
				preset.pip.BackgroundTransparency = pulse
			else
				preset.pip.BackgroundTransparency = 0
			end
		end
		Kit.tickCarts(carts, t)
		local st = state
		local sending = st ~= nil and st.view == "sent"
		tx.BackgroundColor3 = if sending and (t * 4) % 1 < 0.5 then C.red else C.txIdle
		local current = pages[page]
		if current and current.tick then
			current.tick(t)
		end
	end)

	---------------------------------------------------------------------------
	-- the panel's API
	---------------------------------------------------------------------------

	local function layout(_profile: any?)
		local size = gui.AbsoluteSize
		if size.X < 1 then
			return
		end
		local scale = math.clamp(math.min((size.X - 8) / W, (size.Y - 8) / H), Kit.SCALE_MIN, Kit.SCALE_MAX)
		uiScale.Scale = scale
		puckScale.Scale = scale
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		layout()
	end)

	local function open()
		root.Visible = true
		puck.Visible = false
		scope = "THIS" -- the reach starts at THIS each time it opens
		render()
	end

	local function close()
		root.Visible = false
		puck.Visible = true
	end

	switch.Activated:Connect(function()
		if lockTape.Visible then
			return -- MOD acts on the whole universe; the reach does not apply
		end
		scope = if scope == "ALL" then "THIS" else "ALL"
		render()
	end)
	closeButton.Activated:Connect(close)
	puck.Activated:Connect(open)
	cancelButton.Activated:Connect(function()
		cover.Visible = false
	end)
	setButton.Activated:Connect(function()
		drawer = not drawer
		render()
	end)
	logButton.Activated:Connect(function()
		ctx.go("LOG")
	end)
	local _unused = { rx }

	local function set(s: State)
		state = s
		scope = s.scope or scope
		page = s.page or page
		drawer = s.drawer == true
		for _, p in pages do
			if p.set then
				p.set(s)
			end
		end
		render()
	end

	layout()
	return {
		root = root,
		set = set,
		layout = layout,
		open = open,
		close = close,
		closeButton = closeButton,
		pages = pages,
	}
end


return AdminPanel
