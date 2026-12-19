-- Pit dressing meshes: make ServerStorage.PropKit.PitKit (27 meshes, 7 models) from the SlopLab ids
-- (props_stud/studio/asset_ids.json, block pit). AssetService fetches the meshes (no HTTP setting needed). Run again if it
-- stops part way: it keeps what it made.
local IDS = {
	PitHeapBig_clodDark = "rbxassetid://112163432217266",
	PitHeapBig_handle = "rbxassetid://78629630937709",
	PitHeapBig_handleDark = "rbxassetid://115692807139665",
	PitHeapBig_spoil = "rbxassetid://75309467770767",
	PitHeapBig_spoilDark = "rbxassetid://126973426331438",
	PitHeapBig_spoilLight = "rbxassetid://100345241363085",
	PitHeapBig_spoilTop = "rbxassetid://117822350399898",
	PitHeapBig_steel = "rbxassetid://131918176932348",
	PitHeapBig_steelLight = "rbxassetid://82609915485981",
	PitHeapSmall_clodDark = "rbxassetid://122126627968873",
	PitHeapSmall_spoil = "rbxassetid://134657997477271",
	PitHeapSmall_spoilDark = "rbxassetid://106431407061098",
	PitHeapSmall_spoilLight = "rbxassetid://106339406748397",
	PitHeapSmall_spoilTop = "rbxassetid://104935045112371",
	PitHole_clodDark = "rbxassetid://106782310933839",
	PitHole_holeDark = "rbxassetid://123038474972528",
	PitHole_spoil = "rbxassetid://102120437270845",
	PitHole_spoilDark = "rbxassetid://110442884183110",
	PitSpill_spoil = "rbxassetid://121174636390091",
	PitSpill_spoilDark = "rbxassetid://125623234749361",
	PitSpill_spoilLight = "rbxassetid://78588305444711",
	PitWallSpillMedium_spoil = "rbxassetid://123471715564317",
	PitWallSpillMedium_spoilDark = "rbxassetid://134714245846131",
	PitWallSpillNarrow_spoil = "rbxassetid://100862576617586",
	PitWallSpillNarrow_spoilDark = "rbxassetid://73970333530498",
	PitWallSpillWide_spoil = "rbxassetid://104781113227316",
	PitWallSpillWide_spoilDark = "rbxassetid://100483122806653",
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
assert(#names == 27 and c == 1373 and d == 1941908392, "the pasted ids are " .. #names .. " " .. c .. "/" .. d .. ", not 27 1373/1941908392: paste again")
local SS = game:GetService("ServerStorage")
local S = require(SS.PropKitCode.PropKitSetup) :: any
local data = require(SS.PropKitCode.PropKitData_PitKit)
local r
for _ = 1, 20 do
	r = S.fromAssets({ ids = IDS, image = IMAGE, data = data, kit = "PitKit", seconds = 40 })
	if r.done then
		break
	end
end
assert(r.done, "the kit is not finished: run this chunk again")
local check = S.check({ data = data, kit = "PitKit" })
return string.format("kit done: %s templates in %s\ncheck: %s", tostring(r.templates), tostring(r.store), if check == "" then "clean" else check)
