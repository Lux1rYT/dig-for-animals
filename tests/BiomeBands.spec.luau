--!nonstrict
-- Dig for Animals spec: BiomeBands (the world's bands to dig rows) and the reveal rule. Pure logic only.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local BiomeBands = require(Game.Pure.BiomeBands)
local GameConfig = require(Game.GameConfig)
local WorldFixture = require(script.Parent.WorldFixture)

local function copyBands()
	local out = {}
	for i, band in WorldFixture.bands do
		out[i] = table.clone(band)
	end
	return out
end

return function()
	describe("BiomeBands.rows on the world's bands", function()
		it("puts biome 1 from the resting floor and the rest at their bands, in studs", function()
			local rows = WorldFixture.rows()
			expect(#rows).to.equal(#GameConfig.Biomes)
			expect(rows[1].from).to.equal(0)
			expect(rows[1].to).to.equal(136)
			expect(rows[2].from).to.equal(136)
			expect(rows[2].to).to.equal(264)
			expect(rows[4].to).to.equal(520)
		end)
		it("takes names and colours from the world and gameplay from GameConfig", function()
			local rows = WorldFixture.rows()
			for i, row in rows do
				expect(row.name).to.equal(WorldFixture.bands[i].name)
				expect(row.id).to.equal(GameConfig.Biomes[i].id)
				expect(row.powerRequired).to.equal(GameConfig.Biomes[i].powerRequired)
				expect(row.denSpacing).to.be.near((row.to - row.from) / GameConfig.Biomes[i].densPerBiome)
				expect(row.luck).to.equal(GameConfig.Biomes[i].luck)
			end
		end)
		it("puts each reveal at the biome's ceiling, inside the biome", function()
			local rows = WorldFixture.rows()
			expect(rows[1].revealAt).to.equal(16)
			expect(rows[2].revealAt).to.equal(144)
			for _, row in rows do
				expect(row.revealAt >= row.from and row.revealAt <= row.to).to.equal(true)
			end
		end)
		it("refuses bands with a gap, the wrong order or too few for the config", function()
			local gap = copyBands()
			gap[2].top = -150
			expect(function()
				BiomeBands.rows(GameConfig.Biomes, gap, WorldFixture.restY)
			end).to.throw()
			local swapped = copyBands()
			swapped[1], swapped[2] = swapped[2], swapped[1]
			expect(function()
				BiomeBands.rows(GameConfig.Biomes, swapped, WorldFixture.restY)
			end).to.throw()
			expect(function()
				BiomeBands.rows(GameConfig.Biomes, { WorldFixture.bands[1] }, WorldFixture.restY)
			end).to.throw()
		end)
	end)

	describe("BiomeBands.revealDue", function()
		it("is due once, when a floor passes a ceiling it has not seen", function()
			local rows = WorldFixture.rows()
			expect(BiomeBands.revealDue(rows, 0, 15, {})).to.equal(nil)
			expect(BiomeBands.revealDue(rows, 15, 16.5, {})).to.equal(1)
			expect(BiomeBands.revealDue(rows, 15, 16.5, { [1] = true })).to.equal(nil)
			expect(BiomeBands.revealDue(rows, 140, 145, { [1] = true })).to.equal(2)
		end)
		it("never reveals a biome deeper than the deepest open one", function()
			local rows = WorldFixture.rows()
			-- a band whose ceiling is its top puts the next biome's reveal exactly on the open biome's floor
			expect(BiomeBands.revealDue(rows, 140, 145, { [1] = true }, 1)).to.equal(nil)
			expect(BiomeBands.revealDue(rows, 140, 145, { [1] = true }, 2)).to.equal(2)
		end)
		it("reveals only where a long move lands", function()
			local rows = WorldFixture.rows()
			expect(BiomeBands.revealDue(rows, 0, 300, {})).to.equal(3)
		end)
		it("converts depth and height both ways", function()
			expect(BiomeBands.y(-8, 136)).to.equal(-144)
			expect(BiomeBands.depth(-8, -144)).to.equal(136)
		end)
	end)
end
