--!strict
-- Dig for Animals: OddsScreens (client controller)
-- Install: StarterPlayerScripts/Client/Controllers/OddsScreens (ModuleScript)
--
-- Wires the GUI chat's round 25 odds screens (Max approved them as drawn on 2026-12-05, G28: "Yes, all good") to the
-- game's own data. Display only: nothing here decides anything, and every number comes from a server reply.
--   * Gui/OddsPanel, in place of HudController's greybox odds panel: one biome at a time, each animal's BASE odds and
--     its odds FOR YOU NOW, the soft pity's meter and the depth luck line. All of it is the Den.GetOdds reply (the
--     roll's own function, DenService.GetDisplayOdds). The panel has no snack tabs, so the snack whose odds show comes
--     from the opener: the HUD's Odds button shows the snack you are using; the shop's Odds buttons (each snack's row,
--     Lucky Hour, the Rainbow Cake) show that snack's or that boost's odds before a purchase. The first line of the
--     panel says which.
--   * Gui/Journal (the Index), behind a new HUD button: every biome's animals with their base odds, found or not.
--     Found and CAUGHT come from Burrow.Index (the caller's own counts). The detail card's mutations show the ones on
--     the animals you own now (Burrow.Mine): the server does not record every mutation ever caught, nor a best catch.
--   * Gui/Announce, in place of the greybox banner: a server-wide rare catch (Den.RareCatch) with its odds and tag.
--     Announcements wait while your own dig bar or drop is on (their readouts use that place).
-- Each screen is built in its own pcall: if one cannot be built it is skipped with a warning and the greybox stays.
-- Status: run in Studio 2026-12-05: the Odds panel from the HUD button, a snack row, Lucky Hour and with the pity on; the
-- Index with found and unfound animals and a detail card; the announcement from the real server path (one catch) and
-- with a tag (fired by hand). Not run: a phone or tablet screen, a restricted account, a second player, the Rainbow
-- Cake row. No image shows yet: the GUI sheets are not uploaded (Gui/Assets).
-- Round 27 (G31, 2026-12-05): the sky event row and its timer, the x4 mark on the boosted mutation, and the "sky"
-- banner (with the top bar row for phones; the sky pill steps aside under it). Run in Studio 2026-12-05 (desktop, play
-- solo, Golden Hour forced): the banner at the start, the event row counting down, Golden edged with x4. Not run: the
-- refetch at the event's end, a phone (the banner in the top bar row), a second event while the panel is open.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Net = require(Shared:WaitForChild("Net"))
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local IncomeMath = require(GameShared:WaitForChild("Pure"):WaitForChild("IncomeMath"))
local Sky = require(GameShared:WaitForChild("Sky"))
local HudController = require(script.Parent.HudController)
local SkyController = require(script.Parent.SkyController)
local ThrowStandIns = require(script.Parent.ThrowStandIns)
local Ui = require(script.Parent.Ui)
local World = require(script.Parent.World)

local Gui = script.Parent.Parent:WaitForChild("Gui")

local OddsScreens = {}

local indexOpener: (() -> ())? = nil -- set once the styled Index is built

local player = Players.LocalPlayer
local MUTATIONS = IncomeMath.byId(GameConfig.Mutations) :: { [string]: any }
local NO_SNACK = GameConfig.SnackOrder[1]

-- The caller's own Index (species -> how many were ever caught), as Burrow.Index last gave it.
local counts: { [string]: number } = {}
local countsLoaded = false -- a Burrow.Index reply has landed (an empty one is a new player's)

local function attr(name: string, default: any): any
	local value = player:GetAttribute(name)
	return if value == nil then default else value
end

local function worldIndex(layerId: string): number
	for i, row in World.rows() do
		if row.id == layerId then
			return i
		end
	end
	return 1
end

-- A biome's colour: the GUI's own chip for that biome of the world, else the world's dig colour.
local function chipOf(Theme: any, index: number): Color3
	local theme = Theme.Biomes[index]
	if theme then
		return theme.chip
	end
	local row = World.rows()[index]
	local style = row and ArtConfig.Layers[row.id]
	return if style then Ui.rgb(style.shades[1]) elseif row and row.color then Ui.rgb(row.color) else Color3.fromRGB(120, 120, 140)
end

-- true when the reply landed; the second value: it differs from the counts held before.
local function fetchIndex(): (boolean, boolean)
	local result = Net.Request("Burrow.Index")
	if result.ok and type(result.data) == "table" and type(result.data.counts) == "table" then
		local new = result.data.counts
		local changed = false
		for species, n in new do
			if counts[species] ~= n then
				changed = true
				break
			end
		end
		if not changed then
			for species in counts do
				if new[species] == nil then
					changed = true
					break
				end
			end
		end
		counts = new
		countsLoaded = true
		return true, changed
	end
	return false, false
end

local function caught(species: string): number
	local n = counts[species]
	return if type(n) == "number" and n > 0 then n else 0
end

-- The index (in the reply's layers) of the deepest biome the player has opened.
local function openBiome(layers: { any }): number
	local open = attr("OpenLayer", 1)
	local best = 1
	for i, layer in layers do
		if worldIndex(layer.id) <= open then
			best = i
		end
	end
	return best
end

-- A styled panel in its own ScreenGui. The kit's backdrop follows the gui's Enabled, so the gui is on only while the
-- panel is open (the kit may also close it from its own X).
local function panelGui(name: string, order: number, module: any, Device: any): (ScreenGui, any)
	local gui = Ui.screen(name, order)
	Ui.panelInsets(gui, Device)
	local panel = module.new(gui)
	panel.root.Visible = false
	gui.Enabled = false
	panel.root:GetPropertyChangedSignal("Visible"):Connect(function()
		if not panel.root.Visible then
			gui.Enabled = false
		end
	end)
	panel.closeButton.Activated:Connect(function()
		panel.close()
	end)
	Device.Watch(function()
		panel.layout(Device.Profile(gui))
	end, { gui })
	return gui, panel
end

---------------------------------------------------------------------------
-- The Odds panel
---------------------------------------------------------------------------

local function startOdds(Theme: any, Kit: any, Device: any)
	local OddsPanel = require(Gui:WaitForChild("OddsPanel")) :: any
	local gui, panel = panelGui("OddsStyled", 10, OddsPanel, Device) -- over the shop: its Odds buttons open it
	local snack: string? = nil -- the snack whose odds show; nil = the one in use
	local preview: string? = nil -- a paid boost's preview ("LuckyHour"): the odds as they would be once bought
	local biome = 1
	local last: any = nil -- the last Den.GetOdds reply
	local token = 0

	local function isOpen(): boolean
		return gui.Enabled and panel.root.Visible
	end

	local function stateOf(odds: any): any
		local open = attr("OpenLayer", 1)
		local biomes = {}
		for _, layer in odds.layers do
			local w = worldIndex(layer.id)
			table.insert(biomes, { name = layer.name, chip = chipOf(Theme, w), locked = w > open })
		end
		biome = math.clamp(biome, 1, #biomes)
		local layer = odds.layers[biome]
		local rows = {}
		for _, row in layer.rows do
			table.insert(rows, { id = row.id, name = row.name, rarity = row.tier, found = caught(row.id) > 0, percent = row.text, oneIn = row.oneIn, base = row.base })
		end
		-- round 27 (G31): the sky event running now (the reply's mutation rows already include its boost; the panel only
		-- marks the boosted row and adds the event's row with its time)
		local ev = if SkyController.Styled() and type(odds.event) == "table" then odds.event else nil
		local event: any = nil
		if ev then
			event = SkyController.EventView(ev)
			event.time = SkyController.mmss((ev.endsAt or 0) - Sky.now())
		end
		local mutations = {}
		for _, entry in odds.mutations do
			local def = MUTATIONS[entry.id]
			table.insert(mutations, {
				id = if entry.id == "None" then "No mutation" else entry.id,
				color = if def and def.color then Ui.rgb(def.color) else nil,
				percent = entry.text,
				oneIn = entry.oneIn,
				boost = if event and entry.id == event.mutation then event.boost else nil,
			})
		end
		local sizes = {}
		for _, entry in odds.sizes do
			table.insert(sizes, { id = entry.id, color = Theme.SizeColor and Theme.SizeColor[entry.id], percent = entry.text, oneIn = entry.oneIn })
		end
		-- Which odds these are (the snack or the boost not bought yet), where the luck comes from, and the rule.
		local luck = Kit.luckText(odds.luck)
		local D3 = odds.roll
		local source: string
		if odds.preview then
			source = `WITH LUCKY BOOST (not bought yet): luck {luck}.`
		elseif odds.snackLuck > 1 then
			source = `With {odds.snackName}: luck {luck} = {Kit.luckText(odds.baseLuck)} x the snack's {Kit.luckText(odds.snackLuck)}.`
		else
			source = `{if odds.snack == NO_SNACK then "No snack" else odds.snackName}: luck {luck} from your {HudController.LuckFrom(odds.baseLuck)}.`
		end
		if odds.paidLuckActive and odds.preview == nil then
			source ..= " Paid boosts included."
		end
		-- two lines at the narrowest panel (measured 2026-12-05: 142 characters fit in two lines of 728 units)
		-- the commons rule (Max, 2026-12-08): luck divides only Roll.luckyFrom and rarer (shorter than the line it replaced)
		local from = GameConfig.Roll.luckyFrom
		local rule = if D3 and from then `Luck boosts only {from} and rarer. Nothing is ever certain.`
			elseif D3 then "Luck divides each animal's 1 in N. Nothing is ever certain."
			else "Luck makes the rarer animals likelier. Nothing is ever certain."
		local luckNote = if not odds.allowed and odds.restrictedNote then `{odds.restrictedNote} {source}` else `{source} {rule}`
		local P = D3 and D3.pity
		return {
			biomes = biomes,
			biome = biome,
			luck = luck,
			luckNote = luckNote,
			rows = rows,
			mutations = mutations,
			sizes = sizes,
			footer = `{if D3 then "These chances are at the top of the biome. The rarest animal is tried first. " else ""}Your very first dig has two set animals. {odds.disclaimer}`,
			depth = if D3 and layer.entryLuck and layer.bottomLuck then { top = layer.entryLuck, bottom = layer.bottomLuck, perLevel = D3.perLevel } else nil,
			pity = if P and P.enabled and layer.pity then { name = layer.pity.name, mult = layer.pity.mult, progress = layer.pity.progress, startAt = P.startAt, max = P.max } else nil,
			event = event,
		}
	end

	-- The last reply for each snack and boost preview. An open shows the one it has at once and asks again in the
	-- background; the fresh reply replaces it a round trip later (Max's phone test, 2026-12-18: the menus opened up to
	-- 1.5 s late). Only a snack or preview never asked for waits for the server.
	local seen: { [string]: any } = {}
	local function keyOf(): string
		return `{snack or attr("Snack", NO_SNACK)}|{preview or ""}`
	end
	local function usable(result: any): boolean
		return result.ok and type(result.data) == "table" and type(result.data.layers) == "table" and #result.data.layers > 0
	end

	-- Asks the server and draws its reply. false: no reply to draw (the panel keeps what it had).
	local function fetch(): boolean
		token += 1
		local mine = token
		local key = keyOf()
		local result = Net.Request("Den.GetOdds", snack or attr("Snack", NO_SNACK), preview)
		if usable(result) then
			seen[key] = result.data
		end
		if mine ~= token then
			return true -- a newer request is on its way
		end
		if not usable(result) then
			return false
		end
		last = result.data
		panel.set(stateOf(last))
		return true
	end

	local function show(reply: any)
		last = reply
		biome = openBiome(last.layers)
		gui.Enabled = true
		panel.set(stateOf(last))
		panel.layout(Device.Profile(gui))
		panel.open()
	end

	local function open(previewName: string?, snackId: string?)
		snack, preview = snackId, previewName
		-- the found marks: drawn now from the counts held, and again if the fresh counts differ
		task.spawn(function()
			local _, changed = fetchIndex()
			if changed and last and isOpen() then
				panel.set(stateOf(last))
			end
		end)
		local held = seen[keyOf()]
		if held then
			show(held)
			task.spawn(fetch)
			return
		end
		token += 1
		local mine = token
		local key = keyOf()
		local result = Net.Request("Den.GetOdds", snack or attr("Snack", NO_SNACK), preview)
		if usable(result) then
			seen[key] = result.data
		end
		if mine ~= token then
			return
		end
		if not usable(result) then
			HudController.Banner("The odds are loading. Try again in a moment.", Color3.fromRGB(255, 200, 120), 1.5)
			return
		end
		show(result.data)
	end
	-- the snack in use now, asked once at the start, so the first open from the HUD is at once too
	task.spawn(fetch)

	panel.biomePicked.Event:Connect(function(index: number)
		if type(index) ~= "number" then
			return
		end
		biome = index
		if last then
			panel.set(stateOf(last)) -- the same reply holds every biome
		end
		task.spawn(fetch) -- and a fresh one, in case the luck moved
	end)

	-- round 27 (G31): while the panel is open, the event row's time every second; at the event's end, or when a new one
	-- starts, the server's odds again (the rows lose or gain the boost)
	if SkyController.Styled() then
		local acc = 0
		local shownTime = ""
		RunService.Heartbeat:Connect(function(dt: number)
			acc += dt
			if acc < 0.25 then
				return
			end
			acc = 0
			if not isOpen() or not last or type(last.event) ~= "table" then
				return
			end
			local left = (last.event.endsAt or 0) - Sky.now()
			if left <= 0 then
				last.event = nil -- asked once; the reply replaces it
				task.spawn(fetch)
				return
			end
			local text = SkyController.mmss(left)
			if text ~= shownTime then
				shownTime = text
				panel.setTime(text)
			end
		end)
		Sky.Changed:Connect(function(state: any)
			local ev = state.event
			local had = last and type(last.event) == "table" and last.event or nil
			if isOpen() and ev and (not had or had.id ~= ev.id or (had.endsAt or 0) ~= ev.endsAt) then
				task.spawn(fetch)
			end
		end)
	end

	HudController.SetStyledOdds({
		toggle = function()
			if isOpen() then
				panel.close()
			else
				open(nil, nil)
			end
		end,
		open = open,
		refresh = function()
			if isOpen() then
				fetch()
			end
		end,
	})
end

---------------------------------------------------------------------------
-- The Index
---------------------------------------------------------------------------

local function startIndex(Theme: any, _Kit: any, Device: any)
	local Journal = require(Gui:WaitForChild("Journal")) :: any
	local gui, panel = panelGui("IndexStyled", 9, Journal, Device)

	local function stateOf(odds: any, owned: { [string]: { [string]: boolean } }): any
		local open = attr("OpenLayer", 1)
		local biomes = {}
		local found, total = 0, 0
		for _, layer in odds.layers do
			local w = worldIndex(layer.id)
			local row = World.rows()[w]
			local theme = Theme.Biomes[w]
			local animals = {}
			for _, r in layer.rows do
				local n = caught(r.id)
				total += 1
				if n > 0 then
					found += 1
				end
				table.insert(animals, {
					id = r.id,
					name = r.name,
					rarity = r.tier,
					found = n > 0,
					caught = n,
					oneIn = r.oneIn,
					base = r.base,
					income = `+{Ui.number(HudController.Income(r.id, "None", "Normal"))}/s`,
					mutations = owned[r.id],
				})
			end
			local need = row and row.powerRequired
			table.insert(biomes, {
				id = if theme then theme.id else nil,
				name = layer.name,
				chip = chipOf(Theme, w),
				locked = w > open,
				gate = if w > open and type(need) == "number" then `{Ui.number(need)} Dig Power opens it` else nil,
				animals = animals,
			})
		end
		local mutations = {}
		for _, entry in odds.mutations do
			local def = MUTATIONS[entry.id]
			if entry.id ~= "None" and def and def.color then
				-- income: what the mutation multiplies, shown after the odds on the MUTATIONS cards (optional for the Journal)
				table.insert(mutations, { id = entry.id, color = Ui.rgb(def.color), oneIn = entry.oneIn, income = `x{def.income} coins` })
			end
		end
		return { biomes = biomes, biome = openBiome(odds.layers), selected = "", detail = false, found = found, total = total, mutations = mutations }
	end

	-- What the Index draws from, kept between opens: an open draws it at once and asks again in the background (Max's
	-- phone test, 2026-12-18: the Index waited for three replies in a row, up to 1.5 s). Asked once at the start; only an
	-- open before any reply has landed waits.
	local odds: any = nil -- the last Den.GetOdds reply (the snack in use)
	-- the mutations on the animals owned now (the server keeps no list of every mutation ever caught); Burrow.MineChanged
	-- keeps it current between opens
	local owned: { [string]: { [string]: boolean } } = {}
	local shown: any = nil -- the state the panel holds (the Journal writes the player's open card into it)
	local shownSig = ""

	local function ownedOf(mine: any): { [string]: { [string]: boolean } }
		local out: { [string]: { [string]: boolean } } = {}
		if type(mine) == "table" and type(mine.animals) == "table" then
			for _, a in mine.animals do
				if type(a.id) == "string" and type(a.mutation) == "string" then
					out[a.id] = out[a.id] or {}
					out[a.id][a.mutation] = true
				end
			end
		end
		return out
	end
	Net.On("Burrow.MineChanged", function(state: any)
		owned = ownedOf(state)
	end)

	-- Everything a fresh reply can change on the screen, so a refresh that changes nothing leaves the panel alone.
	local function signatureOf(state: any): string
		local parts = { `{state.found}/{state.total}` }
		for _, b in state.biomes do
			table.insert(parts, `{b.name}|{b.locked}|{b.gate or ""}`)
			for _, a in b.animals do
				local muts = {}
				for id in a.mutations or {} do
					table.insert(muts, id)
				end
				table.sort(muts)
				table.insert(parts, `{a.id}|{a.caught}|{a.oneIn}|{a.base}|{a.income}|{table.concat(muts, ",")}`)
			end
		end
		for _, m in state.mutations do
			table.insert(parts, `m:{m.id}|{m.oneIn}`)
		end
		return table.concat(parts, ";")
	end

	-- Every set() rebuilds the page, so the panel is only given a state that differs from the one it holds (the
	-- GUI chat's C1, 2026-12-18). keepCard: a refresh while open keeps the player's open card.
	local function draw(keepCard: boolean)
		local state = stateOf(odds, owned)
		local sig = signatureOf(state)
		if shown and sig == shownSig then
			return
		end
		if keepCard and shown then
			state.selected = shown.selected
			state.detail = shown.detail
		end
		shown, shownSig = state, sig
		panel.set(state)
	end

	-- The three replies the Index draws from, asked at the same time (one after another they took three round trips).
	local function refresh(): boolean
		local left = 3
		local finished = Instance.new("BindableEvent")
		local function done()
			left -= 1
			if left == 0 then
				finished:Fire()
			end
		end
		task.spawn(function()
			local reply = Net.Request("Den.GetOdds", attr("Snack", NO_SNACK), nil)
			if reply.ok and type(reply.data) == "table" and type(reply.data.layers) == "table" and #reply.data.layers > 0 then
				odds = reply.data
			end
			done()
		end)
		task.spawn(function()
			fetchIndex()
			done()
		end)
		task.spawn(function()
			local mine = Net.Request("Burrow.Mine")
			if mine.ok then
				owned = ownedOf(mine.data)
			end
			done()
		end)
		if left > 0 then
			finished.Event:Wait()
		end
		finished:Destroy()
		return odds ~= nil and countsLoaded
	end

	local function isOpen(): boolean
		return gui.Enabled and panel.root.Visible
	end

	-- Layout first, then the state, then show (the order the Journal expects; a layout with nothing new draws nothing).
	local function show()
		panel.layout(Device.Profile(gui))
		draw(false)
		gui.Enabled = true
		panel.open()
	end

	local function open()
		if odds and countsLoaded then
			show()
			task.spawn(function()
				if refresh() and isOpen() then
					draw(true)
				end
			end)
			return
		end
		if not refresh() then
			HudController.Banner("The Index is loading. Try again in a moment.", Color3.fromRGB(255, 200, 120), 1.5)
			return
		end
		show()
	end
	-- Asked once a moment after the start (clear of the other screens' first requests) and built then, with the gui
	-- still off, so the cards are made during loading and not on the first press.
	task.delay(2, function()
		if refresh() and not isOpen() then
			panel.layout(Device.Profile(gui))
			draw(false)
		end
	end)

	-- S2: the Index station's prompt opens it too (StationController)
	indexOpener = function()
		if not (gui.Enabled and panel.root.Visible) then
			task.spawn(open)
		end
	end
	-- in the HUD's second column: a fourth button in the first ran off the bottom of a short screen
	HudController.AddButton("Index", Color3.fromRGB(214, 138, 60), function()
		if gui.Enabled and panel.root.Visible then
			panel.close()
		else
			task.spawn(open)
		end
	end, "#", true)
end

---------------------------------------------------------------------------
-- The server-wide rare catch
---------------------------------------------------------------------------

local function startAnnounce(Device: any)
	local Announce = require(Gui:WaitForChild("Announce")) :: any
	local gui = Ui.screen("AnnounceHud", 2) -- over the HUD, under every panel
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	-- round 27: on phones the banner sits in Roblox's top bar row (without the row its text drew at about 8 px)
	local rowGui = Ui.screen("AnnounceTopRow", 2)
	rowGui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	local topRow = Ui.make("Frame", { Name = "TopRow", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, rowGui)
	local announce = Announce.new(gui, topRow)
	Device.Watch(function()
		announce.layout(Device.Profile(gui))
	end, { gui })
	-- the stand-in MY ANIMALS button sits where the banner's tag hangs: it steps aside while a banner shows
	announce.shown.Event:Connect(function(on: boolean)
		ThrowStandIns.Covered(on == true)
		SkyController.Covered(on == true) -- round 27: the sky pill steps aside too, as the Hud's does
	end)
	-- your own dig bar and drop use the top of the screen (the level plate sits where the banner does): announcements
	-- wait until both are over. Diving is the server's attribute for the whole throw (2026-12-05: DropPhase alone
	-- let a banner in under the level plate).
	local function hold()
		announce.hold(player:GetAttribute("Diving") == true or player:GetAttribute("Charging") == true or player:GetAttribute("DropPhase") ~= nil)
	end
	for _, name in { "Diving", "Charging", "DropPhase" } do
		player:GetAttributeChangedSignal(name):Connect(hold)
	end
	hold()
	-- round 27 (G31): a sky event starts. Every client works it out from the server time (Shared/Sky), so no remote: a
	-- banner only for an event that started at most SKY_NEWS seconds ago (joining mid-event shows none), once per event
	if SkyController.Styled() then
		local SKY_NEWS = 10
		local told = ""
		Sky.Changed:Connect(function(state: any)
			local ev = state.event
			if not ev then
				return
			end
			local key = ev.id .. ev.startsAt
			if key == told or Sky.now() - ev.startsAt > SKY_NEWS then
				return
			end
			told = key
			local minutes = math.max(1, math.floor((ev.endsAt - ev.startsAt) / 60 + 0.5))
			announce.push({ kind = "sky", event = SkyController.EventView(ev), lasts = `{minutes} min`, expires = os.clock() + 30 })
		end)
	end
	HudController.SetRareCatch(function(data: any)
		-- S3: SERVER MESSAGES off (Settings, saved as Setting_ServerMessages) hides other players' rare catches; your own
		-- catch still shows
		if player:GetAttribute("Setting_ServerMessages") == false and data.userId ~= player.UserId then
			return
		end
		local tagLevel: number? = nil
		for i, tag in GameConfig.Roll.tags do
			if tag.text == data.tag then
				tagLevel = i
			end
		end
		announce.push({
			kind = "find",
			player = data.name,
			animal = { id = data.species, name = HudController.DisplayName(data.species, data.mutation, data.size), rarity = data.rarity },
			oneIn = if type(data.text) == "string" then data.text else nil,
			tag = if type(data.tag) == "string" then data.tag else nil,
			tagLevel = tagLevel,
		})
	end)
end

-- S2: opens the styled Index (the Index station). Does nothing if the styled Index could not be built.
function OddsScreens.OpenIndex()
	if indexOpener then
		indexOpener()
	end
end

function OddsScreens.Start()
	local ok, Theme, Kit, Device = pcall(function()
		return require(Gui:WaitForChild("Theme")) :: any, require(Gui:WaitForChild("Kit")) :: any, require(Gui:WaitForChild("Device")) :: any
	end)
	if not ok then
		warn(`[OddsScreens] the GUI kit could not be loaded (the greybox odds panel and banner stay): {Theme}`)
		return
	end
	local parts: { { name: string, start: () -> () } } = {
		{ name = "the Odds panel", start = function()
			startOdds(Theme, Kit, Device)
		end },
		{ name = "the Index", start = function()
			startIndex(Theme, Kit, Device)
		end },
		{ name = "the rare catch announcement", start = function()
			startAnnounce(Device)
		end },
	}
	for _, part in parts do
		local built, err = pcall(part.start)
		if not built then
			warn(`[OddsScreens] {part.name} could not be built (its greybox stays, or it is skipped): {err}`)
		end
	end
end

return OddsScreens
