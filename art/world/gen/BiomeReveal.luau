--!strict
-- The biome reveal, edit-time half (research/phase3/reveal_spec_v001.md; Max's decision 2026-12-02, "Reveal camera"):
--   Reveal.poses(cfg, index)            the hold's three poses: the bottom floor's raised look, `pan` degrees east of
--                                       south, south (the lead), and `pan` west of south
--   Reveal.data(cfg)                    the table the runtime player needs (bands, poses, plate colours, timing)
--   Reveal.install(cfg, playerSource, previewSource)
--                                       writes ReplicatedStorage.WorldReveal (BiomeRevealData generated from WorldConfig,
--                                       BiomeRevealPlayer) and StarterPlayerScripts.BiomeRevealPreview (the trigger)
--   Reveal.frame(cfg, index, phase, t)  a frame of the shot for captures: phase "dive" (from the top_level S camera to
--                                       the hold) or "hold" (the pan), t from 0 to 1
--   Reveal.bannerPreview(cfg, index)    the banner as a ScreenGui in StarterGui, for captures (nil index removes it)
-- The runtime half is BiomeRevealPlayer.luau and the trigger BiomeRevealPreview.client.luau (in the repo beside this).
-- v2 (2026-12-02): after the runtime's static review: the lead's own angle, the runtime's level path math, the Skip
-- button in the banner preview.
-- Status: run in Studio 2026-12-02 (play solo: a full reveal, the cut path, a skip with Space, a death mid-reveal; all restore). Not run: reduced motion, touch, gamepad, phones.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local Shots = require(script.Parent.Shots)
local BiomeBuild = require(script.Parent.BiomeBuild) :: any

local Reveal = {}

Reveal.PARAMS = {
	dive = 1.2, -- seconds: the player's camera down the pit to the hold
	hold = 1.8, -- seconds: the pan, with the banner
	back = 0.9, -- seconds: back to the player's camera
	skipAfter = 0.5, -- input before this many seconds does not skip (the held dig button)
	fade = 0.3, -- seconds of the banner's fade
	watchdog = 2, -- seconds past the shot's length after which the runtime ends it anyway
	pan = 12, -- degrees either side of the lead during the hold
	south = 180, -- the lead's direction when a biome's config gives none (Kit angles: N 0, E 90, S 180, W 270)
	cutTurn = 90, -- degrees: a larger turn from the player's camera to the shot is a cut, not a pan (no whip pans)
	floorMargin = 0.5, -- studs: the own floor hides once the camera is this far under its top
	headClear = 4, -- studs: the own avatar hides while the camera is this close to the head
	bannerWidth = 0.5, -- of the screen's width: inside the centre 60% for phones (vault: Cameras and Cutscenes)
	bannerHeight = 0.1,
	-- the banner's top: in the frame's top band (the hub's opening). At 0.16 it covered the top of every hero, which the
	-- hold looks up at: the crown, the candles, the reactor's ring (the first reveal frames, 2026-12-02); the heroes'
	-- tops stand at about 0.26 of the height
	bannerTop = 0.06,
	skipText = "SKIP >",
	folderName = "WorldReveal",
	dataName = "BiomeRevealData",
	playerName = "BiomeRevealPlayer",
	previewName = "BiomeRevealPreview",
	bannerPreviewName = "BiomeRevealBannerPreview",
}

-- The fields of PARAMS the runtime player reads (BiomeRevealPlayer.Params).
local RUNTIME = { "dive", "hold", "back", "skipAfter", "fade", "watchdog", "cutTurn", "floorMargin", "headClear", "bannerWidth",
	"bannerHeight", "bannerTop", "skipText" }

local function biome(cfg: any, index: number): any
	local B = cfg[string.format("B%02d", index)]
	assert(B, `WorldConfig has no B{string.format("%02d", index)}`)
	return B
end

-- The lead's direction in biome `index` (its config's lead.angle; Blossom Valley's tree stands at 190).
function Reveal.leadAngle(cfg: any, index: number): number
	local B = biome(cfg, index)
	return if B.lead and typeof(B.lead.angle) == "number" then B.lead.angle else Reveal.PARAMS.south
end

function Reveal.poses(cfg: any, index: number): (CFrame, CFrame, CFrame)
	local P = Reveal.PARAMS
	local lead = Reveal.leadAngle(cfg, index)
	return Shots.pose(cfg, "raised", index, "bottom", lead - P.pan), Shots.pose(cfg, "raised", index, "bottom", lead),
		Shots.pose(cfg, "raised", index, "bottom", lead + P.pan)
end

-- The biome's ceiling and bottom, relative to ORIGIN (as Shots.floors gives its floors).
local function band(cfg: any, index: number): (number, number)
	local S = Shots.PARAMS
	local floors = Shots.floors(cfg, index)
	return floors.top + S.topBelowCeiling, floors.bottom - S.bottomAbove
end

function Reveal.data(cfg: any): any
	local P = Reveal.PARAMS
	local params = {}
	for _, key in RUNTIME do
		params[key] = (P :: any)[key]
	end
	local biomes = {}
	for index = 1, cfg.BuiltBiomes do
		local B = biome(cfg, index)
		local C = BiomeBuild.colors(cfg, B)
		local ceiling, bottom = band(cfg, index)
		local from, mid, to = Reveal.poses(cfg, index)
		table.insert(biomes, {
			index = index,
			name = B.name,
			ceilingY = cfg.ORIGIN.Y + ceiling,
			bottomY = cfg.ORIGIN.Y + bottom,
			axis = cfg.ORIGIN + Vector3.new(0, ceiling, 0),
			holdFrom = from,
			holdMid = mid,
			holdTo = to,
			fieldOfView = Shots.PARAMS.fieldOfView,
			plate = C.plate,
			plateText = C.plateText,
		})
	end
	return { params = params, biomes = biomes }
end

-- Luau source for a value: numbers, strings, booleans, Vector3, CFrame, Color3 and tables of them.
local function source(v: any, indent: string): string
	local t = typeof(v)
	if t == "number" then
		return if v == math.floor(v) and math.abs(v) < 1e9 then string.format("%d", v) else string.format("%.6f", v)
	elseif t == "string" then
		return string.format("%q", v)
	elseif t == "boolean" then
		return tostring(v)
	elseif t == "Vector3" then
		return string.format("Vector3.new(%.6f, %.6f, %.6f)", v.X, v.Y, v.Z)
	elseif t == "Color3" then
		return string.format("Color3.fromRGB(%d, %d, %d)", math.round(v.R * 255), math.round(v.G * 255), math.round(v.B * 255))
	elseif t == "CFrame" then
		local parts = {}
		for _, c in { v:GetComponents() } do
			table.insert(parts, string.format("%.6f", c))
		end
		return "CFrame.new(" .. table.concat(parts, ", ") .. ")"
	elseif t == "table" then
		local inner = indent .. "\t"
		local lines = {}
		if #v > 0 then
			for _, item in ipairs(v) do
				table.insert(lines, inner .. source(item, inner) .. ",")
			end
		else
			local keys = {}
			for k in v do
				table.insert(keys, k)
			end
			table.sort(keys)
			for _, k in keys do
				table.insert(lines, string.format("%s%s = %s,", inner, k, source(v[k], inner)))
			end
		end
		return "{\n" .. table.concat(lines, "\n") .. "\n" .. indent .. "}"
	end
	error(`BiomeReveal: cannot write a {t} as source`)
end

function Reveal.install(cfg: any, playerSource: string, previewSource: string): string
	local P = Reveal.PARAMS
	local folder = ReplicatedStorage:FindFirstChild(P.folderName)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = P.folderName
		folder:SetAttribute("Note", "The biome reveal preview (art/world/gen/BiomeReveal*.luau). Not gameplay code.")
		folder.Parent = ReplicatedStorage
	end
	local function module(name: string, text: string)
		local old = (folder :: Instance):FindFirstChild(name)
		if old then
			old:Destroy()
		end
		local m = Instance.new("ModuleScript")
		m.Name = name
		m.Source = text
		m.Parent = folder
	end
	module(P.dataName, "-- Generated by BiomeReveal.install from WorldConfig (art/world/gen). Do not edit: install again.\nreturn "
		.. source(Reveal.data(cfg), "") .. "\n")
	module(P.playerName, playerSource)
	local scripts = StarterPlayer:FindFirstChildOfClass("StarterPlayerScripts")
	assert(scripts, "StarterPlayer has no StarterPlayerScripts")
	local old = scripts:FindFirstChild(P.previewName)
	if old then
		old:Destroy()
	end
	local preview = Instance.new("LocalScript")
	preview.Name = P.previewName
	preview.Source = previewSource
	preview.Parent = scripts
	return string.format("installed ReplicatedStorage.%s (%s for %d biomes, %s) and StarterPlayerScripts.%s", P.folderName, P.dataName,
		cfg.BuiltBiomes, P.playerName, P.previewName)
end

local function smooth(a: number): number
	local x = math.clamp(a, 0, 1)
	return x * x * (3 - 2 * x)
end

-- The runtime's shot math (BiomeRevealPlayer: path, level, the same easing), for frames of the shot in captures.
local function yawPitch(look: Vector3): (number, number)
	return math.atan2(look.X, look.Z), math.asin(math.clamp(look.Y, -1, 1))
end

local function frameAt(position: Vector3, yaw0: number, pitch0: number, yaw1: number, pitch1: number, e: number): CFrame
	local yaw = yaw0 + ((yaw1 - yaw0 + math.pi) % (2 * math.pi) - math.pi) * e
	local pitch = pitch0 + (pitch1 - pitch0) * e
	local c = math.cos(pitch)
	return CFrame.lookAt(position, position + Vector3.new(c * math.sin(yaw), math.sin(pitch), c * math.cos(yaw)))
end

local function path(p0: Vector3, p3: Vector3, axis: Vector3, t: number): Vector3
	local p1 = Vector3.new(axis.X, p0.Y, axis.Z)
	local p2 = Vector3.new(axis.X, p3.Y, axis.Z)
	local u = 1 - t
	return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
end

-- A frame of the shot as the runtime plays it, starting from the top_level camera facing the lead (a player looking
-- at the lead as they enter, so the turn is small and there is no cut): phase "dive" or "hold", t from 0 to 1.
function Reveal.frame(cfg: any, index: number, phase: string, t: number): CFrame
	local from, _, to = Reveal.poses(cfg, index)
	local yawFrom, pitchFrom = yawPitch(from.LookVector)
	local yawTo, pitchTo = yawPitch(to.LookVector)
	if phase == "hold" then
		local e = smooth(t)
		return frameAt(from.Position:Lerp(to.Position, e), yawFrom, pitchFrom, yawTo, pitchTo, e)
	end
	assert(phase == "dive", `BiomeReveal.frame: unknown phase '{phase}'`)
	local start = Shots.pose(cfg, "centre", index, "top", Reveal.leadAngle(cfg, index))
	local yawStart, pitchStart = yawPitch(start.LookVector)
	local ceiling = band(cfg, index)
	local axis = cfg.ORIGIN + Vector3.new(0, ceiling, 0)
	return frameAt(path(start.Position, from.Position, axis, t), yawStart, pitchStart, yawFrom, pitchFrom, smooth(t))
end

-- The banner as the runtime draws it, in StarterGui so the edit viewport shows it (for captures). A nil index removes it.
function Reveal.bannerPreview(cfg: any, index: number?): string
	local P = Reveal.PARAMS
	local old = StarterGui:FindFirstChild(P.bannerPreviewName)
	if old then
		old:Destroy()
	end
	if not index then
		return "banner preview removed"
	end
	local C = BiomeBuild.colors(cfg, biome(cfg, index))
	local gui = Instance.new("ScreenGui")
	gui.Name = P.bannerPreviewName
	gui.IgnoreGuiInset = true
	gui:SetAttribute("Note", "Edit-time preview of the biome reveal's banner, for captures. Safe to delete.")
	local plate = Instance.new("Frame")
	plate.AnchorPoint = Vector2.new(0.5, 0)
	plate.Position = UDim2.fromScale(0.5, P.bannerTop)
	plate.Size = UDim2.fromScale(P.bannerWidth, P.bannerHeight)
	plate.BackgroundColor3 = C.plate
	plate.BackgroundTransparency = 0.1
	plate.BorderSizePixel = 0
	plate.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.18, 0)
	corner.Parent = plate
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.8)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Font = Enum.Font.GothamBlack
	label.Text = string.upper(biome(cfg, index).name)
	label.TextScaled = true
	label.TextColor3 = C.plateText
	label.Parent = plate
	local skip = Instance.new("TextLabel") -- the runtime's Skip button as it looks once a skip works
	skip.Name = "Skip"
	skip.AnchorPoint = Vector2.new(1, 1)
	skip.Position = UDim2.fromScale(0.97, 0.95)
	skip.Size = UDim2.fromScale(0.14, 0.08)
	skip.Font = Enum.Font.GothamBold
	skip.Text = P.skipText
	skip.TextScaled = true
	skip.TextColor3 = C.plateText
	skip.BackgroundColor3 = C.plate
	skip.BackgroundTransparency = 0.25
	skip.Parent = gui
	local skipCorner = Instance.new("UICorner")
	skipCorner.CornerRadius = UDim.new(0.3, 0)
	skipCorner.Parent = skip
	gui.Parent = StarterGui
	return "banner preview for biome " .. index
end

return Reveal
