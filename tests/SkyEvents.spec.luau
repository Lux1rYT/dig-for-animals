--!nonstrict
-- Dig for Animals spec: SkyClock and SkyEvents (D2: the day and night, and the sky events that boost a mutation). Pure.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local SkyClock = require(Game.Pure.SkyClock)
local SkyEvents = require(Game.Pure.SkyEvents)
local DenTables = require(Game.Pure.DenTables)
local GameConfig = require(Game.GameConfig)

local S, E, M = GameConfig.Sky, GameConfig.SkyEvents, GameConfig.Mutations

local function eventById(id)
	for _, ev in E.events do
		if ev.id == id then
			return ev
		end
	end
	return nil
end

return function()
	describe("GameConfig.Sky and SkyEvents", function()
		it("are valid: a 20-minute day, slots inside their phases, every new mutation with an event", function()
			SkyEvents.validate(S, E, M)
			expect(SkyClock.length(S)).to.equal(1200)
			local boosted = {}
			for _, ev in E.events do
				boosted[ev.mutation] = true
			end
			-- Silver and Ruby (2026-12-07) came with odds only: rare finds with no sky event of their own
			local noEvent = { None = true, Silver = true, Ruby = true }
			for _, row in M do
				if not noEvent[row.id] then
					expect(boosted[row.id]).to.equal(true)
				end
			end
			expect(#M).to.equal(14)
			expect(M[1].id).to.equal("None")
		end)
	end)

	describe("SkyClock.at", function()
		it("runs dawn 2, day 12, dusk 2, night 4 minutes, and the light never jumps", function()
			local function phase(into)
				return SkyClock.at(S, S.epoch + into).phase
			end
			expect(phase(0)).to.equal("Dawn")
			expect(phase(119)).to.equal("Dawn")
			expect(phase(120)).to.equal("Day")
			expect(phase(839)).to.equal("Day")
			expect(phase(840)).to.equal("Dusk")
			expect(phase(960)).to.equal("Night")
			expect(phase(1199)).to.equal("Night")
			expect(phase(1200)).to.equal("Dawn")
			local last = SkyClock.at(S, S.epoch).clockTime
			for into = 1, 2400 do
				local now = SkyClock.at(S, S.epoch + into).clockTime
				local step = math.abs((now - last + 12) % 24 - 12)
				expect(step < 0.1).to.equal(true)
				last = now
			end
			local m = SkyClock.at(S, S.epoch + 1200 * 3 + 500)
			expect(m.day).to.equal(3)
			expect(m.phaseLeft).to.be.near(340, 1e-6)
		end)
	end)

	describe("SkyEvents", function()
		it("gives the same event for the same moment, however it is reached", function()
			local t = S.epoch + 1200 * 40 + 450
			local a = SkyEvents.eventAt(S, E, t)
			SkyEvents.eventAt(S, E, S.epoch + 1200 * 500 + 450) -- walk the chain far ahead
			local b = SkyEvents.eventAt(S, E, t) -- and back (the chain restarts from slot 0)
			expect(a).never.to.equal(nil)
			expect(a.id).to.equal(b.id)
			expect(a.startsAt).to.equal(S.epoch + 1200 * 40 + 420)
			expect(a.endsAt).to.equal(a.startsAt + 180)
			expect(a.boost).to.equal(E.boost)
		end)
		it("runs only inside the slots, on one slot in `every` (2026-12-19: 5, by day and by night in turn)", function()
			-- the config has no phase: slot 0 (day 0's day slot) is the first active one, then 5 (day 2's night slot), 10
			expect(E.every).to.equal(5)
			expect(E.boost).to.equal(2.5)
			expect(SkyEvents.eventAt(S, E, S.epoch + 419)).to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 420)).never.to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 600)).to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 990)).to.equal(nil) -- slot 1: no event
			expect(SkyEvents.eventAt(S, E, S.epoch + 1200 + 420)).to.equal(nil) -- slot 2
			expect(SkyEvents.eventAt(S, E, S.epoch + 2400 + 990)).never.to.equal(nil) -- slot 5, at night
			expect(SkyEvents.eventAt(S, E, S.epoch + 2400 + 1170)).to.equal(nil)
			local nextOne = SkyEvents.nextAt(S, E, S.epoch + 600)
			expect(nextOne.startsAt).to.equal(S.epoch + 2400 + 990)
			expect(nextOne.slot).to.equal(5)
			-- over 50 days: an event 1 slot in 5, 3 minutes each, so 6 % of the time; never two slots in a row
			local on, last = 0, -5
			for n = 0, 99 do
				if SkyEvents.active(E, n) then
					on += 1
					expect(n - last).to.equal(5)
					last = n
				end
			end
			expect(on).to.equal(20)
		end)
		it("gives each server its own phase and seed: other times and other events, the same for the same numbers", function()
			local function with(phase, seed)
				local copy = table.clone(E)
				copy.phase, copy.seed = phase, seed
				return copy
			end
			local a, a2, b = with(3, 111), with(3, 111), with(1, 999)
			SkyEvents.validate(S, a, M)
			SkyEvents.validate(S, b, M)
			-- phase 3: slots 3, 8, 13 run; phase 1: slots 1, 6, 11
			expect(SkyEvents.active(a, 3)).to.equal(true)
			expect(SkyEvents.active(a, 0)).to.equal(false)
			expect(SkyEvents.active(b, 1)).to.equal(true)
			local t = S.epoch + 1200 * 4 + 450 -- day 4's day slot: slot 8
			expect(SkyEvents.eventAt(S, a, t)).never.to.equal(nil)
			expect(SkyEvents.eventAt(S, b, t)).to.equal(nil)
			-- the same phase and seed in two tables (a server and its client): the same events
			local same = 0
			for day = 0, 199 do
				local ta = SkyEvents.nextAt(S, a, S.epoch + 1200 * day)
				local tb = SkyEvents.nextAt(S, a2, S.epoch + 1200 * day)
				expect(ta.startsAt).to.equal(tb.startsAt)
				expect(ta.id).to.equal(tb.id)
			end
			-- another seed on the same slots: mostly other events
			local c = with(3, 222)
			for j = 0, 99 do
				local n = 3 + 5 * j
				if SkyEvents.pick(a, n).id == SkyEvents.pick(c, n).id then
					same += 1
				end
			end
			expect(same < 50).to.equal(true)
			expect(function()
				SkyEvents.validate(S, with(5, 1), M)
			end).to.throw()
			local even = table.clone(E)
			even.every = 4
			expect(function()
				SkyEvents.validate(S, even, M)
			end).to.throw()
		end)
		it("never repeats an event, keeps night events at night and day events by day, and uses every event", function()
			local seen = {}
			local before = nil
			for j = 0, 2999 do
				local n = j * E.every -- the active slots (the config's phase is 0)
				local ev = SkyEvents.pick(E, n)
				expect(ev.id ~= before).to.equal(true)
				before = ev.id
				local slot = E.slots[n % #E.slots + 1]
				expect(ev.when == "Any" or ev.when == slot.when).to.equal(true)
				seen[ev.id] = true
			end
			for _, ev in E.events do
				expect(seen[ev.id]).to.equal(true)
			end
			expect(eventById("Aurora").when).to.equal("Night")
			expect(eventById("MeteorShower").when).to.equal("Night")
			expect(eventById("GoldenHour").when).to.equal("Day")
			expect(eventById("Eclipse").when).to.equal("Day")
			expect(eventById("Thunderstorm").when).to.equal("Any")
		end)
		it("finds the next time an event starts (the DevTools jump)", function()
			local t = S.epoch + 1200 * 10
			local at = SkyEvents.find(S, E, t, "MeteorShower", 400)
			expect(at).never.to.equal(nil)
			local running = SkyEvents.eventAt(S, E, at + 1)
			expect(running.id).to.equal("MeteorShower")
		end)
	end)

	describe("SkyEvents.boosted", function()
		it("multiplies one mutation x boost and keeps the table at 100%", function()
			local rows = SkyEvents.boosted(M, "Lava", 4)
			local total, lava, none = 0, 0, 0
			for _, row in rows do
				total += row.weight
				if row.id == "Lava" then
					lava = row.weight
				elseif row.id == "None" then
					none = row.weight
				end
			end
			-- the config's own Lava and plain rows (looked up by id: rows are added between them, 2026-12-07 Silver)
			local lavaRow, noneRow
			for _, row in M do
				if row.id == "Lava" then
					lavaRow = row
				elseif row.id == "None" then
					noneRow = row
				end
			end
			expect(total).to.be.near(100, 1e-9)
			expect(lava / none).to.be.near(4 * lavaRow.weight / noneRow.weight, 1e-9) -- x4 against the plain outcome
			DenTables.traits("Mutations (Lava Moon)", rows) -- a valid table
			expect(lavaRow.weight).to.equal(1) -- the config rows are not changed
		end)
	end)
end
