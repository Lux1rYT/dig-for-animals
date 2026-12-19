-- Christmas hand-over, dev place: make ServerStorage.PropKit.Xmas (19 props, 34 meshes) from the SlopLab ids
-- (props_stud/studio/asset_ids.json, block v2), as the hub kit v2 was made here on 2026-12-12. AssetService fetches the
-- meshes (no HTTP setting needed). Run again if it stops part way: it keeps what it made.
local IDS = {
	ChristmasTree_bulbBlue = "rbxassetid://107289805680391",
	ChristmasTree_bulbGold = "rbxassetid://110154691215473",
	ChristmasTree_bulbRed = "rbxassetid://73537479015714",
	ChristmasTree_cloud = "rbxassetid://92779577554924",
	ChristmasTree_flowerYellow = "rbxassetid://136376113249224",
	ChristmasTree_leafC = "rbxassetid://104209807046941",
	ChristmasTree_leafShade = "rbxassetid://108840791253204",
	ChristmasTree_starGold = "rbxassetid://86282065440012",
	ChristmasTree_trunkB = "rbxassetid://99576113255878",
	ChristmasTree_xmasRed = "rbxassetid://103106396907905",
	FenceLights_bulbBlue = "rbxassetid://73780743611819",
	FenceLights_bulbGold = "rbxassetid://86691410369617",
	FenceLights_bulbRed = "rbxassetid://106320212176419",
	FenceLights_leafShade = "rbxassetid://74721948442205",
	GiftPile_cloud = "rbxassetid://80223262426863",
	GiftPile_flowerYellow = "rbxassetid://84148109417429",
	GiftPile_leafC = "rbxassetid://91700268825429",
	GiftPile_xmasRed = "rbxassetid://136177813481681",
	SnowCap_Barrel_cloud = "rbxassetid://140729835329509",
	SnowCap_Bench_cloud = "rbxassetid://95480333433372",
	SnowCap_BushWide_cloud = "rbxassetid://72232047330331",
	SnowCap_Bush_cloud = "rbxassetid://97972379183076",
	SnowCap_Crates_cloud = "rbxassetid://118293368892307",
	SnowCap_FenceGate_cloud = "rbxassetid://97443447725729",
	SnowCap_FencePost_cloud = "rbxassetid://87768485013115",
	SnowCap_FenceRails_cloud = "rbxassetid://117311290280485",
	SnowCap_Hay_cloud = "rbxassetid://134036817259160",
	SnowCap_Lamp_cloud = "rbxassetid://121561380189335",
	SnowCap_Rock_cloud = "rbxassetid://135371005901906",
	SnowCap_Signpost_cloud = "rbxassetid://86918581592242",
	SnowCap_TreeL_cloud = "rbxassetid://89616377303998",
	SnowCap_TreeM_cloud = "rbxassetid://87085298217027",
	SnowCap_TreeS_cloud = "rbxassetid://137907952539690",
	SnowCap_Trough_cloud = "rbxassetid://114455384321442",
}
local IMAGE = "rbxassetid://94357049351382"
local SS = game:GetService("ServerStorage")
local S = require(SS.PropKitCode.PropKitSetup) :: any
local data = require(SS.PropKitCode.PropKitData_Xmas)
local r
for _ = 1, 20 do
	r = S.fromAssets({ ids = IDS, image = IMAGE, data = data, kit = "Xmas", seconds = 40 })
	if r.done then break end
end
assert(r.done, "the kit is not finished: run this chunk again")
local check = S.check({ data = data, kit = "Xmas" })
return string.format("kit done: %s templates in %s\ncheck: %s", tostring(r.templates), tostring(r.store), if check == "" then "clean" else check)
