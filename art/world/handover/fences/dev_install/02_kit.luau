-- Fence levels, dev place: make ServerStorage.PropKit.FenceLevelsKit (79 meshes) from the SlopLab ids
-- (props_stud/studio/asset_ids.json, block fences). AssetService fetches the meshes (no HTTP setting needed). Run
-- again if it stops part way: it keeps what it made.
local IDS = {
	Fence2BayA_plankA = "rbxassetid://135184743990987",
	Fence2BayA_straw = "rbxassetid://102883120424030",
	Fence2BayA_woodDark = "rbxassetid://105997214126083",
	Fence2BayB_carrot = "rbxassetid://112412447361717",
	Fence2BayB_carrotShade = "rbxassetid://117591555562925",
	Fence2BayB_leafA = "rbxassetid://125334534025820",
	Fence2BayB_leafB = "rbxassetid://132085920112641",
	Fence2BayB_soil = "rbxassetid://96571973133534",
	Fence2BayB_straw = "rbxassetid://100763623349383",
	Fence2Corner_carrot = "rbxassetid://113525512930091",
	Fence2Corner_carrotShade = "rbxassetid://133904172597386",
	Fence2Corner_leafA = "rbxassetid://73950281656861",
	Fence2Corner_leafB = "rbxassetid://72857582395074",
	Fence2Corner_soil = "rbxassetid://84037252737217",
	Fence2Post_carrot = "rbxassetid://83907748364686",
	Fence2Post_carrotShade = "rbxassetid://77538143812304",
	Fence2Post_leafA = "rbxassetid://106124252849889",
	Fence2Post_leafB = "rbxassetid://82874413375575",
	Fence2Post_soil = "rbxassetid://133545423645019",
	Fence3BayA_bone = "rbxassetid://128345560720342",
	Fence3BayA_boneShade = "rbxassetid://116499100888868",
	Fence3BayA_soil = "rbxassetid://120298546078208",
	Fence3BayB_bone = "rbxassetid://119430382651653",
	Fence3BayB_soil = "rbxassetid://138638608162723",
	Fence3Corner_bone = "rbxassetid://128323251951701",
	Fence3Corner_soil = "rbxassetid://78343671772359",
	Fence3Post_bone = "rbxassetid://83525511343634",
	Fence3Post_soil = "rbxassetid://95755353474087",
	Fence4BayA_cream = "rbxassetid://123610126199207",
	Fence4BayA_leafC = "rbxassetid://97757524872126",
	Fence4BayA_mushRed = "rbxassetid://89474372175114",
	Fence4BayA_mushRedShade = "rbxassetid://73368411053894",
	Fence4BayA_trunkA = "rbxassetid://134619999078043",
	Fence4BayA_woodLight = "rbxassetid://113953038706479",
	Fence4BayB_cream = "rbxassetid://96492025254227",
	Fence4BayB_leafC = "rbxassetid://114723866778862",
	Fence4BayB_mushRed = "rbxassetid://137361488822440",
	Fence4BayB_mushRedShade = "rbxassetid://128034930058908",
	Fence4Corner_cream = "rbxassetid://81114587214411",
	Fence4Corner_leafC = "rbxassetid://102144537596031",
	Fence4Corner_mushRed = "rbxassetid://78938194564346",
	Fence4Corner_mushRedShade = "rbxassetid://137950692569119",
	Fence4Post_cream = "rbxassetid://95634511975618",
	Fence4Post_mushRed = "rbxassetid://102126671200247",
	Fence4Post_mushRedShade = "rbxassetid://139524020165451",
	Fence5BayA_amethyst = "rbxassetid://90818121574147",
	Fence5BayA_amethystLight = "rbxassetid://74827967681396",
	Fence5BayA_rock = "rbxassetid://86216182475296",
	Fence5BayA_rockShade = "rbxassetid://129450974925583",
	Fence5BayA_rockTop = "rbxassetid://93953759217280",
	Fence5BayB_amethyst = "rbxassetid://95606985607068",
	Fence5BayB_amethystLight = "rbxassetid://83508875165704",
	Fence5BayB_rock = "rbxassetid://133836935284628",
	Fence5BayB_rockShade = "rbxassetid://87304635349485",
	Fence5BayB_rockTop = "rbxassetid://82857986443286",
	Fence5Corner_amethyst = "rbxassetid://106230219671125",
	Fence5Corner_amethystGlow = "rbxassetid://88956192706527",
	Fence5Corner_rock = "rbxassetid://88422328706308",
	Fence5Corner_rockShade = "rbxassetid://97822673610307",
	Fence5Corner_rockTop = "rbxassetid://122688795978412",
	Fence5Post_amethyst = "rbxassetid://72317436677976",
	Fence5Post_amethystLight = "rbxassetid://131182670503224",
	Fence5Post_rock = "rbxassetid://76027208668448",
	Fence5Post_rockShade = "rbxassetid://71814075070603",
	Fence5Post_rockTop = "rbxassetid://83805515621205",
	Fence6BayA_emerald = "rbxassetid://99202577764580",
	Fence6BayA_gold = "rbxassetid://129846291678190",
	Fence6BayA_goldShade = "rbxassetid://118101175128415",
	Fence6BayB_gold = "rbxassetid://134116482128673",
	Fence6BayB_goldShade = "rbxassetid://105095616329655",
	Fence6BayB_ruby = "rbxassetid://108590210487685",
	Fence6Corner_gold = "rbxassetid://91388610884506",
	Fence6Corner_goldShade = "rbxassetid://95315628512656",
	Fence6Corner_ruby = "rbxassetid://98582702987123",
	Fence6Corner_rubyLight = "rbxassetid://132966582646562",
	Fence6Corner_woodDark = "rbxassetid://105150101397751",
	Fence6Post_gold = "rbxassetid://75026502241071",
	Fence6Post_goldShade = "rbxassetid://100183538145168",
	Fence6Post_woodLight = "rbxassetid://101533695129820",
}
local IMAGE = "rbxassetid://114641651167667"
local function ck(s: string): (number, number)
	s = s:gsub("\r\n", "\n")
	local k = 0
	for i = 1, #s do
		k = (k * 31 + string.byte(s, i)) % 2147483647
	end
	return #s, k
end
local names = {}
for k in IDS do
	table.insert(names, k)
end
table.sort(names)
local lines = {}
for _, k in names do
	table.insert(lines, k .. "=" .. IDS[k] .. "\n")
end
local c, d = ck(table.concat(lines) .. IMAGE)
assert(#names == 79 and c == 3812 and d == 1347776025, "the pasted ids are " .. #names .. " " .. c .. "/" .. d .. ", not 79 3812/1347776025: paste again")
local SS = game:GetService("ServerStorage")
local S = require(SS.PropKitCode.PropKitSetup) :: any
local data = require(SS.PropKitCode.PropKitData_FenceLevelsKit)
local r
for _ = 1, 20 do
	r = S.fromAssets({ ids = IDS, image = IMAGE, data = data, kit = "FenceLevelsKit", seconds = 40 })
	if r.done then break end
end
assert(r.done, "the kit is not finished: run this chunk again")
local check = S.check({ data = data, kit = "FenceLevelsKit" })
return string.format("kit done: %s templates in %s\ncheck: %s", tostring(r.templates), tostring(r.store), if check == "" then "clean" else check)
