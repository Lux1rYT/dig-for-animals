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
	-- biome 5 (2026-12-07): the dev place's Band5, built from the world chat's hand-over on 2026-12-05
	{ index = 5, name = "Sudsy Springs", top = -528, bottom = -656, ceiling = -536, color = { 106, 138, 128 } },
	-- biome 6 (2026-12-08): Ember Core from the world chat's hand-over (art/world/handover/b06), its DigVolume marker
	{ index = 6, name = "Ember Core", top = -656, bottom = -784, ceiling = -664, color = { 38, 31, 32 } },
	-- biomes 7 and 8 (2026-12-09): Upside Outback and Star Side from the world chat's hand-overs (art/world/handover/b07,
	-- b08), read from the dev place's DigVolume markers and reveal data
	{ index = 7, name = "Upside Outback", top = -784, bottom = -912, ceiling = -792, color = { 142, 106, 85 } },
	{ index = 8, name = "Star Side", top = -912, bottom = -1040, ceiling = -920, color = { 49, 55, 76 } },
	-- biome 9 (2026-12-11): Cheddar Moon from the world chat's hand-over (art/world/handover/b09), its DigVolume marker
	-- and the bible's dig base #8F7A4A
	{ index = 9, name = "Cheddar Moon", top = -1040, bottom = -1168, ceiling = -1048, color = { 143, 122, 74 } },
	-- biome 10 (2026-12-12): Void Isles from the world chat's hand-over (art/world/handover/b10), its DigVolume marker
	-- and the bible's dig base #342B44
	{ index = 10, name = "Void Isles", top = -1168, bottom = -1296, ceiling = -1176, color = { 52, 43, 68 } },
}

function Fixture.rows()
	return BiomeBands.rows(GameConfig.Biomes, Fixture.bands, Fixture.restY)
end

return Fixture
