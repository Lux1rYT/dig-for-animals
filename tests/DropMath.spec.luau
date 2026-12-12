--!nonstrict
-- Dig for Animals spec: DropMath (the shovel drop block-out: where a throw stops, its luck and its fall). Pure logic.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local DropMath = require(Game.Pure.DropMath)
local GameConfig = require(Game.GameConfig)
local Fixture = require(script.Parent.WorldFixture)
local LevelMath = require(Game.Pure.LevelMath)

local D = GameConfig.Drop
local margin = GameConfig.Dive.denMargin
local LC = GameConfig.Levels.count

return function()
	local rows = Fixture.rows()

	describe("GameConfig.Drop", function()
		it("is valid and plays ending A, Max's core loop (2026-12-02)", function()
			DropMath.validate(D)
			expect(D.ending).to.equal("A")
		end)
	end)

	describe("DropMath.reach", function()
		it("lands a fresh player just under biome 1's ceiling, and the bar adds its head start", function()
			local bad = DropMath.reach(D, rows, 1, 1, 0, 0, margin, LC)
			expect(bad).to.be.near(rows[1].revealAt + D.reach.firstLevelStuds)
			-- level I's room under the deeper first-level stop is small (about 13.7 studs in the world's biome 1), so a
			-- head start that fits shows the add, and PERFECT's 20 stops at the level's floor
			local floor = LevelMath.bounds(rows[1], LC)[1].to - margin
			local head = math.min(5, (floor - bad) / 2)
			local some = DropMath.reach(D, rows, 1, 1, 0, head, margin, LC)
			expect(some - bad).to.be.near(head * D.reach.bonusScale)
			local perfect = DropMath.reach(D, rows, 1, 1, 0, 20, margin, LC)
			expect(perfect).to.be.near(math.min(bad + 20 * D.reach.bonusScale, floor))
		end)
		it("goes firstLevelStuds under the crust in a biome's first level and intoStuds under the line in the others", function()
			for target = 1, #rows do
				local b = LevelMath.bounds(rows[target], LC)
				for level = 1, LC do
					local power = LevelMath.gate(rows[target], level)
					local into = if level == 1 then D.reach.firstLevelStuds else D.reach.intoStuds
					local top = math.max(b[level].from, rows[target].revealAt)
					local least = math.min(top + into, b[level].to - margin)
					-- the gate's own power: no progress toward the next gate, no bar (the deepest level of the deepest
					-- playable biome has no next gate and counts as full, so it is left out)
					if not (target == #rows and level == LC) then
						expect(DropMath.reach(D, rows, target, target, power, 0, margin, LC)).to.be.near(least)
					end
				end
			end
		end)
		it("goes deeper as Dig Power climbs, level by level, never past the biome's floor", function()
			local low = DropMath.reach(D, rows, 1, 1, 10, 0, margin, LC)
			local high = DropMath.reach(D, rows, 1, 1, 90, 0, margin, LC)
			expect(high > low).to.equal(true)
			-- level I's gate only: the throw stays inside level I
			expect(low < LevelMath.bounds(rows[1], LC)[1].to).to.equal(true)
			local most = DropMath.reach(D, rows, 1, 1, 1e9, 1e9, margin, LC)
			expect(most).to.be.near(rows[1].to - margin)
		end)
		it("never passes the floor of the deepest open level, whatever the bar gives", function()
			for level = 1, LC do
				local power = LevelMath.gate(rows[2], level)
				local depth = DropMath.reach(D, rows, 2, 2, power, 1e9, margin, LC)
				expect(depth <= LevelMath.bounds(rows[2], LC)[level].to - margin + 1e-9).to.equal(true)
				expect(LevelMath.at(rows[2], depth, LC)).to.equal(level)
			end
		end)
		it("treats a picked biome above the deepest open one, and the deepest playable biome, as full", function()
			local function full(index)
				local band = LevelMath.bounds(rows[index], LC)[LC]
				local top = math.max(band.from, rows[index].revealAt)
				local room = band.to - margin - top - D.reach.intoStuds
				return top + D.reach.intoStuds + D.reach.powerShare * room
			end
			expect(DropMath.reach(D, rows, 2, 4, 0, 0, margin, LC)).to.be.near(full(2))
			expect(DropMath.reach(D, rows, 4, 4, 1e9, 0, margin, LC)).to.be.near(full(4))
		end)
		it("always lands inside the target biome's open air", function()
			for target = 1, #rows do
				for _, head in { 0, 7, 13, 20 } do
					local depth = DropMath.reach(D, rows, target, target, 0, head, margin, LC)
					expect(depth >= rows[target].revealAt).to.equal(true)
					expect(depth <= rows[target].to - margin + 1e-9).to.equal(true)
				end
			end
		end)
	end)

	describe("DropMath.luckAt", function()
		it("is x1 at the rim and climbs with depth", function()
			expect(DropMath.luckAt(D, rows, 0)).to.be.near(1)
			local a = DropMath.luckAt(D, rows, 100)
			local b = DropMath.luckAt(D, rows, 400)
			expect(b > a and a > 1).to.equal(true)
			expect(DropMath.luckAt(D, rows, 520)).to.be.near(1 + D.luck.perStud * 520)
		end)
		it("adds each level's step inside a biome", function()
			local L = GameConfig.Levels
			local b = LevelMath.bounds(rows[2], L.count)
			local d1, d3 = (b[1].from + b[1].to) / 2, (b[3].from + b[3].to) / 2
			expect(DropMath.luckAt(D, rows, d1, L)).to.be.near(DropMath.luckAt(D, rows, d1))
			expect(DropMath.luckAt(D, rows, d3, L)).to.be.near(DropMath.luckAt(D, rows, d3) * (1 + 2 * L.luckStep))
		end)
		it("D3, real odds (Max, 2026-12-07): starts again at x1 at every biome's top and reaches perLevel ^ levels at its bottom", function()
			local L, R = GameConfig.Levels, table.clone(GameConfig.Roll)
			R.mode = "rarestFirst"
			for i, row in rows do
				local b = LevelMath.bounds(row, L.count)
				local own = if type(row.luck) == "number" then row.luck else 1
				expect(DropMath.luckAt(D, rows, b[1].from, L, R)).to.be.near(own)
				local bottom = DropMath.luckAt(D, rows, b[L.count].to - 1e-6, L, R)
				expect(bottom).to.be.near(own * R.perLevel ^ L.count, 0.01)
				if i > 1 then
					-- the same depth luck in every biome: no climb over the world's levels any more
					local mid = (b[2].from + b[2].to) / 2
					local first = LevelMath.bounds(rows[1], L.count)[2]
					expect(DropMath.luckAt(D, rows, mid, L, R) / own).to.be.near(DropMath.luckAt(D, rows, (first.from + first.to) / 2, L, R) / (if type(rows[1].luck) == "number" then rows[1].luck else 1), 0.01)
				end
			end
		end)
	end)

	describe("DropMath.timeline", function()
		it("breaks every crust above the landing, in order, and lands at the depth", function()
			local depth = DropMath.reach(D, rows, 4, 4, 1e9, 20, margin, LC)
			local line = DropMath.timeline(D, rows, depth)
			local crusts, last = {}, -1
			for _, e in line.events do
				expect(e.t >= last).to.equal(true)
				last = e.t
				if e.kind == "crust" then
					table.insert(crusts, e.index)
				end
			end
			expect(#crusts).to.equal(4)
			for i = 1, 4 do
				expect(crusts[i]).to.equal(i)
			end
			expect(DropMath.depthAt(line, line.landAt + 5)).to.be.near(depth)
			expect(DropMath.depthAt(line, 0)).to.equal(0)
		end)
		it("never moves the shovel back up", function()
			local line = DropMath.timeline(D, rows, 300)
			local before = 0
			for t = 0, line.landAt + 0.2, 0.013 do
				local d = DropMath.depthAt(line, t)
				expect(d >= before - 1e-9).to.equal(true)
				before = d
			end
		end)
		it("whooshes through the biomes it passes and spends the most time in the one it stops in", function()
			local depth = DropMath.reach(D, rows, 4, 4, 1e9, 20, margin, LC)
			local line = DropMath.timeline(D, rows, depth)
			local enter, spans = {}, {}
			for _, e in line.events do
				if e.kind == "biome" then
					enter[e.index] = e.t
				elseif e.kind == "crust" and e.index > 1 then
					spans[e.index - 1] = e.t - enter[e.index - 1]
				end
			end
			spans[4] = line.landAt - enter[4]
			expect(spans[1]).to.be.near(D.fall.passSeconds[1], 0.02)
			for i = 1, 3 do
				expect(spans[4] > spans[i]).to.equal(true)
			end
			expect(spans[3] > spans[2]).to.equal(true) -- the approach to the frontier slows down
		end)
		it("lands a throw into biome 1 or 2 within 5 s of the throw", function()
			for target = 1, 2 do
				local need = rows[target + 1].powerRequired - 1
				local depth = DropMath.reach(D, rows, target, target, need, 20, margin, LC)
				expect(DropMath.timeline(D, rows, depth).landAt < 5).to.equal(true)
			end
		end)
		it("keeps the deepest throw's show well under 12 s (the reveal comes on top)", function()
			local line = DropMath.timeline(D, rows, rows[4].to - margin)
			expect(line.total < 12).to.equal(true)
			local shallow = DropMath.timeline(D, rows, rows[1].revealAt + D.reach.intoStuds)
			expect(shallow.total < line.total).to.equal(true)
		end)
	end)
end
