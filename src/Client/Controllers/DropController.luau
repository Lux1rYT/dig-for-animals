--!strict
-- Dig for Animals: DropController (client)
-- Install: StarterPlayerScripts/Client/Controllers/DropController (ModuleScript)
--
-- The shovel drop's show: a BLOCK-OUT for Max to play both endings and pick the core dig loop (2026-12-02; the dig
-- concepts note, "Max's picks" and "Shovel Drop in detail"; GameConfig.Drop), shaped after Max's two reference videos
-- of a toss game: its beats, its speed and its live readouts, never that game's names, art or layout. DiveController
-- calls Windup() when the dig bar starts and Play() with the server's strike reply. It shows what the server decided
-- and decides nothing.
--   * The bar (Windup): the camera in front of you, a little to the side, you turned toward the pit's middle with the
--     shovel big in your hand; the dig bar is the GUI's own (DigCharge).
--   * The throw: the shovel flips out of your hand in an arc to the middle of the pit; the camera turns to keep it in
--     view, then follows it down on the reveal camera's path (the world's BiomeRevealPlayer: in toward the pit's axis,
--     along it; level frames, no roll), ported here because that module keeps it to itself.
--   * The fall follows Pure/DropMath.timeline, the server's numbers: it whooshes through the biomes it passes and
--     slows in the one it stops in, where the luck number climbs. At the top of each biome a crust fills the pit, drawn
--     by this client only, in the soil of the biome above (FloorLooks.soil: a biome listed in GameConfig.FloorLooks.soil
--     gets its own textured material and colours, or an overlay image or MaterialVariant via FloorLooks.dress, as
--     Wafer Cliffs' wafer grid; the 2026-12-05 sample for Max was Blossom Valley; the others keep the
--     ground look, FloorLooks V4: muted dirt, flat stones, a light tint of the biome above, no rim). The shovel smashes through: the crust is swapped for one with a hole whose wall is shaded dark brown at
--     the bottom to light brown at the top (the only shading: a real wall), and debris bursts out: dirt plus the
--     biome's own material (petals, crystal shards, wafer crumbs, circuit chips: GameConfig.Drop.debris.byBiome).
--     Coloured parts only: no glow, no aura, no upload.
--   * Readouts (greybox; the GUI chat styles them after Max picks): the biome's name with a bar for how far through it
--     the shovel is; the depth on a line through the shovel; a line at your record depth that turns into NEW RECORD!
--     when passed; a corner card with the luck multiplier (min(luck x DropMath.luckAt, cap): what the server rolls
--     with; it freezes at the stop) and the rarest tier this biome can give (a tier, never an animal); a depth bar on
--     the right edge with a tick per biome. The GUI's BiomeBanner only with Drop.banner on (it covered the shovel on
--     phones).
--   * The stop: the shovel digs in with a dirt burst and cracked ground (a crack image picked at random from
--     GameConfig.Drop.cracks, spreading out, over a dark hole mark).
--     Ending A: the animal the server rolled bursts out (AnimalReveal), its name fills in, then it rides back up the
--     pit (the biomes in reverse, the luck frozen) and lands beside you with a thump; opts.kept() fires as it starts
--     up, so the server has banked it and the next throw is ready when it lands. Ending B: opts.arrive() puts you on
--     your floor down there (DiveController), then the camera is yours.
--   * Skippable after Drop.skipAfter (tap, click, Space, Return, E, a gamepad face button or SKIP): straight to the
--     stop; a tap also hurries the animal's ride home. Reduced motion: a cut to the stop, no throw, no fall, no shake.
--     The player's first throw (the server's drop.firstThrow) plays in full: no SKIP, no hurry, no QUICK REVEALS (Max,
--     GUI round 29: "Off for first throw"; the guide slice of S3, 2026-12-12; run in Studio 2026-12-12 on desktop:
--     no SKIP shown, skip keys ignored).
--   * Captures: the player attribute DropFreeze (seconds into the show) pins its clock, and FxKit's, until cleared.
--   * Measures, printed once per drop ("[Drop] ..."): the seconds of each beat, tap to animal, frame costs, the parts
--     this show added at most, and (ReplicatedStorage attribute DropMeasure) each biome's streamed parts at entry.
-- Status: the first version ran in Studio 2026-12-02 (both endings, desktop and phone size); this version (the
-- reference's beats) is described in the scripting plan's "Shovel drop block-out" section.
-- D1 (2026-12-02): the readouts are the GUI chat's Gui/DropHud (GameConfig.Drop.hud "styled"; "greybox" or a failed
-- load keeps the block-out's own): start/update/newRecord/setSkip/skipped/card/cardLetters/stop, depths in metres; the
-- card's NEW! and income come from the server's strike reply. Run in Studio 2026-12-02 (desktop): the readouts through a
-- fall into Crystal Falls, the record line, NEW! on a first find, the card's luck and income.
-- Round 27 (G31, 2026-12-05): the sky event the throw was rolled under (drop.event) as DropHud's tag under the luck card
-- and as the catch card's badge. Run in Studio 2026-12-05 (desktop, Golden Hour forced): the GOLDEN x4 tag through a
-- fall into Blossom Valley. Not run: the badge (it needs a catch with the event's mutation), Lucky Hour at once.
-- The stop camera's tilt (Max, 2026-12-05: "Yes, camera then fix"): ending A's stop pose swings down round the animal's
-- middle by GameConfig.Drop.camera.landTilt degrees (15). Run in Studio 2026-12-05 (desktop, play solo, a stop in Glow
-- Circuit): the view turns from 15 degrees down to level, the dirt drops from about 64% of the frame to about 48%, the
-- animal stays in the middle above the catch card, and the show ends cleanly. Above about 20 the camera meets its
-- 1.5-stud floor, so more adds little. Not run: a phone, a giant animal, a stop under a crust.
-- The stop camera's side step (a trial, Max 2026-12-05: "Yes, try both"): after the floor clamp the pose moves
-- GameConfig.Drop.camera.landSide studs (5) to world +X, the camera's left, still on the animal. Run in Studio 2026-12-05
-- (desktop, play solo, a stop in Crystal Falls I with Drop.reach.intoStuds 20): the crystal castle shows beside the animal
-- instead of behind it, and the catch card and HUD still read. Not run: a phone, a giant animal.
-- The stop's cracks as images (Max, 2026-12-05: "make a decal/image instead ... different ones ... use the ones that
-- are already uploaded"): one crack image from GameConfig.Drop.cracks.images at a random turn and size, never the same
-- twice running, spreading out in 0.14 s, tinted a dark shade of the floor, over a dark hole mark. Run in Studio
-- 2026-12-05 (desktop, play solo, two Crystal Falls I stops): dropCrack then craterNetwork, the spread plays, no errors;
-- the five new images (art/vfx/cracks/ground/) were shown at the same stop as EditableImages and all read. Not run:
-- ending B (the dive's own floor), reduced motion, a phone.
-- The dig moment (Max, 2026-12-05: "when the players press dig that animation plays then the shovel begins digging",
-- "Yes on every dig", "Keep the flash but add a setting for the people that have Epilepsy"): Dig() plays the dig clip
-- with the animation chat's DigCinematic from the bar's press; Play waits for the clip's hit (+ holdAfterHit, 0.95 s in
-- all), then the cinematic hands back the windup's view and the throw starts. The flash follows the FlashingEffects
-- setting (SettingsService); reduced motion skips it; GameConfig.Drop.cinematic. In Studio, until ShovelDig is uploaded,
-- the KeyframeSequence in ServerStorage plays as a stand-in.
-- The floor break (Max, 2026-12-07: "the WHOLE digging floor 'breaks' when the players presses dig"; GameConfig.Drop
-- .floorBreak): at the dig clip's hit the resting floor and your own floor are hidden for you (their collision stays)
-- and FloorBreak (the VFX chat's, else FloorBreakStandIn) cracks, heaves and drops a copy of the whole floor on the
-- throw's beats; crust 1 is not drawn; the floor heals as the animal ends its ride up. Run in Studio 2026-12-07 (desktop,
-- play solo, the stand-in: a dig into Blossom Valley and one skipped mid-fall; no errors, the floor whole after). Not
-- run: a phone, two players, a server reply later than the clip's hand-off, the switch off.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("LihFolk")
local GameShared = ReplicatedStorage:WaitForChild("Game")
local Odds = require(Shared:WaitForChild("Odds")) :: any
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local DropMath = require(GameShared:WaitForChild("Pure"):WaitForChild("DropMath"))
local LevelMath = require(GameShared:WaitForChild("Pure"):WaitForChild("LevelMath"))
local RollMath = require(GameShared:WaitForChild("Pure"):WaitForChild("RollMath"))
local PitGeometry = require(GameShared:WaitForChild("PitGeometry"))
local FloorLooks = require(GameShared:WaitForChild("FloorLooks"))
local GroundFill = require(GameShared:WaitForChild("GroundFill"))
local VfxTextures = require(GameShared:WaitForChild("VfxTextures")) :: any
local World = require(script.Parent.World)
local Ui = require(script.Parent.Ui)
local Sfx = require(script.Parent.Sfx)
local FxKit = require(script.Parent.FxKit)
local AnimalModels = require(script.Parent.AnimalModels)
local AnimalReveal = require(script.Parent.AnimalReveal)
local HudController = require(script.Parent.HudController)
local SkyController = require(script.Parent.SkyController)
local DigCinematic = require(script.Parent.DigCinematic) :: any
local FloorController = require(script.Parent.FloorController)
local Gui = script.Parent.Parent:WaitForChild("Gui")

local DropController = {}

local D = GameConfig.Drop
local LV = GameConfig.Levels -- three levels per biome (Max, 2026-12-02)
local CAM = D.camera
local DEB = D.debris
local LOOKS = GameConfig.FloorLooks
local SKIP_ACTION = "ShovelDropSkip"
local SKIP_INPUTS = {
	Enum.KeyCode.Space, Enum.KeyCode.Return, Enum.KeyCode.E, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonX,
	Enum.KeyCode.ButtonY, Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch,
}
local UP = Vector3.yAxis
local MAX_PITCH = math.rad(84)
local FOLLOW_IN = 0.45 -- seconds the camera takes from the throw's view to above the falling shovel
local LAND_FLOOR = 1.5 -- studs: the lowest the stop camera goes over the ground (GameConfig.Drop.camera.landTilt)
local WINDUP_STEP = "ShovelDropWindup"
local WINDUP_HIDDEN = { "Hud", "Smash" } -- at the bar (the Dive gui stays: its button presses the bar on phones)
-- S3: the styled HUD (HudScreen: HudStyled, its top row and the toasts) hides with the greybox during the show; at the
-- bar it stays, compact (its DIG presses the bar on phones)
-- HudStyledTopRow is not in the list: it follows HudStyled's Enabled (HudScreen). Listed, it was already off when
-- hideGuis saved its state, so after some throws phones lost the gear, the gift, the depth gauge and the sky pill.
local SHOW_HIDDEN = { "Hud", "Dive", "Smash", "ThrowStandIns", "MyAnimalsStandIn", "HudStyled", "Toasts" } -- during the show

local player = Players.LocalPlayer
local busy = false
local stopCinematic: (run: any) -> () -- the dig moment (below)
local prepareDig: (run: any, biome: number?) -> ()
local prepareFloorBreak: (run: any) -> () -- the floor break (below)
local startFloorBreak: (run: any) -> ()
local endFloorBreak: (run: any, heal: number?) -> ()
local banner: any = nil
local hud: any = nil
local styled: any = nil -- the GUI chat's DropHud (GameConfig.Drop.hud "styled"); nil: the greybox readouts
local styledGui: ScreenGui? = nil
local Device: any = nil
local MPS = GameConfig.Depth.metresPerStud
local stage: any = nil -- the wind-up at the bar, adopted by Play

-- S4: stands the caught animal with its lowest part at `feet`, turned by `rotation` (about the vertical only): a stud
-- Model by its pivot, raised by its FeetLift (AnimalModels.build), the old part or a cube by its centre.
local function standAt(target: Instance, feet: Vector3, rotation: CFrame)
	if target:IsA("Model") then
		local lift = target:GetAttribute("FeetLift")
		target:PivotTo(CFrame.new(feet + Vector3.new(0, if type(lift) == "number" then lift * target:GetScale() else 0, 0)) * rotation)
	elseif target:IsA("BasePart") then
		target.CFrame = CFrame.new(feet + Vector3.new(0, target.Size.Y / 2, 0)) * rotation
	end
end

local function rgb(c: { number }): Color3
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function smooth(a: number): number
	local x = math.clamp(a, 0, 1)
	return x * x * (3 - 2 * x)
end

local function metres(studs: number): string
	return string.format("%d m", math.floor(math.max(studs, 0) * GameConfig.Depth.metresPerStud + 0.5))
end

local function metresExact(studs: number): string
	return string.format("%.1f m", math.max(studs, 0) * GameConfig.Depth.metresPerStud)
end

---------------------------------------------------------------------------------------------------------------------
-- The reveal camera's path and level frame (BiomeRevealPlayer, art/world/gen; ported as they are)
---------------------------------------------------------------------------------------------------------------------

local function yawPitch(look: Vector3): (number, number)
	return math.atan2(look.X, look.Z), math.asin(math.clamp(look.Y, -1, 1))
end

local function direction(yaw: number, pitch: number): Vector3
	local c = math.cos(pitch)
	return Vector3.new(c * math.sin(yaw), math.sin(pitch), c * math.cos(yaw))
end

local function turn(a: number, b: number): number
	return (b - a + math.pi) % (2 * math.pi) - math.pi
end

-- A cubic Bezier from p0 to p3 whose inner points are on the pit's axis: in toward the axis, along it, out.
local function path(p0: Vector3, p3: Vector3, axis: Vector3, t: number): Vector3
	local p1 = Vector3.new(axis.X, p0.Y, axis.Z)
	local p2 = Vector3.new(axis.X, p3.Y, axis.Z)
	local u = 1 - t
	return p0 * (u * u * u) + p1 * (3 * u * u * t) + p2 * (3 * u * t * t) + p3 * (t * t * t)
end

-- From one camera frame to another along the path, yaw and pitch eased apart (no roll).
local function blend(from: CFrame, to: CFrame, axis: Vector3, e: number): CFrame
	local position = path(from.Position, to.Position, axis, e)
	local y0, p0 = yawPitch(from.LookVector)
	local y1, p1 = yawPitch(to.LookVector)
	return CFrame.lookAt(position, position + direction(y0 + turn(y0, y1) * e, p0 + (p1 - p0) * e))
end

-- A level frame at `position` looking at `target`, never steeper than MAX_PITCH (straight down has no yaw).
local function lookAt(position: Vector3, target: Vector3, yawIfDown: number): CFrame
	local d = target - position
	local flat = Vector3.new(d.X, 0, d.Z)
	local yaw = if flat.Magnitude > 0.05 then math.atan2(flat.X, flat.Z) else yawIfDown
	local pitch = math.clamp(math.atan2(d.Y, math.max(flat.Magnitude, 1e-3)), -MAX_PITCH, MAX_PITCH)
	return CFrame.lookAt(position, position + direction(yaw, pitch))
end

---------------------------------------------------------------------------------------------------------------------
-- Building: parts, crusts, the landing floor, cracks, the shovel
---------------------------------------------------------------------------------------------------------------------

type Run = { [string]: any }

local function newRun(): Run
	local folder = Instance.new("Folder")
	folder.Name = "ShovelDropLocal"
	folder.Parent = Workspace
	return { folder = folder, parts = 0, peak = 0, bits = {}, pool = {}, crusts = {}, pit = World.pit(), rows = World.rows() }
end

local function part(run: Run, parent: Instance, name: string, size: Vector3, cf: CFrame, colour: Color3, shape: Enum.PartType?, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then
		p.Shape = shape
	end
	p.Size = size
	p.CFrame = cf
	p.Color = colour
	p.Parent = parent
	run.parts += 1
	return p
end

local function dir(angle: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.sin(a), 0, -math.cos(a))
end

local function tangent(angle: number): Vector3
	local a = math.rad(angle)
	return Vector3.new(math.cos(a), 0, math.sin(a))
end

local function biomeColour(run: Run, index: number): Color3
	local row = run.rows[math.clamp(index, 1, #run.rows)]
	return if row then rgb(row.color) else Color3.fromRGB(128, 128, 128)
end

-- Flat stones on a top surface in the soil's stone look (FloorLooks.soil), the same layout for a seed every time.
local function stones(run: Run, model: Model, yTop: number, count: number, seed: number, soil: FloorLooks.Soil): { Part }
	local S = LOOKS.stones
	local pit = run.pit
	local rng = Random.new(seed)
	local reach = pit.apothem - S.margin
	local out = {}
	for i = 1, count do
		local angle = rng:NextNumber(0, math.pi * 2)
		local r = math.sqrt(rng:NextNumber()) * reach
		local size = S.sizes[rng:NextInteger(1, #S.sizes)]
		local at = Vector3.new(pit.centre.X + math.cos(angle) * r, yTop + S.lift / 2, pit.centre.Z + math.sin(angle) * r)
		local p = part(run, model, `Stone{i}`, Vector3.new(size, S.lift, size), CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, math.pi / 2), 0),
			soil.stoneColors[rng:NextInteger(1, #soil.stoneColors)], nil, soil.stoneMaterial)
		p:SetAttribute("R", r)
		table.insert(out, p)
	end
	return out
end

-- A crust before the shovel reaches it: one disc over the whole pit (a circle through the 24-sided wall's corners: it
-- reaches into the wall by at most 0.3 studs between them) in the soil of the biome above (FloorLooks.soil), and stones.
local function buildCrust(run: Run, crust: DropMath.Crust): Run
	local pit = run.pit
	local yTop, yBottom = World.y(crust.top), World.y(crust.bottom)
	local thickness = yTop - yBottom
	local model = Instance.new("Model")
	model.Name = `Crust{crust.index}`
	local soil = FloorLooks.soil(crust.index - 1, biomeColour(run, crust.index - 1))
	local colour = soil.color
	local radius = pit.apothem / math.cos(math.pi / pit.sides)
	local body = part(run, model, "Body", Vector3.new(thickness, radius * 2, radius * 2),
		CFrame.new(pit.centre.X, yTop - thickness / 2, pit.centre.Z) * CFrame.Angles(0, 0, math.rad(90)), colour, Enum.PartType.Cylinder, soil.material)
	FloorLooks.dress(body, soil)
	local list = stones(run, model, yTop, D.crust.stones, 100 + crust.index, soil)
	model.Parent = run.folder
	return { crust = crust, model = model, body = body, stones = list, yTop = yTop, yBottom = yBottom, colour = colour, soil = soil, broken = false }
end

-- The shovel breaks through: the disc goes, and a ring of 24 boxes (each as wide as a side of the pit, from the hole
-- out to the wall: together they cover exactly the pit outside a 24-sided hole) takes its place, with the shaft's wall
-- in bands from dark brown at the bottom to light brown at the top, and broken pieces round the hole.
local function breakCrust(run: Run, c: Run)
	if c.broken then
		return
	end
	c.broken = true
	local pit = run.pit
	local r = D.crust.holeApothem
	local A = pit.apothem
	local thickness = c.yTop - c.yBottom
	c.body:Destroy()
	run.parts -= 1
	for _, stone in c.stones do
		if (stone:GetAttribute("R") :: number) < r + 2 then
			stone.Parent = nil
		end
	end
	local ring = Instance.new("Model")
	ring.Name = "Holed"
	local width = 2 * A * math.tan(math.pi / pit.sides) + 0.1
	for i = 0, pit.sides - 1 do
		local angle = i * 360 / pit.sides
		local middle = pit.centre + dir(angle) * ((A + r) / 2)
		local side = part(run, ring, `Side{i}`, Vector3.new(width, thickness, A - r),
			CFrame.fromMatrix(Vector3.new(middle.X, c.yTop - thickness / 2, middle.Z), tangent(angle), UP), c.colour, nil, c.soil.material)
		FloorLooks.dress(side, c.soil)
	end
	local bands = D.crust.liningBands
	local inner = r * 0.9 - 0.3
	local shaft: PitGeometry.Pit = { centre = pit.centre, apothem = inner, sides = 12 }
	local dark, mid, light = c.soil.shade.dark, c.soil.shade.mid, c.soil.shade.light
	local step = thickness / bands
	for b = 1, bands do
		local t = if bands > 1 then (b - 1) / (bands - 1) else 1
		local colour = if t < 0.5 then dark:Lerp(mid, t * 2) else mid:Lerp(light, (t - 0.5) * 2)
		local boxes = PitGeometry.wallRing(ring, shaft, `Lining{b}`, inner, c.yBottom + (b - 1) * step, step, 0.3, { color = colour, material = c.soil.material })
		for _, box in boxes do
			FloorLooks.dress(box, c.soil, pit.centre) -- the lining's face toward the shaft
		end
		run.parts += #boxes
	end
	local rng = Random.new(200 + c.crust.index)
	for i = 1, D.crust.chunks do
		local angle = (i / D.crust.chunks) * math.pi * 2 + rng:NextNumber(-0.3, 0.3)
		local at = pit.centre + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (r + rng:NextNumber(0.4, 2.2))
		local s = rng:NextNumber(0.7, 1.6)
		local chunk = part(run, ring, `Chunk{i}`, Vector3.new(s, s * 0.6, s * 1.2),
			CFrame.new(at.X, c.yTop + s * 0.2, at.Z) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6.28), rng:NextNumber(-0.5, 0.5)),
			if i % 3 == 0 then c.soil.stoneColors[1] else c.colour:Lerp(dark, 0.3), nil, if i % 3 == 0 then c.soil.stoneMaterial else c.soil.material)
		if i % 3 ~= 0 then
			FloorLooks.dress(chunk, c.soil)
		end
	end
	ring.Parent = c.model
end

-- The floor the shovel lands on: ending B's floor look (the cut to your own floor is seamless), else the ground.
local function buildLanding(run: Run, depth: number, look: string?)
	local y = World.y(depth)
	local colour = biomeColour(run, run.landIndex)
	-- the ground out to the biome's walls round the floor (Shared/GroundFill), as round your own floor
	local function ground(top: Color3, material: Enum.Material?, soil: FloorLooks.Soil?)
		if GroundFill.enabled() and look ~= "V3" then
			local fill = GroundFill.build(run.folder, run.pit, Workspace:FindFirstChild("World"), y, top, material)
			run.parts += GameConfig.GroundFill.rays
			if soil then
				for _, box in fill.boxes do
					FloorLooks.dress(box, soil)
				end
			end
		end
	end
	if run.ending == "B" and look then
		local model = FloorLooks.build(run.folder, run.pit, look, y, colour)
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.CanCollide = false
				d.CanQuery = false
				run.parts += 1
			end
		end
		local disc = model:FindFirstChild("Disc", true)
		run.floorColour = if disc and disc:IsA("BasePart") then disc.Color else FloorLooks.ground(colour) -- the cracks' tint
		ground(run.floorColour)
		return
	end
	-- the biome's soil (FloorLooks.soil): its own textured material and colours, or the ground look
	local soil = FloorLooks.soil(run.landIndex or 1, colour)
	run.floorColour = soil.color
	local model = Instance.new("Model")
	model.Name = "Landing"
	local pit = run.pit
	local radius = pit.apothem / math.cos(math.pi / pit.sides)
	local body = part(run, model, "Body", Vector3.new(4, radius * 2, radius * 2), CFrame.new(pit.centre.X, y - 2, pit.centre.Z) * CFrame.Angles(0, 0, math.rad(90)),
		soil.color, Enum.PartType.Cylinder, soil.material)
	FloorLooks.dress(body, soil)
	stones(run, model, y, LOOKS.stones.count, LOOKS.stones.seed, soil)
	model.Parent = run.folder
	ground(soil.color, soil.material, soil)
end

-- Cracked ground where the shovel stops (Max, 2026-12-05: an image instead of the dark bars, and not the same one every
-- time): one crack image from GameConfig.Drop.cracks.images, flat on the floor at a random turn and size, tinted a dark
-- shade of the floor, spreading out from the shovel; and a darker hole mark under the shovel. Each is a Decal on the
-- top of an invisible flat part. `spread` false puts them down at full size (a skip, reduced motion).
local lastCrack: string? = nil
local function cracks(run: Run, at: Vector3, spread: boolean)
	local C = D.cracks
	local model = Instance.new("Model")
	model.Name = "Cracks"
	local rng = Random.new()
	local floor: Color3 = run.floorColour or FloorLooks.ground(biomeColour(run, run.landIndex or 1))
	local black = Color3.new(0, 0, 0)
	local grows = {}
	local function mark(name: string, image: string, size: number, lift: number, tint: Color3, transparency: number)
		local cf = CFrame.new(at + UP * lift) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		local p = part(run, model, name, Vector3.new(size, 0.05, size), cf, tint)
		p.Transparency = 1
		local decal = Instance.new("Decal")
		decal.Face = Enum.NormalId.Top
		decal.Texture = image
		decal.Color3 = tint
		decal.Transparency = transparency
		decal.Parent = p
		if spread and C.grow > 0 then
			p.Size = Vector3.new(size * C.growFrom, 0.05, size * C.growFrom)
			table.insert(grows, { p = p, size = Vector3.new(size, 0.05, size) })
		end
	end
	-- the crack: any listed image with an id, never the one the last stop showed (unless it is the only one)
	local pool = {}
	for name in C.images do
		if VfxTextures[name] and name ~= lastCrack then
			table.insert(pool, name)
		end
	end
	table.sort(pool) -- the map's order is not fixed; the pick should only depend on the Random
	if #pool == 0 and lastCrack and VfxTextures[lastCrack] then
		pool = { lastCrack }
	end
	if #pool > 0 then
		local name = pool[rng:NextInteger(1, #pool)]
		lastCrack = name
		model:SetAttribute("Image", name)
		local size = rng:NextNumber(C.size[1], C.size[2]) * C.images[name]
		mark("Crack", VfxTextures[name].id, size, 0.05, floor:Lerp(black, C.darken), C.transparency)
	end
	local hole = C.craterImage and VfxTextures[C.craterImage]
	if C.crater > 0 and hole then
		mark("Crater", hole.id, C.crater * 2, 0.06, floor:Lerp(black, C.craterDarken), C.transparency)
	end
	model.Parent = run.folder
	for _, g in grows do
		TweenService:Create(g.p, TweenInfo.new(C.grow, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = g.size }):Play()
	end
end

-- The rotation that turns `from` onto `to` (unit vectors).
local function align(from: Vector3, to: Vector3): CFrame
	local axis = from:Cross(to)
	local d = math.clamp(from:Dot(to), -1, 1)
	if axis.Magnitude < 1e-6 then
		return if d > 0 then CFrame.identity else CFrame.fromAxisAngle(Vector3.xAxis, math.pi)
	end
	return CFrame.fromAxisAngle(axis.Unit, math.acos(d))
end

-- The thrown shovel: a copy of the one in your hand (that one is hidden meanwhile), or a greybox one, scaled up.
local function buildShovel(run: Run)
	local character = player.Character
	local held = character and character:FindFirstChild("Shovel")
	local model: Model
	local start: Vector3
	if held and held:IsA("Model") then
		start = (held:GetBoundingBox()).Position
		model = held:Clone()
		for _, d in model:GetDescendants() do
			if d:IsA("JointInstance") and d.Name == "ShovelGrip" then
				d:Destroy()
			elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light") then
				d:Destroy()
			end
		end
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				run.parts += 1
			end
		end
		run.held = {}
		for _, d in held:GetDescendants() do
			if d:IsA("BasePart") then
				run.held[d] = d.Transparency
				d.Transparency = 1
			end
		end
	else
		local root = character and character:FindFirstChild("HumanoidRootPart")
		start = if root and root:IsA("BasePart") then root.Position + Vector3.new(0, 2, 0) else run.pit.centre + Vector3.new(0, World.restY() + 4, 0)
		model = Instance.new("Model")
		model.Name = "Shovel"
		part(run, model, "Handle", Vector3.new(0.45, 5, 0.45), CFrame.new(0, 1.2, 0), Color3.fromRGB(150, 104, 62))
		part(run, model, "Blade", Vector3.new(2.2, 2.4, 0.3), CFrame.new(0, -2.4, 0), Color3.fromRGB(170, 176, 186))
		model.WorldPivot = CFrame.new()
	end
	model.Name = "ThrownShovel"
	model.Parent = run.folder
	-- its length along the longest side of its box, and which end is the blade (the end away from the grip)
	local box, size = model:GetBoundingBox()
	local axes = { box.RightVector * size.X, box.UpVector * size.Y, box.LookVector * size.Z }
	local long = axes[1]
	for _, a in axes do
		if a.Magnitude > long.Magnitude then
			long = a
		end
	end
	local body = model.PrimaryPart
	local grip = body and body:FindFirstChild("Grip")
	local gripAt = if grip and grip:IsA("Attachment") then grip.WorldPosition else box.Position + long / 2
	local blade = long.Unit
	if (box.Position - gripAt):Dot(blade) < 0 then
		blade = -blade
	end
	if long.Magnitude > 0.1 then
		model:ScaleTo(model:GetScale() * D.shovelLength / long.Magnitude)
		box = model:GetBoundingBox()
	end
	local pivot = model:GetPivot()
	run.shovel = {
		model = model,
		length = D.shovelLength,
		centre = pivot:PointToObjectSpace(box.Position),
		down = align(pivot:VectorToObjectSpace(blade), -UP),
		start = start,
	}
end

-- Blade down, its tip at `tip`, turned `spin` about the vertical, with an extra `tilt`.
local function poseShovel(run: Run, tip: Vector3, spin: number, tilt: CFrame?)
	local s = run.shovel
	local centre = tip + UP * (s.length / 2)
	s.model:PivotTo(CFrame.new(centre) * CFrame.Angles(0, spin, 0) * (tilt or CFrame.identity) * s.down * CFrame.new(-s.centre))
end

-- At the bar: the big shovel held up in your right hand, blade up and leaning back over the shoulder.
local function poseInHand(run: Run, character: Model, root: BasePart)
	local s = run.shovel
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	local at = if hand and hand:IsA("BasePart") then hand.Position else root.Position + root.CFrame.RightVector * 1.5
	local centre = at + UP * (s.length * 0.3) - root.CFrame.LookVector * 0.4
	s.start = centre - UP * (s.length / 2)
	s.model:PivotTo(CFrame.new(centre) * root.CFrame.Rotation * CFrame.Angles(math.rad(-22), 0, math.rad(-14)) * CFrame.Angles(math.pi, 0, 0) * s.down * CFrame.new(-s.centre))
end

---------------------------------------------------------------------------------------------------------------------
-- Debris: pieces flung by the shovel, moved from the show's clock (so a frozen frame is whole). Dirt, plus the biome's
-- own material (GameConfig.Drop.debris.byBiome): the debris says where you are.
---------------------------------------------------------------------------------------------------------------------

local function spawnBit(run: Run, born: number, p0: Vector3, v0: Vector3, size: number, colour: Color3, kind: string, life: number, rng: Random)
	if #run.bits >= DEB.maxLive then
		local old = table.remove(run.bits, 1)
		old.part.Parent = nil
		table.insert(run.pool, old.part)
	end
	local p = table.remove(run.pool)
	if not p then
		p = part(run, run.folder, "Bit", Vector3.one, CFrame.new(), colour)
	end
	local bit = p :: Part
	bit.Shape = if kind == "foam" then Enum.PartType.Ball else Enum.PartType.Block -- pooled bits change kind
	bit.Size = if kind == "petal" then Vector3.new(size, 0.12, size * 0.7)
		elseif kind == "shard" then Vector3.new(size * 0.3, size * 1.5, size * 0.3)
		elseif kind == "chip" then Vector3.new(size, 0.16, size)
		elseif kind == "soap" then Vector3.new(size, size * 0.45, size * 0.7)
		elseif kind == "foam" then Vector3.one * size * 0.8
		else Vector3.new(size, size * rng:NextNumber(0.5, 0.9), size * rng:NextNumber(0.7, 1.2))
	bit.Color = colour
	bit.Parent = run.folder
	table.insert(run.bits, {
		part = bit, born = born, p0 = p0, v0 = v0, life = life,
		spin = Vector3.new(rng:NextNumber(-9, 9), rng:NextNumber(-9, 9), rng:NextNumber(-9, 9)),
	})
end

-- One piece's colour and kind: the biome's material for `biomeShare` of them, else dirt and stone.
local function bitLook(run: Run, rng: Random, biome: number?): (Color3, string)
	local own = biome and DEB.byBiome[biome]
	if own and rng:NextNumber() < DEB.biomeShare then
		if own.mix then
			-- several kinds by weight (biome 5: soap, bath-bomb crumbs, foam)
			local total = 0
			for _, m in own.mix do
				total += m.weight
			end
			local x = rng:NextNumber() * total
			for _, m in own.mix do
				x -= m.weight
				if x <= 0 then
					return rgb(m.colors[rng:NextInteger(1, #m.colors)]), m.kind
				end
			end
		else
			return rgb(own.colors[rng:NextInteger(1, #own.colors)]), own.kind
		end
	end
	local soil = FloorLooks.soil(biome or 1, biomeColour(run, biome or 1))
	local roll = rng:NextNumber()
	if roll < 0.3 then
		return soil.stoneColors[rng:NextInteger(1, #soil.stoneColors)], "crumb"
	elseif roll < 0.7 then
		return soil.color, "crumb"
	end
	return if roll < 0.85 then soil.shade.mid else soil.shade.dark, "crumb"
end

-- `count` pieces from `at`: outward at `out` studs/s, upward at `up` (negative: down), within a spread.
local function burst(run: Run, born: number, at: Vector3, count: number, seed: number, out: { number }, up: { number }, life: number, biome: number?)
	local rng = Random.new(seed)
	for _ = 1, count do
		local a = rng:NextNumber(0, math.pi * 2)
		local flat = Vector3.new(math.cos(a), 0, math.sin(a))
		local v0 = flat * rng:NextNumber(out[1], out[2]) + UP * rng:NextNumber(up[1], up[2])
		local size = rng:NextNumber(DEB.sizes[1], DEB.sizes[2])
		local colour, kind = bitLook(run, rng, biome)
		spawnBit(run, born, at + flat * rng:NextNumber(0.3, 1.5), v0, size, colour, kind, life * rng:NextNumber(0.7, 1), rng)
	end
end

local function moveBits(run: Run, t: number)
	for i = #run.bits, 1, -1 do
		local b = run.bits[i]
		local age = t - b.born
		if age < 0 or age > b.life then
			b.part.Parent = nil
			table.insert(run.pool, b.part)
			table.remove(run.bits, i)
		else
			local p = b.p0 + b.v0 * age - UP * (0.5 * DEB.gravity * age * age)
			b.part.CFrame = CFrame.new(p) * CFrame.Angles(b.spin.X * age, b.spin.Y * age, b.spin.Z * age)
		end
	end
end

---------------------------------------------------------------------------------------------------------------------
-- The readouts (greybox) and the banner
---------------------------------------------------------------------------------------------------------------------

local function buildHud()
	local h: any = {}
	local gui = Ui.screen("ShovelDrop", 7)
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.Enabled = false
	h.gui = gui
	-- lines tied to the world (the depth through the shovel, the record): the whole viewport, so a viewport point maps 1:1
	local lines = Ui.screen("ShovelDropLines", 6)
	lines.ScreenInsets = Enum.ScreenInsets.None
	lines.Enabled = false
	h.lines = lines
	local ink = Color3.fromRGB(20, 30, 45)

	-- the biome's name, and how far through it the shovel is
	local top = Ui.make("Frame", { Name = "Biome", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.015), Size = UDim2.fromScale(0.32, 0.105), BackgroundTransparency = 1 }, gui)
	h.biome = Ui.label({ Name = "Name", Size = UDim2.fromScale(1, 0.62), Text = "" }, top)
	-- one part per level (I, II, III), each filling as the shovel passes it
	h.segs, h.segScales = {}, {}
	local width = 0.8 / LV.count
	for i = 1, LV.count do
		local back = Ui.make("Frame", { Name = `Level{i}`, Position = UDim2.fromScale(0.1 + (i - 1) * width + 0.005, 0.7), Size = UDim2.fromScale(width - 0.01, 0.22), BackgroundColor3 = ink, BorderSizePixel = 0 }, top)
		Ui.corner(back, 0.5)
		Ui.outline(back, 2)
		h.segScales[i] = Ui.make("UIScale", { Scale = 1 }, back)
		h.segs[i] = Ui.make("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 205, 90), BorderSizePixel = 0 }, back)
		Ui.corner(h.segs[i], 0.5)
	end

	-- the corner card: luck and the rarest tier this biome can give
	local card = Ui.make("Frame", { Name = "LuckCard", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(0.985, 0.02), Size = UDim2.fromScale(0.19, 0.19), BackgroundColor3 = ink, BackgroundTransparency = 0.15 }, gui)
	Ui.corner(card, 0.15)
	Ui.outline(card, 3)
	h.cardScale = Ui.make("UIScale", { Scale = 1 }, card)
	h.cardBiome = Ui.label({ Name = "Biome", Position = UDim2.fromScale(0.06, 0.04), Size = UDim2.fromScale(0.88, 0.2), Text = "", TextColor3 = Color3.fromRGB(220, 220, 230) }, card)
	h.luck = Ui.label({ Name = "Luck", Position = UDim2.fromScale(0.06, 0.25), Size = UDim2.fromScale(0.88, 0.42), Text = "x1 LUCK", TextColor3 = Color3.fromRGB(150, 240, 130) }, card)
	h.tier = Ui.label({ Name = "Tier", Position = UDim2.fromScale(0.06, 0.7), Size = UDim2.fromScale(0.88, 0.24), Text = "" }, card)

	-- the depth bar on the right edge, a tick and a name per biome
	local bar = Ui.make("Frame", { Name = "DepthBar", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(0.975, 0.6), Size = UDim2.fromScale(0.016, 0.5), BackgroundColor3 = Color3.fromRGB(30, 24, 22), BorderSizePixel = 0 }, gui)
	Ui.corner(bar, 0.5)
	Ui.outline(bar, 2)
	h.fill = Ui.make("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.fromRGB(196, 140, 84), BorderSizePixel = 0 }, bar)
	Ui.corner(h.fill, 0.5)
	h.marker = Ui.make("Frame", { Name = "Shovel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(2.4, 0, 0, 10), BackgroundColor3 = Color3.fromRGB(255, 205, 90), BorderSizePixel = 0, ZIndex = 3 }, bar)
	Ui.outline(h.marker, 2)
	h.bar = bar
	h.ticks = {}

	h.skip = Ui.button({ Name = "Skip", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(0.94, 0.95), Size = UDim2.fromScale(0.12, 0.07), Text = "SKIP >", BackgroundColor3 = Color3.fromRGB(90, 96, 120), Visible = false }, gui)
	h.record = Ui.label({ Name = "NewRecord", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(0.4, 0.09), Text = "NEW RECORD!", TextColor3 = Color3.fromRGB(255, 220, 90), Visible = false }, gui)
	h.recordScale = Ui.make("UIScale", { Scale = 1 }, h.record)

	-- ending A's card: the name fills in
	local nameCard = Ui.make("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.9), Size = UDim2.fromScale(0.44, 0.17), BackgroundColor3 = ink, BackgroundTransparency = 0.15, Visible = false }, gui)
	Ui.corner(nameCard, 0.15)
	Ui.outline(nameCard, 3)
	h.card = nameCard
	h.name = Ui.label({ Name = "Name", Position = UDim2.fromScale(0.04, 0.08), Size = UDim2.fromScale(0.92, 0.5), Text = "" }, nameCard)
	h.rarity = Ui.label({ Name = "Rarity", Position = UDim2.fromScale(0.04, 0.6), Size = UDim2.fromScale(0.92, 0.3), Text = "" }, nameCard)

	-- the depth line through the shovel, and the record line
	h.depthLine = Ui.make("Frame", { Name = "DepthLine", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.25, BorderSizePixel = 0, Visible = false }, lines)
	h.depthText = Ui.label({ Name = "Depth", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -3), Size = UDim2.new(0, 160, 0, 26), Text = "" }, h.depthLine)
	h.recordLine = Ui.make("Frame", { Name = "RecordLine", AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.fromRGB(255, 205, 90), BorderSizePixel = 0, Visible = false }, lines)
	h.recordText = Ui.label({ Name = "Best", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 0, -3), Size = UDim2.new(0, 170, 0, 24), Text = "", TextColor3 = Color3.fromRGB(255, 220, 120), TextXAlignment = Enum.TextXAlignment.Left }, h.recordLine)
	return h
end

local function setTicks(rows: { any }, maxDepth: number)
	for _, t in hud.ticks do
		t:Destroy()
	end
	table.clear(hud.ticks)
	for _, row in rows do
		if row.from > 0 then
			table.insert(hud.ticks, Ui.make("Frame", { Name = `Tick{row.index}`, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1.6, row.from / maxDepth), Size = UDim2.new(2.2, 0, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2 }, hud.bar))
		end
		table.insert(hud.ticks, Ui.label({ Name = `Name{row.index}`, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(-0.8, 0, (row.from + row.to) / 2 / maxDepth, 0), Size = UDim2.new(7, 0, 0.07, 0), Text = row.name, TextColor3 = rgb(row.color):Lerp(Color3.new(1, 1, 1), 0.5), TextXAlignment = Enum.TextXAlignment.Right }, hud.bar))
	end
end

local function showBanner(index: number, depth: number)
	if not D.banner then
		return
	end
	local row = World.rows()[index]
	if banner then
		local ok = pcall(banner.show, index, false, { depth = metres(depth), name = row and row.name })
		if ok then
			return
		end
	end
	if row then
		HudController.Banner(row.name, rgb(row.color):Lerp(Color3.new(1, 1, 1), 0.4), D.bannerSeconds)
	end
end

-- The rarest tier a biome's dens can give (the card shows a tier, never an animal: the odds shown must be the real ones).
local function rarest(index: number): string?
	local biome = GameConfig.Biomes[index]
	if not biome then
		return nil
	end
	local best, bestRank = nil, 0
	for _, tier in biome.tiers do
		local rank = table.find(GameConfig.RarityOrder, tier.rarity) or 0
		if tier.weight > 0 and rank > bestRank then
			best, bestRank = tier.rarity, rank
		end
	end
	return best
end

local function hideGuis(names: { string }, saved: { [ScreenGui]: boolean })
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	for _, name in names do
		local g = playerGui and playerGui:FindFirstChild(name)
		if g and g:IsA("ScreenGui") and saved[g] == nil then
			saved[g] = g.Enabled
			g.Enabled = false
		end
	end
end

local function restoreGuis(saved: { [ScreenGui]: boolean })
	for g, enabled in saved do
		if g.Parent then
			g.Enabled = enabled
		end
	end
	table.clear(saved)
end

local function restoreCamera(saved: any)
	local camera = Workspace.CurrentCamera
	camera.CameraType = saved.type
	camera.FieldOfView = saved.fov
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		camera.CameraSubject = humanoid
	end
end

local function restoreHeld(run: Run)
	if run.held then
		for p, transparency in run.held do
			if p.Parent then
				p.Transparency = transparency
			end
		end
		run.held = nil
	end
end

---------------------------------------------------------------------------------------------------------------------
-- The bar: the camera in front of you, the shovel big in your hand
---------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------
-- The dig moment (Max, 2026-12-05: "when the players press dig that animation plays then the shovel begins digging";
-- "Yes on every dig"; "Keep the flash but add a setting for the people that have Epilepsy"). On the dig bar's press the
-- dig clip plays on your character with the animation chat's DigCinematic (black bars, camera cuts, the game's guis
-- hidden and put back), while the strike goes to the server. Play waits for the clip's hit plus holdAfterHit, then the
-- cinematic hands back the windup's view, the clip fades out and the throw starts (GameConfig.Drop.cinematic). The
-- windup's camera waits while the cinematic runs. Its white flash follows the player's FlashingEffects setting (the
-- attribute Setting_FlashingEffects, from SettingsService; on until it loads). Reduced motion skips the whole moment.
-- The clip: byBiome[target].clip or clip (an uploaded id); while that is empty, in Studio only, the KeyframeSequence the
-- server copies to ReplicatedStorage.DevClips (from ServerStorage[standIn]), registered for the test; else none (the
-- camera on its own clock).
---------------------------------------------------------------------------------------------------------------------

local CINEMATIC_LONGEST = 4 -- seconds Play waits for the hit at most; then it goes on
local standInIds: { [string]: string } = {} -- the Studio stand-in's temporary ids, by KeyframeSequence name

local function digClip(K: any, biome: number?): (Animation?, number)
	local own = if biome and K.byBiome then K.byBiome[biome] else nil
	local id = (own and own.clip) or K.clip
	local hitAt = (own and own.hitAt) or K.hitAt
	if type(id) ~= "string" or id == "" then
		id = nil
		local folder = RunService:IsStudio() and ReplicatedStorage:FindFirstChild("DevClips")
		local sequence = folder and type(K.standIn) == "string" and folder:FindFirstChild(K.standIn)
		if sequence and sequence:IsA("KeyframeSequence") then
			local cached = standInIds[sequence.Name]
			if not cached then
				local ok, registered = pcall(function()
					return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(sequence)
				end)
				if ok and type(registered) == "string" then
					cached = registered
					standInIds[sequence.Name] = registered
				end
			end
			id = cached
		end
	end
	if not id then
		return nil, hitAt
	end
	local animation = Instance.new("Animation")
	animation.AnimationId = id
	return animation, hitAt
end

-- Loads the dig clip's track for a throw into biome `biome` (not played), so it has loaded by the bar's press: the
-- windup calls it when the bar starts (about 1.6 s before the press); Dig calls it if the windup did not.
function prepareDig(run: any, biome: number?)
	local K = D.cinematic
	run.digPrepared = true
	run.digBiome = biome
	run.digTrack = nil
	local animation, hitAt = digClip(K, biome)
	run.digHitAt = hitAt
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animation or not animator then
		return
	end
	local ok, loaded = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	if ok and loaded then
		loaded.Priority = Enum.AnimationPriority.Action
		loaded.Looped = false
		run.digTrack = loaded
	else
		warn(`[Drop] the dig clip {animation.AnimationId} did not load: {loaded}`)
	end
end

function stopCinematic(run: any)
	local h = run.cinematic
	if h then
		run.cinematic = nil
		if not h.Done then
			h:Stop()
		end
	end
	local track = run.cinematicTrack
	if track then
		run.cinematicTrack = nil
		if track.IsPlaying then
			track:Stop(D.cinematic and D.cinematic.clipFadeOut or 0.25)
		end
	end
end

-- Plays the dig moment for this throw (once per windup), digging into biome `biome` (the throw's target). True when it
-- started.
function DropController.Dig(biome: number?): boolean
	local K = D.cinematic
	local run = stage
	if not K or not K.on or not run or run.dug or busy or GuiService.ReducedMotionEnabled then
		return false
	end
	local character = player.Character
	if not character then
		return false
	end
	run.dug = true
	local speed = K.speed
	if not run.digPrepared or run.digBiome ~= biome then
		prepareDig(run, biome)
	end
	local track: AnimationTrack? = run.digTrack
	local hitAt: number = run.digHitAt or K.hitAt
	run.digTrack = nil
	if track then
		track:Play(0.1, 1, speed)
	end
	local handOff = hitAt + K.holdAfterHit -- clip seconds
	run.handOffClip = handOff
	run.handOffAt = os.clock() + handOff / speed
	run.digAt = os.clock()
	run.cinematicTrack = track
	run.cinematic = DigCinematic.play(character, {
		track = track,
		speed = speed,
		flash = player:GetAttribute("Setting_FlashingEffects") ~= false,
		shake = player:GetAttribute("Setting_CameraShake") ~= false, -- Max: "Yes, both shakes"
	})
	-- the floor break starts at the clip's hit (its time on the track, or on the clock with no track)
	if D.floorBreak and D.floorBreak.on then
		local breakAt = os.clock() + hitAt / speed
		run.breakWatch = RunService.Heartbeat:Connect(function()
			local due = if track and track.IsPlaying and track.Length > 0 then track.TimePosition >= hitAt else os.clock() >= breakAt
			if due then
				if run.breakWatch then
					run.breakWatch:Disconnect()
					run.breakWatch = nil
				end
				startFloorBreak(run)
			end
		end)
	end
	return true
end

-- Waits for this throw's dig moment to reach its hand-off (Play, before it takes the camera), then ends it.
local function awaitCinematic(run: any)
	if run.handOffAt then
		local limit = os.clock() + CINEMATIC_LONGEST
		while os.clock() < limit do
			local h = run.cinematic
			local track = run.cinematicTrack
			if h and h.Done then
				break
			end
			if track and track.IsPlaying and track.Length > 0 then
				if track.TimePosition >= run.handOffClip then
					break
				end
			elseif os.clock() >= run.handOffAt then
				break
			end
			RunService.Heartbeat:Wait()
		end
		run.handOffAt = nil
		run.waited = os.clock() - (run.digAt or os.clock())
	end
	stopCinematic(run)
end

function DropController.Windup(on: boolean, biome: number?)
	if not on then
		local s = stage
		if s then
			stopCinematic(s) -- before the camera goes back: the cinematic puts back the windup's view first
			endFloorBreak(s) -- the throw was dropped: the floor is back at once
			stage = nil
			RunService:UnbindFromRenderStep(WINDUP_STEP)
			restoreHeld(s)
			restoreCamera(s.saved)
			restoreGuis(s.guiSaved)
			s.folder:Destroy()
		end
		return
	end
	if stage or busy then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not root or not root:IsA("BasePart") then
		return
	end
	local camera = Workspace.CurrentCamera
	local run = newRun()
	run.saved = { type = camera.CameraType, fov = camera.FieldOfView, cframe = camera.CFrame }
	run.guiSaved = {}
	hideGuis(WINDUP_HIDDEN, run.guiSaved)
	-- face the pit's middle from at least 8 studs out (the shovel goes down the middle)
	local pit = run.pit
	local flat = Vector3.new(root.Position.X - pit.centre.X, 0, root.Position.Z - pit.centre.Z)
	if flat.Magnitude < 8 then
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		local away = if flat.Magnitude > 0.1 then flat.Unit elseif look.Magnitude > 0.1 then -look.Unit else Vector3.new(0, 0, -1)
		flat = away * 8
	end
	local at = Vector3.new(pit.centre.X + flat.X, root.Position.Y, pit.centre.Z + flat.Z)
	character:PivotTo(CFrame.lookAt(at, Vector3.new(pit.centre.X, at.Y, pit.centre.Z)))
	buildShovel(run)
	if D.cinematic and D.cinematic.on and not GuiService.ReducedMotionEnabled then
		prepareDig(run, biome) -- the dig clip loads while the bar charges
		prepareFloorBreak(run) -- and the floor break's copy of the floor is built, hidden
	end
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = CAM.fieldOfView
	local W = CAM.windup
	RunService:BindToRenderStep(WINDUP_STEP, Enum.RenderPriority.Camera.Value + 1, function()
		local r = character:FindFirstChild("HumanoidRootPart")
		if not r or not r:IsA("BasePart") then
			return
		end
		local cf = r.CFrame
		if not run.cinematic then -- the dig cinematic drives the camera while it runs (DropController.Dig)
			local position = cf.Position + cf.LookVector * W.distance + cf.RightVector * W.side + UP * W.height
			camera.CFrame = CFrame.lookAt(position, cf.Position + UP * 1.2 + cf.RightVector * 0.8)
		end
		poseInHand(run, character, r)
	end)
	stage = run
end

---------------------------------------------------------------------------------------------------------------------
-- The show
---------------------------------------------------------------------------------------------------------------------

local function restFloorParts(): { BasePart }
	local out = {}
	local gameWorld = Workspace:FindFirstChild("GameWorld")
	local rest = gameWorld and gameWorld:FindFirstChild("RestFloor")
	if rest then
		for _, d in rest:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(out, d)
			end
		end
	end
	return out
end

-- The floor break's effect: the VFX chat's Controllers/FloorBreak when it is in the game, else the plain stand-in.
local floorBreakModule: any = nil
local function floorBreakEffect(): any
	if floorBreakModule == nil then
		local source = script.Parent:FindFirstChild("FloorBreak") or script.Parent:FindFirstChild("FloorBreakStandIn")
		local ok, loaded = pcall(function()
			return require(source :: ModuleScript)
		end)
		floorBreakModule = if ok and loaded then loaded else false
		if not ok then
			warn(`[Drop] the floor break did not load: {loaded}`)
		end
	end
	return if floorBreakModule then floorBreakModule else nil
end

-- The floor break (GameConfig.Drop.floorBreak). The effect's tables: spec (where) and opts (when and how), built in the
-- wind-up (Prepare draws the floor's copy hidden there, so the hit has no hitch); the blade's point, the feet and the
-- floor under it are set in them in place before Start, as the effect reads them then (floorY when its plates fall).
local function aimFloorBreak(run: any)
	local spec, opts = run.breakSpec, run.breakOpts
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not spec or not root or not root:IsA("BasePart") then
		return
	end
	local restY = spec.centre.Y
	-- the blade's point: the held shovel's lowest part, on the floor (else a step in front of you)
	local origin = root.Position + root.CFrame.LookVector * 3
	local held = character and character:FindFirstChild("Shovel")
	if held then
		local lowest = math.huge
		for _, d in held:GetDescendants() do
			if d:IsA("BasePart") and d.Position.Y < lowest then
				lowest = d.Position.Y
				origin = d.Position
			end
		end
	end
	spec.origin = Vector3.new(origin.X, restY, origin.Z)
	-- a plate stays under every character in the pit, the digger's first
	local feet = { Vector3.new(root.Position.X, restY, root.Position.Z) }
	for _, other in Players:GetPlayers() do
		local r = other ~= player and other.Character and other.Character:FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			local flat = Vector3.new(r.Position.X - spec.centre.X, 0, r.Position.Z - spec.centre.Z)
			if flat.Magnitude < run.pit.apothem and math.abs(r.Position.Y - restY) < 12 then
				table.insert(feet, Vector3.new(r.Position.X, restY, r.Position.Z))
			end
		end
	end
	spec.feet = feet
	-- the first floor under it: the stop's own when the shovel stops in biome 1 (once the strike's reply is in), else
	-- biome 1's floor
	local row = run.rows[1]
	if row then
		opts.floorY = World.y(if run.dropDepth then math.min(run.dropDepth, row.to) else row.to)
	end
end

-- In the wind-up (and at the hit if the wind-up did not): the effect builds the floor's copy, hidden.
function prepareFloorBreak(run: any)
	local FB = D.floorBreak
	local effect = floorBreakEffect()
	if run.breakHandle or run.floorBroken or not FB or not FB.on or not effect or GuiService.ReducedMotionEnabled then
		return
	end
	local pit = run.pit
	local restY = World.restY()
	local K = D.cinematic
	local jumpAt = K.holdAfterHit / K.speed
	local gameWorld = Workspace:FindFirstChild("GameWorld")
	local ignore: { Instance } = { run.folder }
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(ignore, other.Character)
		end
	end
	run.breakSpec = {
		origin = Vector3.new(pit.centre.X, restY, pit.centre.Z),
		centre = Vector3.new(pit.centre.X, restY, pit.centre.Z),
		radius = pit.apothem / math.cos(math.pi / pit.sides), -- to the 24-sided wall's corners
		apothem = pit.apothem,
		sides = pit.sides,
		feet = {},
	}
	run.breakOpts = {
		jumpAt = jumpAt, -- the throw
		apexAt = jumpAt + D.throwSeconds / 2,
		collapseAt = jumpAt + D.throwSeconds, -- the shovel lands in the middle
		floor = gameWorld and gameWorld:FindFirstChild("RestFloor"),
		-- the biome dug into (v4 biome looks: Ember Core lava, Crystal Falls crystals, Wafer Cliffs grid; the rest R1 in
		-- that biome's soil), and its debris
		bits = DEB.byBiome[run.digBiome or 1] or DEB.byBiome[1],
		biome = run.digBiome,
		biomeLook = if run.digBiome then FloorLooks.soil(run.digBiome, biomeColour(run, run.digBiome)) else nil,
		ignore = ignore,
		shake = false, -- the show shakes at the collapse (crust 1's break), with its burst and LayerBreak sound
	}
	aimFloorBreak(run)
	if not effect.Prepare then
		return -- a module with Play only: it starts at the hit
	end
	local ok, handle = pcall(effect.Prepare, run.breakSpec, run.breakOpts)
	if ok and handle then
		run.breakHandle = handle
	else
		warn(`[Drop] the floor break did not prepare: {handle}`)
	end
end

-- At the dig clip's hit: the resting floor and your own floor are hidden for you (their collision stays: nobody falls,
-- and other players see nothing) and the effect starts; crust 1 is then not drawn (run.floorBroken).
function startFloorBreak(run: any)
	local effect = floorBreakEffect()
	if run.breakStarted or run.floorBroken or not effect then
		return
	end
	if not run.breakSpec then
		prepareFloorBreak(run)
		if not run.breakSpec then
			return
		end
	end
	aimFloorBreak(run)
	local ok, err = pcall(function()
		if run.breakHandle then
			run.breakHandle.Start()
		else
			run.breakHandle = effect.Play(run.breakSpec, run.breakOpts)
		end
	end)
	if not ok or not run.breakHandle then
		warn(`[Drop] the floor break did not start: {err}`)
		return
	end
	local hidden: { BasePart } = restFloorParts()
	for _, model in FloorController.OwnFloor() do
		for _, d in model:GetDescendants() do
			if d:IsA("BasePart") then
				table.insert(hidden, d)
			end
		end
	end
	for _, p in hidden do
		p.LocalTransparencyModifier = 1
	end
	run.breakHidden = hidden
	run.breakStarted = true
	run.floorBroken = true
	Sfx.play("FloorCrack") -- S4: the floor's first crack at the dig clip's hit
end

-- Ends the floor break: with `heal` seconds the floor comes back over that time and the real floors show again when the
-- effect says it is whole (Heal's done); without, at once (a dropped throw, the show's end).
function endFloorBreak(run: any, heal: number?)
	if run.breakWatch then
		run.breakWatch:Disconnect()
		run.breakWatch = nil
	end
	local handle = run.breakHandle
	if not handle then
		return
	end
	run.breakHandle = nil
	local hidden = run.breakHidden or {}
	run.breakHidden = nil
	local finished = false
	local function finish()
		if finished then
			return
		end
		finished = true
		for _, p in hidden do
			p.LocalTransparencyModifier = 0
		end
	end
	if heal and heal > 0 and run.breakStarted then
		local ok, err = pcall(handle.Heal, heal, finish)
		if ok then
			task.delay(heal + 1, function()
				if not finished then
					warn("[Drop] the floor break's heal did not finish: the floor is put back")
					pcall(handle.Stop)
					finish()
				end
			end)
			return
		end
		warn(`[Drop] the floor break did not heal: {err}`)
	end
	local ok, err = pcall(handle.Stop) -- a dot, like AnimalReveal's handle
	if not ok then
		warn(`[Drop] the floor break did not stop: {err}`)
	end
	finish()
end

-- World parts in a biome's band (for the streaming measure; only with DropMeasure on: it walks the whole world).
local function bandParts(row: any): number
	local world = Workspace:FindFirstChild("World")
	if not world then
		return 0
	end
	local top, bottom = World.y(row.from), World.y(row.to)
	local n = 0
	for _, d in world:GetDescendants() do
		if d:IsA("BasePart") then
			local y = d.Position.Y
			if y <= top and y > bottom then
				n += 1
			end
		end
	end
	return n
end

-- Plays the drop for the server's strike reply `data` (data.drop: ending, depth, luck, cap, record, animal for A).
-- Yields until it is over: A once the animal has landed beside you, B after opts.arrive. Returns false if it was cut
-- short (the dive ended, the character went away).
function DropController.Play(data: any, opts: { [string]: any }?): boolean
	local o = opts or {}
	local drop = data.drop
	local firstThrow = type(drop) == "table" and drop.firstThrow == true -- no SKIP, hurry or QUICK REVEALS (round 29)
	if busy or not drop or not hud then
		DropController.Windup(false)
		return false
	end
	busy = true
	if stage then
		stage.dropDepth = drop.depth -- for the floor break (how far its plates may fall)
		if stage.breakOpts then
			local row = stage.rows[1]
			if row then
				stage.breakOpts.floorY = World.y(math.min(drop.depth, row.to))
			end
		end
		awaitCinematic(stage) -- the dig cinematic hands back the windup's view, then the throw starts from it
	end
	local camera = Workspace.CurrentCamera
	local run: Run = stage or newRun()
	stage = nil
	RunService:UnbindFromRenderStep(WINDUP_STEP)
	if not run.saved then
		run.saved = { type = camera.CameraType, fov = camera.FieldOfView, cframe = camera.CFrame }
		run.guiSaved = {}
	end
	if not run.shovel then
		buildShovel(run)
	end
	hideGuis(SHOW_HIDDEN, run.guiSaved)
	local rows = run.rows
	local pit = run.pit
	local depth: number = drop.depth
	local record: number = drop.record or 0
	-- the Fast Dig pass (S5): the server sends the speed it timed the show with; the ride home is that much quicker too
	local speed = if type(drop.speed) == "number" then math.clamp(drop.speed, 1, 3) else 1
	local line = DropMath.timeline(D, rows, depth, speed)
	run.ending = drop.ending
	run.landIndex = 1
	for i, row in rows do
		if depth >= row.from then
			run.landIndex = i
		end
	end
	local axisX, axisZ = pit.centre.X, pit.centre.Z
	local function axis(y: number): Vector3
		return Vector3.new(axisX, y, axisZ)
	end
	local reduced = GuiService.ReducedMotionEnabled
	local maxDepth = rows[#rows].to
	local real0 = os.clock()
	local stats = { frames = {} :: { number }, work = {} :: { number }, cpu = {} :: { number }, gpu = {} :: { number }, stream = {} :: { string }, beats = {} :: { [string]: number } }
	local function beat(name: string)
		if stats.beats[name] == nil then
			stats.beats[name] = os.clock()
		end
	end
	if not reduced then
		Sfx.play("Throw") -- S4: the shovel leaves the hand (reduced motion cuts to the stop: no throw)
	end
	local measure = ReplicatedStorage:GetAttribute("DropMeasure") == true

	-- set-up: crusts, the landing floor; the resting floor hidden (its collision stays) under crust 1. With the floor
	-- break the floor (crust 1) is its effect's, so crust 1 is not drawn; a break still waiting for its hit starts now.
	if run.breakWatch then
		run.breakWatch:Disconnect()
		run.breakWatch = nil
		startFloorBreak(run)
	end
	for _, crust in DropMath.crusts(rows, depth) do
		if not (crust.index == 1 and run.floorBroken) then
			table.insert(run.crusts, buildCrust(run, crust))
		end
	end
	buildLanding(run, depth, o.look)
	local restHidden = restFloorParts()
	for _, p in restHidden do
		p.LocalTransparencyModifier = 1
	end
	local throwFrom = camera.CFrame -- the bar's view (or your own camera with no wind-up)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = CAM.fieldOfView
	if styled then
		-- the styled readouts: every biome of the world (indexed like World.rows()), in metres
		local biomes = {}
		for _, row in rows do
			table.insert(biomes, { name = row.name, chip = rgb(row.color), from = row.from * MPS, to = row.to * MPS })
		end
		if styledGui and Device then
			styled.layout(Device.Profile(styledGui))
		end
		styled.card(nil)
		styled.setSkip(false)
		styled.start({ biomes = biomes, maxDepth = maxDepth * MPS, record = if record > 0 then record * MPS else nil })
	else
		setTicks(rows, maxDepth)
		hud.card.Visible = false
		hud.skip.Visible = false
		hud.record.Visible = false
		hud.gui.Enabled = true
		hud.lines.Enabled = true
		hud.recordLine.Visible = false
		hud.depthLine.Visible = false
		hud.recordText.Text = `BEST {metresExact(record)}`
	end
	local recordPassed = record <= 0

	-- events: the timeline's, plus the dig-in's two spurts of dirt
	local events = table.clone(line.events)
	table.insert(events, { t = line.landAt + 0.3, kind = "spurt", depth = depth })
	table.insert(events, { t = line.landAt + 0.62, kind = "spurt", depth = depth })
	table.sort(events, function(a, b)
		return a.t < b.t
	end)
	local crustOf: { [number]: Run } = {}
	for _, c in run.crusts do
		crustOf[c.crust.index] = c
	end

	-- the clock: DropFreeze pins it (and FxKit's), a skip moves it on
	local startedAt = os.clock()
	local frozen: number? = nil
	local function clock(): number
		local f = player:GetAttribute("DropFreeze")
		if type(f) == "number" then
			if frozen == nil then
				FxKit.setTimeScale(0)
			end
			frozen = f
			return f
		end
		if frozen then
			startedAt = os.clock() - frozen
			frozen = nil
			FxKit.setTimeScale(1)
		end
		return os.clock() - startedAt
	end
	local phase = "show" -- show | reveal | hold | rise | home | done
	-- captures: each phase's start on the show's clock, so a frozen clock can be stepped through ending A's ride home
	local function mark(name: string, t: number)
		player:SetAttribute("DropPhase", name)
		player:SetAttribute("DropPhaseAt", t)
	end
	local hurry = false
	local silentUntil = -1 -- events a skip (or the reduced-motion cut) jumps over pass quietly: no debris, no popups
	local function skipTo(t: number)
		local now = clock()
		if t > now then
			startedAt -= t - now
			silentUntil = t
		end
	end
	if reduced then
		skipTo(line.total)
	end
	local function onSkip()
		if firstThrow then
			return -- the first throw plays in full (Max: "Off for first throw")
		end
		local t = clock()
		if phase == "show" and t >= D.skipAfter and t < line.total then
			skipTo(line.total)
		elseif phase == "reveal" or phase == "hold" then
			hurry = true
		end
	end
	ContextActionService:BindActionAtPriority(SKIP_ACTION, function(_, state: Enum.UserInputState): Enum.ContextActionResult
		if state ~= Enum.UserInputState.Begin then
			return Enum.ContextActionResult.Pass
		end
		onSkip()
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, table.unpack(SKIP_INPUTS))
	local skipConnection = if styled then styled.skipped.Event:Connect(onSkip) else hud.skip.Activated:Connect(onSkip)

	-- poses
	local function crustDistance(d: number): number
		local best = math.huge
		for _, c in run.crusts do
			local top, bottom = c.crust.top, c.crust.bottom
			local dist = if d < top then top - d elseif d > bottom then d - bottom else 0
			best = math.min(best, dist)
		end
		return best
	end
	local function inCrust(d: number): boolean
		return crustDistance(d) <= 0
	end
	local function fallPose(shovelDepth: number): CFrame
		local camDepth = shovelDepth - CAM.above
		local lateral = CAM.lateral * smooth(crustDistance(camDepth) / CAM.ramp)
		local position = Vector3.new(axisX, World.y(camDepth), axisZ - lateral)
		local target = Vector3.new(axisX, World.y(shovelDepth) - 4, axisZ + lateral * 0.3)
		return lookAt(position, target, 0)
	end
	local function biomeAt(d: number): number
		local index = 1
		for i, row in rows do
			if d >= row.from then
				index = i
			end
		end
		return index
	end
	local landY = World.y(depth)
	local feet = Vector3.new(axisX, landY, axisZ - 3.2) -- A: the animal comes out on the camera's side of the shovel
	local animalReach = 4
	-- S4: the stud animal, built now (not at the stop, where a build costs frames) and measured for the stop camera;
	-- the old voxel part, then a cube, when the kit cannot build it
	local studModel: Model? = nil
	if drop.animal then
		studModel = AnimalModels.build(drop.animal.species, drop.animal.mutation, drop.animal.size, ArtConfig.Animals.revealFit)
		animalReach = math.max(if studModel then AnimalModels.extent(studModel) else AnimalModels.sizeOf(drop.animal.species, drop.animal.size), 2)
	end
	local landPose: CFrame
	if run.ending == "A" then
		local distance = math.max(CAM.landDistance, animalReach * 2.4)
		local position = feet + Vector3.new(0, CAM.landHeight + animalReach * 0.3, -distance)
		local aim = feet + UP * (animalReach * 0.5)
		-- swung down round the animal's middle by CAM.landTilt degrees (Max, 2026-12-05): the view tilts up by that much,
		-- so the pit wall and the biome fill more of the frame, and the animal stays in the middle, clear of the catch card
		-- (tilting in place hid it behind the card); never lower than LAND_FLOOR studs over the ground
		local offset = position - aim
		local radius = offset.Magnitude
		local elevation = math.asin(math.clamp(offset.Y / radius, -1, 1)) - math.rad(CAM.landTilt or 0)
		position = aim + Vector3.new(0, math.sin(elevation) * radius, -math.cos(elevation) * radius)
		position = Vector3.new(position.X, math.max(position.Y, feet.Y + LAND_FLOOR), position.Z)
		-- moved to its left by CAM.landSide studs (world +X: the camera looks +Z, so its right is -X), still on the animal,
		-- so the biome's landmark on the far wall shows beside the animal instead of behind it (Max, 2026-12-05)
		position += Vector3.new(CAM.landSide or 0, 0, 0)
		landPose = lookAt(position, aim, 0)
	else
		landPose = lookAt(Vector3.new(axisX, landY + 9, axisZ - 13), Vector3.new(axisX, landY + 1, axisZ), 0)
	end
	local fallAtLand = fallPose(depth)
	-- the throw: from the bar's view up over the hit point (on your side of it), always looking at the shovel
	local side = Vector3.new(throwFrom.Position.X - axisX, 0, throwFrom.Position.Z - axisZ)
	side = if side.Magnitude > 0.1 then side.Unit else Vector3.new(0, 0, -1)
	local overhead = axis(World.restY() + 20) + side * 15 -- high and back: the shovel flies away from the camera
	local throwEnd = lookAt(overhead, axis(World.restY()), 0)
	local function spinAt(t: number): number
		return (t - line.fallAt) * math.pi * 3
	end
	local function speedAt(t: number): number
		return (DropMath.depthAt(line, t) - DropMath.depthAt(line, t - 0.02)) / 0.02
	end
	-- mult: the Rainbow Cake's x100 past the cap on its throw (the server's LuckyMath.lifted); 1 otherwise
	local mult = if type(drop.mult) == "number" then drop.mult else 1
	local finalLuck = math.min(drop.luck * DropMath.luckAt(D, rows, depth, LV, GameConfig.Roll), drop.cap) * mult
	-- Lucky Hour's tag under the luck card (round 23), read at the throw: drop.luck already includes its x2
	local boostTag: string? = nil
	local luckyKind = player:GetAttribute("LuckyHourKind")
	if GameConfig.LuckyHour and GameConfig.LuckyHour.enabled and type(luckyKind) == "string" and luckyKind ~= "" then
		boostTag = `LUCKY BOOST x{GameConfig.LuckyHour.multiplier}`
	end
	-- round 27 (G31): the sky event this throw's mutation was rolled under (the strike reply's drop.event). Its tag hangs
	-- under the luck card through the fall, and its picture badges the catch's mutation chip when that is its mutation.
	-- The roll's event, not the clock's: an event that starts mid-fall did not touch this catch, so it shows no tag
	local skyEvent = if SkyController.Styled() then SkyController.EventView(drop.event) else nil

	-- the readouts for a depth (the luck frozen once stopped: `luckDepth`)
	local shownBiome, shownLevel = 0, 0
	local function readouts(d: number, luckDepth: number, focus: Vector3?)
		local index = biomeAt(d)
		local row = rows[index]
		local level = if row then LevelMath.at(row, d, LV.count) else 1
		if styled then
			-- the styled readouts: the level and how far through it, the luck (frozen at the stop by luckDepth), the
			-- shovel's viewport point for the depth line and the record's y until it is passed
			local through = 0
			if row then
				local b = LevelMath.bounds(row, LV.count)[level]
				local from = math.max(b.from, row.revealAt)
				through = math.clamp((d - from) / math.max(b.to - from, 1), 0, 1)
			end
			local focusPoint: Vector2? = nil
			if focus then
				local p, onScreen = camera:WorldToViewportPoint(focus)
				if onScreen and p.Z > 0 then
					focusPoint = Vector2.new(p.X, p.Y)
				end
			end
			local recordY: number? = nil
			if not recordPassed then
				local p, onScreen = camera:WorldToViewportPoint(axis(World.y(record)))
				if onScreen and p.Z > 0 then
					recordY = p.Y
				end
			end
			styled.update({
				depth = d * MPS,
				biome = index,
				level = level,
				levels = LV.count,
				through = through,
				luck = math.min(drop.luck * DropMath.luckAt(D, rows, luckDepth, LV, GameConfig.Roll), drop.cap) * mult,
				tier = rarest(index),
				focus = focusPoint,
				recordY = recordY,
				boost = boostTag,
				event = skyEvent,
			})
			return
		end
		if index ~= shownBiome or level ~= shownLevel then
			if index == shownBiome and hud.segScales[level] then
				hud.segScales[level].Scale = 1.35 -- into the next level
			end
			shownLevel = level
			local name = if row then `{row.name} {LevelMath.roman(level)}` else ""
			hud.biome.Text = name
			hud.cardBiome.Text = name
		end
		for i = 1, LV.count do
			hud.segScales[i].Scale = 1 + (hud.segScales[i].Scale - 1) * 0.85
		end
		if index ~= shownBiome then
			shownBiome = index
			local tier = rarest(index)
			local def = tier and GameConfig.Rarities[tier]
			hud.tier.Text = if tier then `Up to {string.upper(tier)}` else ""
			hud.tier.TextColor3 = if def then rgb(def.color):Lerp(Color3.new(1, 1, 1), 0.15) else Color3.new(1, 1, 1)
			hud.cardScale.Scale = 1.18 -- the card "upgrades"
		end
		hud.cardScale.Scale = 1 + (hud.cardScale.Scale - 1) * 0.85
		if row then
			for i, b in LevelMath.bounds(row, LV.count) do
				local from = math.max(b.from, row.revealAt)
				hud.segs[i].Size = UDim2.fromScale(math.clamp((d - from) / math.max(b.to - from, 1), 0, 1), 1)
			end
		end
		local luck = math.min(drop.luck * DropMath.luckAt(D, rows, luckDepth, LV, GameConfig.Roll), drop.cap) * mult
		hud.luck.Text = `x{Ui.luck(luck)} LUCK`
		local share = math.clamp(d / maxDepth, 0, 1)
		hud.fill.Size = UDim2.fromScale(1, share)
		hud.marker.Position = UDim2.fromScale(0.5, share)
		-- the depth on a line through the shovel (or the animal on its way home)
		local viewport = camera.ViewportSize
		if focus then
			local p, onScreen = camera:WorldToViewportPoint(focus)
			hud.depthLine.Visible = onScreen and p.Z > 0
			hud.depthLine.Position = UDim2.fromOffset(0, math.clamp(p.Y, 0, viewport.Y))
			hud.depthText.Position = UDim2.new(0, math.clamp(p.X, 90, viewport.X - 90), 0, -3)
			hud.depthText.Text = metresExact(d)
		else
			hud.depthLine.Visible = false
		end
		-- the record line, until it is passed
		if not recordPassed then
			local p, onScreen = camera:WorldToViewportPoint(axis(World.y(record)))
			hud.recordLine.Visible = onScreen and p.Z > 0
			hud.recordLine.Position = UDim2.fromOffset(0, math.clamp(p.Y, 0, viewport.Y))
		else
			hud.recordLine.Visible = false
		end
	end

	-- one frame of the show at clock t
	local last = -1
	local shakeUntil, shakeSeed = -1, 0
	local shakeOff = player:GetAttribute("Setting_CameraShake") == false -- the player's CAMERA SHAKE switch
	local nextTrail = line.fallAt
	local recordAt = -1
	local function event(e: any, silent: boolean)
		if e.kind == "fall" then
			beat("fall")
		elseif e.kind == "crust" then
			local c = crustOf[e.index]
			stats.beats[`crust{e.index}`] = stats.beats[`crust{e.index}`] or os.clock()
			if c then
				breakCrust(run, c)
				if not silent then
					burst(run, e.t, axis(c.yTop + 0.3), 8, 300 + e.index, { 8, 20 }, { 10, 24 }, 0.7, math.max(e.index - 1, 1))
					shakeUntil, shakeSeed = e.t + 0.25, e.index
					Sfx.play("LayerBreak")
				end
			elseif e.index == 1 and run.floorBroken and not silent then
				-- the floor break: the floor falls away as the shovel lands (its effect); the burst, shake and sound stay
				burst(run, e.t, axis(World.restY() + 0.3), 8, 301, { 8, 20 }, { 10, 24 }, 0.7, 1)
				shakeUntil, shakeSeed = e.t + 0.25, e.index
				-- S4: the collapse, four layers played together (the VFX chat's sound sandwich)
				Sfx.play("FloorBreakImpact")
				Sfx.play("FloorBreakCrunch")
				Sfx.play("FloorBreakDebris")
				Sfx.play("FloorBreakBoom")
			end
		elseif e.kind == "biome" then
			local c = crustOf[e.index]
			stats.beats[`biome{e.index}`] = stats.beats[`biome{e.index}`] or os.clock()
			-- crust 1's bottom with the floor break (it is not drawn): biome 1's ceiling
			local bottomY = if c then c.yBottom elseif e.index == 1 and run.floorBroken and rows[1] then World.y(rows[1].revealAt) else nil
			if bottomY and not silent then
				local v = speedAt(e.t + 0.05)
				burst(run, e.t, axis(bottomY - 0.5), DEB.burst, 400 + e.index, { 4, 14 }, { -v * 0.95, -v * 0.55 }, DEB.life, e.index)
				showBanner(e.index, e.depth)
				Sfx.play("LayerRumble")
			end
			if measure and not silent then
				local row = rows[e.index]
				if row then
					table.insert(stats.stream, `{row.name} {bandParts(row)}`)
				end
			end
		elseif e.kind == "land" then
			beat("land")
			cracks(run, axis(landY), not silent and not reduced)
			if not silent then
				burst(run, e.t, axis(landY + 0.4), 16, 500, { 6, 16 }, { 12, 30 }, 0.9, run.landIndex)
				shakeUntil, shakeSeed = e.t + 0.3, 9
				Sfx.play("Dig")
				Sfx.play("Land") -- S4: the shovel digs in
			end
		elseif e.kind == "spurt" and not silent then
			burst(run, e.t, axis(landY + 0.4), 6, 600 + math.floor(e.t * 10), { 3, 9 }, { 10, 20 }, 0.7, run.landIndex)
		end
	end

	local function frame(t: number)
		for _, e in events do
			if e.t > last and e.t <= t then
				event(e, e.t <= silentUntil)
			end
		end
		-- the trail: bits falling with the shovel through open air, in the biome's material
		if not reduced then
			while nextTrail <= t and nextTrail < line.landAt do
				local d = DropMath.depthAt(line, nextTrail)
				if nextTrail > last and nextTrail > silentUntil and t - nextTrail < 0.6 and not inCrust(d) and nextTrail > line.fallAt + 0.05 then
					local rng = Random.new(math.floor(nextTrail * 1000))
					local v = speedAt(nextTrail)
					local offset = Vector3.new(rng:NextNumber(-1.6, 1.6), 0, rng:NextNumber(-1.6, 1.6))
					local colour, kind = bitLook(run, rng, biomeAt(d))
					spawnBit(run, nextTrail, axis(World.y(d) + rng:NextNumber(0, 3)) + offset,
						Vector3.new(offset.X * 1.5, -v * rng:NextNumber(0.75, 0.95), offset.Z * 1.5), rng:NextNumber(0.35, 0.8), colour, kind, 0.6, rng)
				end
				nextTrail += DEB.trailEvery
			end
		end
		last = math.max(last, t)
		moveBits(run, t)

		-- the shovel
		local shovelDepth = DropMath.depthAt(line, t)
		local tipNow = axis(World.y(shovelDepth))
		if t < line.fallAt then
			local u = t / math.max(line.fallAt, 1e-3)
			local goal = axis(World.restY())
			local tip = run.shovel.start:Lerp(goal, smooth(u)) + UP * (8 * 4 * u * (1 - u))
			tipNow = tip
			poseShovel(run, tip, 0, CFrame.fromAxisAngle(Vector3.xAxis, math.pi * 3 * (1 - smooth(u))))
		elseif t < line.landAt then
			local jitter = if inCrust(shovelDepth) then Vector3.new(math.sin(t * 83) * 0.18, 0, math.cos(t * 71) * 0.18) else Vector3.zero
			poseShovel(run, axis(World.y(shovelDepth)) + jitter, spinAt(t))
		else
			local a = t - line.landAt
			local plunge = math.min(a / 0.12, 1) * 1.4
			local wobble = math.sin(math.max(a - 0.12, 0) * math.pi * 2 * 2.2) * math.rad(12) * math.max(0, 1 - a / math.max(D.landSeconds, 0.1))
			poseShovel(run, axis(landY - plunge), spinAt(line.landAt), CFrame.fromAxisAngle(Vector3.xAxis, wobble))
		end
		-- passing the record: NEW RECORD!
		if not recordPassed and shovelDepth > record then
			recordPassed = true
			if t > silentUntil then
				recordAt = t
				if styled then
					styled.newRecord()
				else
					hud.record.Visible = true
					hud.recordScale.Scale = 1.4
				end
				beat("record")
			end
		end
		if not styled and hud.record.Visible then
			hud.recordScale.Scale = 1 + (hud.recordScale.Scale - 1) * 0.85
			if t - recordAt > 1.6 or t < recordAt then
				hud.record.Visible = false
			end
		end

		-- the camera
		local cf: CFrame
		if t < line.fallAt then
			-- the throw: from the bar's view up over the hit point, keeping the shovel in sight
			local u = smooth(t / math.max(line.fallAt, 1e-3))
			cf = lookAt(throwFrom.Position:Lerp(overhead, u * u), tipNow, 0)
		elseif t < line.fallAt + FOLLOW_IN and t < line.landAt then
			cf = blend(throwEnd, fallPose(shovelDepth), axis(World.restY()), smooth((t - line.fallAt) / FOLLOW_IN))
		elseif t < line.landAt then
			cf = fallPose(shovelDepth)
		else
			cf = blend(fallAtLand, landPose, axis(landY), smooth((t - line.landAt) / 0.6))
		end
		if t < shakeUntil and not reduced and not shakeOff then
			local k = (shakeUntil - t) / 0.25
			cf = cf * CFrame.new(math.sin(t * 90 + shakeSeed) * 0.35 * k, math.cos(t * 77 + shakeSeed) * 0.35 * k, 0)
		end
		camera.CFrame = cf

		readouts(shovelDepth, shovelDepth, if t >= line.fallAt then run.shovel.model:GetPivot().Position else nil)
		local skipOn = phase == "show" and t >= D.skipAfter and t < line.total and not firstThrow
		if styled then
			styled.setSkip(skipOn)
		else
			hud.skip.Visible = skipOn
		end
	end

	-- ending A after the stop: the reveal, the name, the ride home
	local animalPart: Instance? = nil -- the stud Model (S4), or the old part or a cube
	local handle: any = nil
	local typingFrom = math.huge
	local fullName = ""
	local holdUntil = math.huge
	local quick = false -- S3b: QUICK REVEALS on and the catch is below Settings.quickReveals.below
	local riseTime = D.riseSeconds / speed -- the ride home; shorter for a quick reveal and with Fast Dig
	local riseFrom, homeFrom = 0, 0
	local topY = World.restY() + 7
	local homeAt: Vector3 = axis(World.restY())
	local homePose: CFrame = run.saved.cframe
	local function startReveal(t: number)
		local a = drop.animal
		local model: Instance? = studModel
		studModel = nil -- handed over: the reveal owns it now
		if not model then
			model = AnimalModels.make(a.species, a.mutation, a.size)
		end
		if not model then
			local def = GameConfig.Rarities[a.rarity]
			model = part(run, run.folder, "Animal", Vector3.new(2.5, 2.5, 3), CFrame.new(feet), if def then rgb(def.color) else Color3.new(1, 1, 1))
		end
		local target = model :: Instance
		local toward = Vector3.new(0, 0, -1) -- the camera is north of the animal
		standAt(target, feet, AnimalModels.facing(toward))
		target.Parent = Workspace -- not in the show's folder: it stays beside you after the show
		animalPart = target
		handle = AnimalReveal.Play(target, a, feet, { toward = toward })
		Sfx.play("Catch")
		beat("reveal")
		fullName = HudController.DisplayName(a.species, a.mutation, a.size)
		typingFrom = t + math.min((handle and handle.seconds or 1) * 0.6, 1.2)
		local def = GameConfig.Rarities[a.rarity]
		local rankOf = table.find(GameConfig.RarityOrder, a.rarity) or 1
		local Q = GameConfig.Settings.quickReveals
		quick = Q ~= nil and not firstThrow and player:GetAttribute("Setting_QuickReveals") == true
			and rankOf < (table.find(GameConfig.RarityOrder, Q.below) or math.huge)
		if quick then
			typingFrom = math.min(typingFrom, t + Q.nameAfter) -- the name at once, while the animal pops out
			riseTime = D.riseSeconds * Q.riseShare / speed
		end
		local fromRank = GameConfig.Luck.revealFromRank or 0
		local chance = if type(a.p) == "number" and fromRank > 0 and rankOf >= fromRank then `   {Odds.OneIn(a.p)}` else ""
		-- D3: every catch has the animal's "1 in N" and, from GameConfig.Roll.tags, a tag (the mutation shows apart)
		local d3 = GameConfig.Roll.mode == "rarestFirst" and type(a.chance) == "number"
		local oneIn = if d3 then RollMath.oneIn(a.chance) else nil
		if oneIn then
			chance = `   {oneIn}{if a.tag then "  " .. a.tag else ""}`
		end
		if styled then
			-- the card (D1): the name without the mutation (it shows apart, in its colour), NEW! from the server's Index
			-- check, what it earns on the plot, and where it goes (a.goes: "pack" draws DropHud's TO BACKPACK tag, the
			-- GUI chat's fix of 2026-12-02 after the income text overran its pill)
			fullName = HudController.DisplayName(a.species, "None", a.size)
			local mutation: any = nil
			for _, m in GameConfig.Mutations do
				if m.id == a.mutation and m.color then
					mutation = { name = m.name, color = rgb(m.color) }
				end
			end
			local income = if type(a.income) == "number" then `+{Ui.number(a.income)}/s` else nil
			-- oneIn / tag (D3): the catch's "1 in 12.3K" and "SUPER LUCKY!". DropHud draws both on the card (round 25,
			-- G28); tagLevel is the tag's place in GameConfig.Roll.tags, which picks its colour
			local tagLevel: number? = nil
			for i, tag in GameConfig.Roll.tags do
				if tag.text == a.tag then
					tagLevel = i
				end
			end
			styled.card({ name = fullName, rarity = a.rarity, mutation = mutation, new = a.new == true, luck = finalLuck, income = income, goes = a.goes, oneIn = oneIn, tag = a.tag, tagLevel = tagLevel, event = skyEvent })
			styled.cardLetters(0)
			return
		end
		hud.rarity.Text = `{a.rarity}{chance}   x{Ui.luck(finalLuck)} luck`
		hud.rarity.TextColor3 = if def then rgb(def.color):Lerp(Color3.new(1, 1, 1), 0.2) else Color3.new(1, 1, 1)
		hud.name.Text = ""
		hud.card.Visible = true
	end
	local function startHome()
		-- beside you, on the resting floor, a step to your right and forward; the camera back over your shoulder
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local cf = root.CFrame
			homeAt = Vector3.new(0, World.restY(), 0) + (cf.Position + cf.RightVector * 3.5 + cf.LookVector * 1.5) * Vector3.new(1, 0, 1)
			local behind = cf.Position - cf.LookVector * 12 + UP * 5
			homePose = CFrame.lookAt(behind, cf.Position + cf.LookVector * 4 + UP * 1)
		end
	end
	local function posAnimal(at: Vector3, facing: Vector3, spin: number)
		local a = animalPart
		if a and a.Parent then
			local flat = Vector3.new(facing.X, 0, facing.Z)
			standAt(a, at, CFrame.Angles(0, spin, 0) * AnimalModels.facing(if flat.Magnitude > 0.01 then flat else Vector3.new(0, 0, -1)))
		end
	end

	-- the loop
	local ok = true
	local kept = false
	local lastReal = os.clock()
	while true do
		local nowReal = os.clock()
		local dt = nowReal - lastReal
		lastReal = nowReal
		local character = player.Character
		if not character or not character.Parent or (not kept and player:GetAttribute("Diving") ~= true) then
			ok = false
			break
		end
		local t = clock()
		if phase == "show" or phase == "reveal" or phase == "hold" then
			local w0 = os.clock()
			frame(t)
			local work = os.clock() - w0
			if frozen == nil and t > line.fallAt and t < line.landAt then
				table.insert(stats.frames, dt)
				table.insert(stats.work, work)
				table.insert(stats.cpu, (Stats :: any).RenderCPUFrameTime)
				table.insert(stats.gpu, (Stats :: any).RenderGPUFrameTime)
			end
		end
		run.peak = math.max(run.peak, run.parts - #run.pool)
		if phase == "show" and t >= line.total then
			if run.ending == "A" then
				phase = "reveal"
			else
				phase = "done"
				if o.arrive then
					o.arrive()
				end
				beat("dig")
				break
			end
		end
		if phase == "reveal" then
			if not animalPart and t >= line.total + D.revealDelay then
				startReveal(t)
			end
			if animalPart and t >= typingFrom then
				local letters = math.clamp(math.floor((t - typingFrom) / 0.06), 0, #fullName)
				if hurry or quick then
					letters = #fullName
				end
				if styled then
					styled.cardLetters(if letters >= #fullName then -1 else letters)
				else
					hud.name.Text = string.sub(fullName, 1, letters)
				end
				if letters >= #fullName then
					phase = "hold"
					beat("named")
					holdUntil = t + (if hurry then 0.3 elseif quick then GameConfig.Settings.quickReveals.holdSeconds else D.nameHoldSeconds)
					hurry = false
					mark("hold", t)
				end
			elseif animalPart and hurry then
				typingFrom = t -- a tap hurries the name in
			end
		elseif phase == "hold" and (t >= holdUntil or hurry) then
			-- the ride home: the server banks it now, so the next throw is ready when it lands
			phase = "rise"
			riseFrom = t
			kept = true
			mark("rise", t)
			beat("rise")
			if o.kept then
				o.kept()
			end
			if handle then
				handle.Stop()
			end
			if styled then
				styled.card(nil)
				styled.setSkip(false)
			else
				hud.card.Visible = false
				hud.skip.Visible = false
			end
			startHome()
		end
		if phase == "rise" then
			local u = math.clamp((t - riseFrom) / math.max(if reduced then 0.01 else riseTime, 0.01), 0, 1)
			local y = landY + (topY - landY) * smooth(u)
			local d = World.restY() - y
			local at = axis(y)
			posAnimal(at - UP * 1.5, Vector3.new(0, 0, -1), u * math.pi * 4)
			local cf = fallPose(math.max(d, 0))
			camera.CFrame = if u < 0.15 then blend(landPose, cf, axis(landY), smooth(u / 0.15)) else cf
			readouts(math.max(d, 0), depth, at)
			-- the floor heals under the animal as it ends its ride up
			local FB = D.floorBreak
			if run.breakHandle and run.breakStarted and FB and t >= riseFrom + riseTime - FB.healSeconds then
				endFloorBreak(run, if reduced then 0 else FB.healSeconds)
			end
			if u >= 1 then
				phase = "home"
				homeFrom = t
				mark("home", t)
			end
		elseif phase == "home" then
			local u = math.clamp((t - homeFrom) / math.max(if reduced then 0.01 else D.homeSeconds / speed, 0.01), 0, 1)
			local from = axis(topY) - UP * 1.5
			local at = from:Lerp(homeAt, u) + UP * (6 * 4 * u * (1 - u))
			posAnimal(at, homePose.Position - at, (1 - u) * math.pi * 2)
			camera.CFrame = blend(fallPose(0), homePose, axis(topY), smooth(u))
			hud.depthLine.Visible = false
			if u >= 1 then
				-- the thump: a dirt burst at its feet and a little shake
				beat("home")
				burst(run, t, homeAt + UP * 0.3, 12, 800, { 6, 14 }, { 8, 18 }, 0.7, 1)
				Sfx.play("HomeThump") -- S4 (was Dig)
				local settle = os.clock()
				while os.clock() - settle < 0.35 do
					local k = if shakeOff then 0 else 1 - (os.clock() - settle) / 0.35
					moveBits(run, t + (os.clock() - settle))
					camera.CFrame = homePose * CFrame.new(math.sin(os.clock() * 80) * 0.3 * k, math.cos(os.clock() * 70) * 0.3 * k, 0)
					RunService.RenderStepped:Wait()
				end
				phase = "done"
				break
			end
		end
		RunService.RenderStepped:Wait()
	end

	ContextActionService:UnbindAction(SKIP_ACTION)
	skipConnection:Disconnect()
	if frozen then
		FxKit.setTimeScale(1)
	end
	restoreCamera(run.saved)
	if styled then
		styled.stop()
	end
	hud.gui.Enabled = false
	hud.lines.Enabled = false
	hud.card.Visible = false
	if banner then
		pcall(banner.hide)
	end
	endFloorBreak(run) -- not healed (ending B, an error): the floor is back at once
	for _, p in restHidden do
		p.LocalTransparencyModifier = 0
	end
	restoreHeld(run)
	restoreGuis(run.guiSaved)
	run.folder:Destroy()
	if studModel then
		studModel:Destroy() -- built for a reveal that never came (an error, ending B)
	end
	-- A: the animal stands beside you a moment, then goes to your plot
	local animal = animalPart
	if animal then
		if ok and phase == "done" then
			task.delay(D.besideSeconds, function()
				while player:GetAttribute("DropFreeze") ~= nil and animal.Parent do
					task.wait(0.2) -- a capture holds it beside you until the freeze is cleared
				end
				local began = os.clock()
				if animal:IsA("Model") then
					local scale0 = animal:GetScale()
					while animal.Parent and os.clock() - began < 0.3 do
						animal:ScaleTo(scale0 * (1 - (os.clock() - began) / 0.3 * 0.9)) -- about its pivot, the feet
						RunService.Heartbeat:Wait()
					end
				elseif animal:IsA("BasePart") then
					local size = animal.Size
					while animal.Parent and os.clock() - began < 0.3 do
						animal.Size = size * (1 - (os.clock() - began) / 0.3 * 0.9)
						RunService.Heartbeat:Wait()
					end
				end
				animal:Destroy()
			end)
		else
			animal:Destroy()
		end
	end

	-- the measures: each beat's seconds (real time), the frame costs, the parts
	local function summary(list: { number }): string
		if #list == 0 then
			return "-"
		end
		local sorted = table.clone(list)
		table.sort(sorted)
		local sum = 0
		for _, f in sorted do
			sum += f
		end
		return string.format("avg %.1f / p95 %.1f / max %.1f ms", sum / #sorted * 1000, sorted[math.max(1, math.ceil(#sorted * 0.95))] * 1000, sorted[#sorted] * 1000)
	end
	local B = stats.beats
	local tap = o.tappedAt or real0
	local parts: { string } = {}
	local function span(name: string, from: number?, to: number?)
		if from and to then
			table.insert(parts, string.format("%s %.2f", name, to - from))
		end
	end
	span("bar", o.digAt, o.tappedAt)
	span("press to throw", o.tappedAt, real0)
	span("throw", real0, B.fall)
	for i = 1, #rows do
		local enter = B[`biome{i}`]
		local leave = B[`crust{i + 1}`] or (if i == run.landIndex then B.land else nil)
		span(`{rows[i].name}`, enter, leave)
	end
	span("dig-in", B.land, if run.ending == "A" then B.reveal else B.dig)
	span("name", B.reveal, B.named)
	span("hold", B.named, B.rise)
	span("rise", B.rise, B.home)
	local function since(at: number?): string
		return if at then string.format("%.2f s", at - tap) else "-"
	end
	local viewport = camera.ViewportSize
	print(string.format(
		"[Drop] ending %s depth %.1f (%s, biome %d) | beats: %s | tap to %s %s, tap to %s %s (show %.2f s; skipped %s) | record before %s%s | fall at %dx%d, %d frames: interval %s; script %s; render CPU %s; render GPU %s | parts added at most %d | streamed at entry: %s",
		run.ending, depth, metres(depth), run.landIndex, table.concat(parts, ", "),
		"stop", since(B.land), if run.ending == "A" then "animal" else "dig", since(if run.ending == "A" then B.reveal else B.dig),
		line.total, tostring(reduced or silentUntil > 0), metresExact(record), if B.record then " (NEW RECORD)" else "",
		math.floor(viewport.X), math.floor(viewport.Y), #stats.frames, summary(stats.frames), summary(stats.work), summary(stats.cpu), summary(stats.gpu),
		run.peak, if #stats.stream > 0 then table.concat(stats.stream, ", ") else "(DropMeasure off)"
	))
	if run.ending == "A" then
		print(string.format("[Drop] tap to the animal beside you %s", since(B.home)))
	end
	player:SetAttribute("DropPhase", nil)
	player:SetAttribute("DropPhaseAt", nil)
	busy = false
	return ok
end

function DropController.Start()
	hud = buildHud()
	if D.hud ~= "greybox" then
		local ok, err = pcall(function()
			local DropHud = require(Gui:WaitForChild("DropHud")) :: any
			Device = require(Gui:WaitForChild("Device")) :: any
			local gui = Ui.screen("ShovelDropHud", 7)
			gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
			local lines = Ui.screen("ShovelDropHudLines", 6)
			lines.ScreenInsets = Enum.ScreenInsets.None -- viewport points map 1:1 (the depth and record lines)
			styled = DropHud.new(gui, lines)
			styledGui = gui
			Device.Watch(function()
				styled.layout(Device.Profile(gui))
			end, { gui, lines })
		end)
		if not ok then
			styled = nil
			warn(`[DropController] DropHud could not be built (the greybox readouts show instead): {err}`)
		end
	end
	if not D.banner then
		return
	end
	local ok, err = pcall(function()
		local BiomeBanner = require(Gui:WaitForChild("BiomeBanner")) :: any
		local Device = require(Gui:WaitForChild("Device")) :: any
		local gui = Ui.screen("ShovelDropBanner", 8)
		gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		banner = BiomeBanner.new(gui, { dive = 0, hold = D.bannerSeconds, fade = 0.3, repeatSeconds = D.bannerSeconds })
		Device.Watch(function()
			banner.layout(Device.Profile(gui))
		end, { gui })
	end)
	if not ok then
		banner = nil
		warn(`[DropController] the biome banner could not be built (the HUD banner shows instead): {err}`)
	end
end

return DropController
