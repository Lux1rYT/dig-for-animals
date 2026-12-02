--!nonstrict
-- Dig for Animals spec fixture: the world's bands as the world chat confirmed them on 2026-12-02 (its DigVolume
-- markers: surface Top -8 / Bottom -16; B01 -16..-144; B02 -144..-272; B03 -272..-400; B04 -400..-528; each biome's
-- ceiling 8 studs under its top, under the transition band). The specs use these instead of the live world, so they
-- run the same in any place; a place with the world can compare them with WorldInfo.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)
local BiomeBands = require(Game.Pure.BiomeBands)

local Fixture = {}

Fixture.restY = -8
Fixture.bands = {
	{ index = 1, name = "Blossom Valley", top = -16, bottom = -144, ceiling = -24, color = { 120, 200, 110 } },
	{ index = 2, name = "Crystal Falls", top = -144, bottom = -272, ceiling = -152, color = { 140, 120, 200 } },
	{ index = 3, name = "Wafer Cliffs", top = -272, bottom = -400, ceiling = -280, color = { 220, 190, 150 } },
	{ index = 4, name = "Glow Circuit", top = -400, bottom = -528, ceiling = -408, color = { 44, 52, 70 } },
}

function Fixture.rows()
	return BiomeBands.rows(GameConfig.Biomes, Fixture.bands, Fixture.restY)
end

return Fixture
