--!strict
-- Dig for Animals: Gui/AdminPlayers
-- Install: StarterPlayerScripts/Client/Gui/AdminPlayers (ModuleScript)
--
-- DIGCAST TX-1, page 6: PLAYERS (full width). A band switch picks:
--   FIND  search by name, display name or UserId; the reach sets where it looks (ALL servers or this one). Each row has
--         PICK (makes it the target, shown as a tape at the top right) and JOIN (teleports you to that server).
--   GIVE  for the target: STATS (Coins, Dig Power, Rebirths: ADD, or SET, which always confirms with the old and the new
--         value), GEAR (a tier down or up for Shovel, Backpack, Habitat, Plot Space (Room) or Boulder) or ANIMAL
--         (species, rarity, mutation).
--   MOD   WARN (the text as a warning), MUTE 5/15/60 min, KICK and BAN 1/7/30 days or PERM (Players:BanAsync, the whole
--         universe; a reason is needed; KICK and BAN always confirm), UNBAN. While MOD is open the reach switch is
--         locked with a tape: SCOPE FIXED: UNIVERSE.
-- Single-player actions draw their key cyan (they reach one player, not every server); BAN is red. Not wired.
--
-- state.people (state.players is the shell's player count) = { band, give, query, results = { { userId, name, display, server, here } }, target = { userId, name,
--   display, server, here, coins, digPower, rebirths, gear = { { kind, label?, tier, max } } }, gearPick, species, rarity, mutation,
--   rarities = { string }, mutations = { string }, banDays, text }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner, circle = Kit.box, Kit.text, Kit.corner, Kit.circle
local LEFT, CENTER = Kit.LEFT, Kit.CENTER

local AdminPlayers = {}

local BANDS = { "FIND", "GIVE", "MOD" }
local GIVE_BANDS = { "STATS", "GEAR", "ANIMAL" }
local STATS = { { key = "coins", label = "COINS" }, { key = "digPower", label = "DIG POWER" }, { key = "rebirths", label = "REBIRTHS" } }
local BAN_LABELS = { "1 DAY", "7 DAYS", "30 DAYS", "PERM" }
local BAN_DAYS = { 1, 7, 30, 0 } -- 0: permanent
local MUTES = { 5, 15, 60 }

local function initials(name: string): string
	local a = name:match("^%a") or "?"
	local b = name:match("%u", 2) or name:match("%d") or ""
	return string.upper(a) .. b
end

local function discColor(userId: number): Color3
	return Kit.DISC[(userId % #Kit.DISC) + 1]
end

function AdminPlayers.new(deck: Frame, ctx: any)
	local view: any = nil
	local band = "FIND"
	local give = "STATS"
	local rarityI = 1
	local gearPick = 1
	local mutationI = 1
	local banI = 2
	local data: any = {}

	local root = box(deck, "Players", 0, 0, Kit.W, Kit.H, nil, 3)
	local bandSwitch = Kit.band(root, "Band", 12, 78, 414, BANDS, function(b)
		band = b
		ctx.rerender()
	end, 4)
	-- the target: a tape with the name, and where they are
	local targetTape, targetText = Kit.tape(root, "Target", 437, 80, 320, 30, "", F.mono, 17, -1, C.tape, C.tapeInk, nil, 5)
	local targetWhere = text(root, "Where", 437, 114, 431, 22, "", F.mono, 17, C.dim, LEFT, 5)
	local noTarget = text(root, "NoTarget", 437, 78, 431, 60, "No player picked yet. FIND one, then PICK.", F.body, 17, C.dim, LEFT, 5)

	-- the target's actions say who they reach; with no target the key is off. One player's key is cyan; BAN, which holds
	-- across the whole universe, is red
	local function aimed(v: any, line1: string, line2: string, wide: boolean?): any
		local fv = v.fire(line1, line2)
		fv.all = wide == true
		if not data.target then
			fv.mode = "off"
			fv.line2 = "PICK A PLAYER IN FIND FIRST"
		end
		return fv
	end

	local function targetArgs(): { [string]: any }
		local t = data.target
		return { userId = if t then t.userId else nil }
	end

	local function send(action: string, args: { [string]: any })
		if not data.target and action ~= "Player.Find" then
			return
		end
		local a = targetArgs()
		for k, v in args do
			a[k] = v
		end
		ctx.request({ action = action, scope = if band == "MOD" then { kind = "UNIVERSE" } else (if view then view.kind() else { kind = "THIS" }), args = a })
	end

	-------------------------------------------------------------------- FIND
	local find = box(root, "Find", 0, 0, Kit.W, Kit.H, nil, 4)
	local search = Kit.field(find, "Search", 12, 149, 560, 60, "Name, display name or UserId", nil, false, 5)
	local searchKey = Kit.legendKey(find, "SearchKey", 583, 149, 125, 60, "SEARCH", F.key, 20, 5)
	local where = text(find, "Area", 719, 149, 149, 60, "", F.body, 17, C.dim, LEFT, 5)
	where.TextWrapped = true
	local results = Kit.list(find, "Results", 12, 220, 856, 148, Kit.GAP, 5)
	local noResults = text(find, "Empty", 12, 220, 856, 60, "", F.body, 17, C.dim, CENTER, 5)
	searchKey.Activated:Connect(function()
		if view then
			ctx.request({ action = "Player.Find", scope = view.kind(), args = { query = search.box.Text } })
		end
	end)

	local function renderResults(list: { any })
		Kit.clearList(results)
		noResults.Visible = #list == 0
		noResults.Text = if (data.query or "") == "" then "Type a name and SEARCH." else "Nobody matches that in reach."
		local targetId = if data.target then data.target.userId else nil
		for i, p in list do
			local row = box(results, "Row" .. i, 0, 0, 848, 60, C.faceTop, 6)
			row.LayoutOrder = i
			corner(row, 6)
			local disc = circle(row, "Disc", 32, 30, 40, discColor(p.userId), 7)
			text(disc, "Initials", 0, 0, 40, 40, initials(p.name), F.bodyBold, 17, C.ink, CENTER, 8)
			text(row, "Display", 62, 4, 300, 28, p.display, F.bodyBold, 18, C.ink, LEFT, 7)
			text(row, "Name", 62, 32, 300, 22, "@" .. p.name, F.mono, 17, C.dim, LEFT, 7)
			Kit.chip(row, 372, 19, if p.here then "HERE" else "SRV " .. p.server, if p.here then "HERE" else "SRV", 7)
			local picked = p.userId == targetId
			local pick, pickCap, pickLegend = Kit.legendKey(row, "Pick" .. i, 636, 0, 100, 60, if picked then "PICKED" else "PICK", F.key, 20, 8)
			Kit.latch(pickCap, picked)
			pickLegend.TextColor3 = if picked then C.amber else C.ink
			pick.Activated:Connect(function()
				ctx.request({ action = "Player.Pick", scope = { kind = "THIS" }, args = { userId = p.userId } })
			end)
			if not p.here then
				local join = Kit.legendKey(row, "Join" .. i, 747, 0, 101, 60, "JOIN", F.key, 20, 8)
				join.Activated:Connect(function()
					ctx.request({ action = "Player.Join", scope = { kind = "SERVER", id = p.server }, args = { userId = p.userId } })
				end)
			end
		end
	end

	-------------------------------------------------------------------- GIVE
	local giveFrame = box(root, "Give", 0, 0, Kit.W, Kit.H, nil, 4)
	local giveSwitch = Kit.band(giveFrame, "GiveBand", 12, 149, 856, GIVE_BANDS, function(b)
		give = b
		ctx.rerender()
	end, 5)

	-- STATS: two columns, a block each (label and value, field, ADD, SET)
	local statsFrame = box(giveFrame, "Stats", 0, 0, Kit.W, Kit.H, nil, 5)
	local statValues: { [string]: TextLabel } = {}
	local statFields: { [string]: Kit.Field } = {}
	for i, st in STATS do
		local x = if i == 2 then 445 else 12
		local y = if i == 3 then 291 else 220
		text(statsFrame, st.label .. "Label", x, y + 4, 130, 24, st.label, F.silk, 17, C.dim, LEFT, 6)
		statValues[st.key] = text(statsFrame, st.label .. "Value", x, y + 32, 130, 24, "", F.mono, 17, C.amber, LEFT, 6)
		statFields[st.key] = Kit.field(statsFrame, st.label .. "Field", x + 141, y, 110, 60, "0", nil, false, 6)
		local add = Kit.legendKey(statsFrame, st.label .. "Add", x + 262, y, 75, 60, "ADD", F.key, 20, 6)
		local setKey = Kit.legendKey(statsFrame, st.label .. "Set", x + 348, y, 74, 60, "SET", F.key, 20, 6)
		local function amount(): number?
			return tonumber((statFields[st.key].box.Text:gsub(",", "")))
		end
		add.Activated:Connect(function()
			local n = amount()
			if n then
				send("Player.Add", { stat = st.key, amount = n })
			end
		end)
		setKey.Activated:Connect(function()
			local n = amount()
			if n then
				send("Player.Set", { stat = st.key, value = n }) -- the server answers with a confirm: old and new value
			end
		end)
	end
	local statsNote = text(statsFrame, "Note", 445, 291, 423, 60, "SET always confirms with the old and the new value.", F.body, 17, C.dim, LEFT, 6)
	statsNote.TextWrapped = true

	-- GEAR: a key per ladder (name and tier), then one stepper for the picked ladder: a step down, the tier, a step up.
	-- The kinds are the server's Gear.Upgrade kinds: Shovel, Backpack, Habitat, Room (shown as Plot Space) and Boulder
	-- (the game-code chat, 2026-12-07; Lantern and Cage are retired ladders and stay off the page)
	local gearFrame = box(giveFrame, "Gear", 0, 0, Kit.W, Kit.H, nil, 5)
	local gearW = (856 - 4 * Kit.GAP) / 5
	local gearKeys: { { button: TextButton, cap: Frame, name: TextLabel, tier: TextLabel } } = {}
	local gearKinds: { string } = {}
	for i = 1, 5 do
		local b, cap = Kit.key(gearFrame, "Ladder" .. i, 12 + (i - 1) * (gearW + Kit.GAP), 220, gearW, 60, 6)
		local name = text(cap, "Name", 4, 3, gearW - 8, 28, "", F.key, 20, C.ink, CENTER, 8)
		local tier = text(cap, "Tier", 4, 30, gearW - 8, 22, "", F.mono, 17, C.dim, CENTER, 8)
		gearKeys[i] = { button = b, cap = cap, name = name, tier = tier }
		b.Activated:Connect(function()
			gearPick = i
			ctx.rerender()
		end)
	end
	local down, downCap = Kit.key(gearFrame, "GearDown", 12, 308, 60, 60, 6)
	box(downCap, "Minus", 18, 26, 24, 4, C.ink, 8)
	local gearWell = box(gearFrame, "GearWell", 83, 308, 200, 60, C.well, 6)
	corner(gearWell, 6)
	local gearValue = Kit.vfd(gearWell, "Value", 8, 0, 184, 60, 24, CENTER, 7)
	local up, upCap = Kit.key(gearFrame, "GearUp", 294, 308, 60, 60, 6)
	box(upCap, "PlusH", 18, 26, 24, 4, C.ink, 8)
	box(upCap, "PlusV", 28, 16, 4, 24, C.ink, 8)
	local gearNote = text(gearFrame, "Note", 365, 308, 503, 60, "", F.body, 17, C.dim, LEFT, 6)
	gearNote.TextWrapped = true
	down.Activated:Connect(function()
		local kind = gearKinds[gearPick]
		if kind then
			send("Player.Gear", { gear = kind, delta = -1 })
		end
	end)
	up.Activated:Connect(function()
		local kind = gearKinds[gearPick]
		if kind then
			send("Player.Gear", { gear = kind, delta = 1 })
		end
	end)

	-- ANIMAL: species, rarity and mutation, then GIVE
	local animalFrame = box(giveFrame, "Animal", 0, 0, Kit.W, Kit.H, nil, 5)
	local species = Kit.field(animalFrame, "Species", 12, 220, 414, 60, "Species (as in the Index)", 40, false, 6)
	local rarityCycler = Kit.cycler(animalFrame, "Rarity", 437, 220, 205, "RARITY", function()
		rarityI = rarityI % math.max(1, #(data.rarities or {})) + 1
		ctx.rerender()
	end, 6)
	local mutationCycler = Kit.cycler(animalFrame, "Mutation", 653, 220, 215, "MUTATION", function()
		mutationI = mutationI % math.max(1, #(data.mutations or {}) + 1) + 1
		ctx.rerender()
	end, 6)
	local animalFire = Kit.fireKey(animalFrame, "GiveSlot", 12, 308, 856, function(mode)
		if mode == "idle" then
			local mutations = data.mutations or {}
			send("Player.GiveAnimal", { species = species.box.Text, rarity = (data.rarities or {})[rarityI], mutation = if mutationI == 1 then nil else mutations[mutationI - 1] })
		end
	end, 6)

	-------------------------------------------------------------------- MOD
	local mod = box(root, "Mod", 0, 0, Kit.W, Kit.H, nil, 4)
	local modText = Kit.field(mod, "Reason", 12, 149, 856, 60, "Warning text, or the reason (a BAN needs one)", 120, false, 5)
	local muteW = (414 - 2 * Kit.GAP) / 3
	for i, m in MUTES do
		local k = Kit.legendKey(mod, "Mute" .. m, 12 + (i - 1) * (muteW + Kit.GAP), 220, muteW, 60, "MUTE " .. m, F.key, 20, 5)
		k.Activated:Connect(function()
			send("Mod.Mute", { minutes = m, reason = modText.box.Text })
		end)
	end
	local banBand = Kit.band(mod, "BanFor", 437, 220, 431, BAN_LABELS, function(label)
		banI = table.find(BAN_LABELS, label) or 2
		ctx.rerender()
	end, 5)
	text(mod, "Note", 12, 282, 856, 22, "KICK and BAN always confirm. UNBAN: FIND the player by UserId, then PICK.", F.body, 17, C.dim, LEFT, 5)
	local warn = Kit.legendKey(mod, "Warn", 12, 308, muteW, 60, "WARN", F.key, 20, 5)
	local kick = Kit.legendKey(mod, "Kick", 12 + muteW + Kit.GAP, 308, muteW, 60, "KICK", F.key, 20, 5)
	local unban = Kit.legendKey(mod, "Unban", 12 + 2 * (muteW + Kit.GAP), 308, muteW, 60, "UNBAN", F.key, 20, 5)
	warn.Activated:Connect(function()
		send("Mod.Warn", { text = modText.box.Text })
	end)
	kick.Activated:Connect(function()
		send("Mod.Kick", { reason = modText.box.Text })
	end)
	unban.Activated:Connect(function()
		send("Mod.Unban", {})
	end)
	local banFire = Kit.fireKey(mod, "BanSlot", 437, 308, 431, function(mode)
		if mode == "idle" then
			send("Mod.Ban", { days = BAN_DAYS[banI], reason = modText.box.Text })
		end
	end, 5)

	local function render(s: any, v: any)
		view = v
		data = s.people or {}
		bandSwitch.set(band)
		find.Visible = band == "FIND"
		giveFrame.Visible = band == "GIVE"
		mod.Visible = band == "MOD"
		local t = data.target
		targetTape.Visible = t ~= nil
		targetWhere.Visible = t ~= nil
		noTarget.Visible = t == nil
		local who = ""
		if t then
			targetText.Text = "TARGET: " .. t.name
			targetWhere.Text = string.format("%s · %s", t.display, if t.here then "HERE" else "SRV " .. t.server)
			who = string.upper(t.name)
		end

		if band == "FIND" then
			where.Text = if v.all then "Searching " .. v.reach(false) else "This server only"
			renderResults(data.results or {})
		elseif band == "GIVE" then
			giveSwitch.set(give)
			statsFrame.Visible = give == "STATS"
			gearFrame.Visible = give == "GEAR"
			animalFrame.Visible = give == "ANIMAL"
			if give == "STATS" then
				for _, st in STATS do
					statValues[st.key].Text = if t then Kit.commas(t[st.key] or 0) else "-"
				end
			elseif give == "GEAR" then
				local gear = if t then t.gear or {} else {}
				for i, k in gearKeys do
					local g = gear[i]
					gearKinds[i] = if g then g.kind else nil
					k.button.Visible = g ~= nil
					local on = i == gearPick
					Kit.latch(k.cap, on)
					k.name.Text = if g then string.upper(g.label or g.kind) else ""
					k.name.TextColor3 = if on then C.amber else C.ink
					k.tier.Text = if g then string.format("T%d / %d", g.tier, g.max) else ""
				end
				local g = gear[gearPick]
				gearValue.Text = if g then string.format("T%d OF %d", g.tier, g.max) else "-"
				gearNote.Text = if g then string.format("%s for %s: each tap moves one tier; the server checks it and logs it.", string.upper(g.label or g.kind), who) else "Pick a player in FIND first."
			else
				local rarities = data.rarities or {}
				local mutations = data.mutations or {}
				local rarity = rarities[rarityI] or "-"
				local mutation = if mutationI == 1 then "NONE" else string.upper(mutations[mutationI - 1] or "-")
				rarityCycler.set(string.upper(rarity))
				mutationCycler.set(mutation)
				local name = if species.box.Text ~= "" then string.upper(species.box.Text) else "SPECIES?"
				animalFire.set(aimed(v, "GIVE ANIMAL", string.format("%s · %s · %s · TO %s", name, string.upper(rarity), mutation, who)))
			end
		else
			banBand.set(BAN_LABELS[banI])
			banFire.set(aimed(v, "BAN", string.format("%s · UNIVERSE · %s", BAN_LABELS[banI], who), true))
		end
	end

	local function set(s: any)
		local p = s.people
		if not p then
			return
		end
		band = p.band or band
		give = p.give or give
		search.set(p.query or "")
		species.set(p.species or "")
		modText.set(p.text or "")
		if p.rarity and p.rarities then
			rarityI = table.find(p.rarities, p.rarity) or rarityI
		end
		if p.mutations then
			mutationI = if p.mutation then (table.find(p.mutations, p.mutation) or 0) + 1 else 1
		end
		gearPick = p.gearPick or gearPick
		if p.banDays then
			banI = table.find(BAN_DAYS, p.banDays) or banI
		end
	end

	return {
		root = root,
		full = true,
		render = render,
		set = set,
		tick = function(t: number)
			animalFire.tick(t)
			banFire.tick(t)
		end,
		lock = function(): string?
			return if band == "MOD" then "SCOPE FIXED: UNIVERSE" else nil
		end,
	}
end

return AdminPlayers
