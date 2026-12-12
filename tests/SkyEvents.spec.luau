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
		it("runs only inside the slots: one by day, one at night", function()
			expect(SkyEvents.eventAt(S, E, S.epoch + 419)).to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 420)).never.to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 600)).to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 990)).never.to.equal(nil)
			expect(SkyEvents.eventAt(S, E, S.epoch + 1170)).to.equal(nil)
			local nextOne = SkyEvents.nextAt(S, E, S.epoch + 1180)
			expect(nextOne.startsAt).to.equal(S.epoch + 1200 + 420)
		end)
		it("never repeats an event, keeps night events at night and day events by day, and uses every event", function()
			local seen = {}
			local before = nil
			for n = 0, 2999 do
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
			local at = SkyEvents.find(S, E, t, "MeteorShower", 60)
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
