--!strict
-- Dig for Animals: AnimalReveal (client)
-- Install: StarterPlayerScripts/Client/Controllers/AnimalReveal (ModuleScript)
--
-- A caught animal shows itself (Max, 2026-11-30, from three recordings of another game's catch reveal): it pops out
-- of a white puff, does its OWN move (AnimalRevealConfig.MoveBySpecies: the T-Rex leaps at the camera and lands, the
-- Phoenix soars and flares, the Core Dragon climbs out of the ground and roars ...), then breathes and sways until it
-- is taken away. Legendary, Mythic, Secret, Divine and Celestial animals add a BASIC effect on the move's beat: the
-- rarity's flash and sparkles plus a few layers that show the animal (AnimalRevealConfig.Vfx); Divine and Celestial
-- add their tier's own effect (AnimalRevealConfig.Tier). Commons get the puff only.
--   AnimalReveal.Play(target, animal, feet, opts) -> handle
--      target   the animal's part or model, already facing the viewer; this module moves it, the caller owns it
--      animal   { species, rarity? }
--      feet     where it stands (the floor under it)
--      opts     toward = unit vector to the viewer (flat; default: toward the camera), screen = false for no screen
--               flash, idle = false to stop after the move
--      handle.seconds = the move's length; handle.Stop() ends the idle (the target stays where it is)
-- A single part gets squash and stretch; a model of many parts gets one uniform scale. Runs on FxKit's effect clock
-- (exact freezes for captures). Cosmetic, client only; it decides nothing.
-- Status: run in Studio 2026-11-30 on a test stage: hop, spin, rise, leap, soar, loom, charge and snap, and all five
-- rare effects seen on frozen frames. Not seen: wiggle, a model of many parts, the shaft, a phone. Wired by the
-- scripting chat (DropController calls Play at the drop's stop).
-- 2026-12-07 (Max approved the captures, through the master chat): Divine and Celestial get the rare effect too, with
-- a bigger flash and the tier's own layers (a sunburst and rising light for Divine, a crown of stars and stardust for
-- Celestial) and a soft ground ring of our own textures (drawn once their ids are in, see AnimalRevealConfig.RingTextures).
-- The sparkles and flash star now grow with the animal (they were capped, so a giant's were specks), and the screen
-- flash follows the player's FLASHING EFFECTS setting (it ignored it before). Run in the VFX chat's test place
-- (build/vfx-ref/divine/RevealDraft.rbxl, real-size stud animals, the game's stop camera).
-- 2026-12-11 (Max: "make the rings better ... Instead of boring circles from roblox u create an image"): every ring
-- (the white pop ring, each animal's ring, the tier ring) is drawn from our own images (C.RingTextures: a torn anime
-- burst ring, a glow ring, a shock ring, manga hit lines in the air, a torn dome over a ring on the floor) once Max
-- uploads them; until then the pop and animal rings stay FxKit.shock's adornment rings. The rare sting plays on the
-- beat (Sfx "Rare<rarity>", plus "RareCelestialBoom"; nothing without the Sfx module). Run in RevealDraft with preview
-- copies of the images: Mimic, Griffin, Thunderbird, Crystal Golem, Cerberus, Star Whale (Divine) and a Common's pop
-- ring; the fallback without the images too. Not seen on a phone; the sting not heard (RevealDraft has no Sfx).
-- Same day, second pass (Max: "I dont want rings from the roblox studio. Use the images u created in the VFX chat"):
-- a floor ring is at least 0.6-1.4 x the animal's footprint and a ring in the air reaches 0.6 x its length, so long
-- animals (Spinosaurus) are ringed, not just their feet; the dome's arcs are 0.85 x the ring, one emitter each so they
-- spread round the animal, and outlive the flat ring a little; Divine and Celestial add a groundPool light pool. Run
-- in RevealDraft: Mimic, Crystal Golem, Cerberus, Griffin, Spinosaurus, Thunderbird, Star Whale, Abyss Elder.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local C = require(GameShared:WaitForChild("AnimalRevealConfig")) :: any
local FxKit = require(script.Parent:WaitForChild("FxKit"))

local AnimalReveal = {}

local UP = Vector3.new(0, 1, 0)
local rng = Random.new()

---------------------------------------------------------------------------------------------------------------------
-- Posing a part or a model
---------------------------------------------------------------------------------------------------------------------

type Poser = { size: Vector3, rotation: CFrame, set: (centre: CFrame, scale: Vector3) -> (), alive: () -> boolean }

local function poser(target: Instance): Poser?
	if target:IsA("BasePart") then
		local base = target.Size
		return {
			size = base,
			rotation = target.CFrame.Rotation,
			set = function(centre: CFrame, s: Vector3)
				target.Size = Vector3.new(base.X * s.X, base.Y * s.Y, base.Z * s.Z)
				target.CFrame = centre
			end,
			alive = function(): boolean
				return target.Parent ~= nil
			end,
		}
	elseif target:IsA("Model") then
		local box, size = target:GetBoundingBox()
		local pivot = box:ToObjectSpace(target:GetPivot()) -- the pivot as seen from the box centre
		local scale0 = target:GetScale()
		local current = 1
		return {
			size = size,
			rotation = box.Rotation,
			set = function(centre: CFrame, s: Vector3)
				local u = (s.X + s.Y + s.Z) / 3 -- a model scales evenly
				if math.abs(u - current) > 0.004 then
					current = u
					target:ScaleTo(scale0 * math.max(0.05, u))
				end
				target:PivotTo(centre * CFrame.new(pivot.Position * current) * pivot.Rotation)
			end,
			alive = function(): boolean
				return target.Parent ~= nil
			end,
		}
	end
	return nil
end

---------------------------------------------------------------------------------------------------------------------
-- Moves: each returns a pose at time t (seconds from the start)
--   up, fwd   studs up, and toward the viewer       pitch, yaw, roll   radians (pitch + leans back, rears)
--   sx sy sz  scale on the animal's width, height and depth
---------------------------------------------------------------------------------------------------------------------

type Pose = { up: number, fwd: number, pitch: number, yaw: number, roll: number, sx: number, sy: number, sz: number }

local function newPose(e: number): Pose
	return { up = 0, fwd = 0, pitch = 0, yaw = 0, roll = 0, sx = e, sy = e, sz = e }
end

-- 0 -> 1 -> 0 round `at`, `width` seconds to each side.
local function bump(t: number, at: number, width: number): number
	local x = (t - at) / width
	if math.abs(x) >= 1 then
		return 0
	end
	return 0.5 + 0.5 * math.cos(x * math.pi)
end

local function squash(p: Pose, amount: number)
	p.sy *= 1 - amount
	p.sx *= 1 + amount * 0.5
	p.sz *= 1 + amount * 0.5
end

local function emerge(t: number): number
	return math.max(0.05, FxKit.easeBack(t / C.Emerge.seconds))
end

local MOVES: { [string]: (t: number, m: any, h: number, reach: number) -> Pose } = {}

-- Pops up low, stretches tall, settles (the reference's Raptor).
MOVES.rise = function(t, _m, _h, _reach)
	local p = newPose(emerge(t))
	local stretch = bump(t, 0.45, 0.22)
	squash(p, -0.22 * stretch)
	squash(p, 0.08 * bump(t, 0.74, 0.12))
	return p
end

-- Two happy hops, stretched in the air, squashed on landing.
MOVES.hop = function(t, m, h, _reach)
	local p = newPose(emerge(t))
	for _, span in { { 0.3, 0.62 }, { 0.62, 0.95 } } do
		if t > span[1] and t < span[2] then
			local q = (t - span[1]) / (span[2] - span[1])
			p.up = m.height * h * 4 * q * (1 - q)
			squash(p, -0.1 * math.sin(q * math.pi))
		end
	end
	squash(p, 0.14 * (bump(t, 0.66, 0.06) + bump(t, 0.99, 0.06)))
	return p
end

-- One full turn, then a little hop.
MOVES.spin = function(t, _m, h, _reach)
	local p = newPose(emerge(t))
	p.yaw = math.pi * 2 * FxKit.ease((t - 0.25) / 0.55)
	local q = (t - 0.8) / 0.25
	if q > 0 and q < 1 then
		p.up = 0.22 * h * 4 * q * (1 - q)
	end
	squash(p, 0.12 * bump(t, 1.07, 0.06))
	return p
end

-- Side to side, settling down.
MOVES.wiggle = function(t, _m, _h, _reach)
	local p = newPose(emerge(t))
	local w = math.clamp((t - 0.3) / 0.6, 0, 1)
	p.roll = math.sin(w * math.pi * 6) * 0.2 * (1 - w)
	p.yaw = math.sin(w * math.pi * 3) * 0.25 * (1 - w)
	return p
end

-- Steps back, charges at the viewer head down, skids to a stop.
MOVES.charge = function(t, m, _h, reach)
	local p = newPose(emerge(t))
	local d = m.distance * reach
	if t < 0.55 then
		local q = FxKit.ease((t - 0.3) / 0.25)
		p.fwd = -0.3 * d * q
		p.pitch = math.rad(8) * q
	elseif t < 0.8 then
		local q = FxKit.easeOut((t - 0.55) / 0.25)
		p.fwd = -0.3 * d + 1.3 * d * q
		p.pitch = math.rad(8) - math.rad(16) * q
	else
		local q = FxKit.ease((t - 0.8) / 0.3)
		p.fwd = d
		p.pitch = -math.rad(8) * (1 - q)
		p.roll = math.sin(q * math.pi * 3) * 0.07 * (1 - q)
	end
	squash(p, 0.1 * bump(t, 0.82, 0.07))
	return p
end

-- Two quick lunges with the jaws.
MOVES.snap = function(t, m, _h, reach)
	local p = newPose(emerge(t))
	local l1, l2 = bump(t, 0.45, 0.11), bump(t, 0.76, 0.11)
	p.fwd = m.distance * reach * math.max(l1, l2)
	p.pitch = -math.rad(12) * (l1 + l2)
	return p
end

-- Crouches, leaps at the viewer, lands hard and roars.
MOVES.leap = function(t, m, h, reach)
	local p = newPose(emerge(t))
	squash(p, 0.15 * bump(t, 0.42, 0.1))
	local q = (t - 0.45) / 0.5
	if q > 0 and q < 1 then
		p.up = m.height * h * 4 * q * (1 - q)
		p.fwd = m.distance * reach * FxKit.ease(q)
		p.pitch = -math.rad(10) * math.sin(q * math.pi)
		local big = 1 + 0.12 * math.sin(q * math.pi)
		p.sx *= big
		p.sy *= big
		p.sz *= big
	elseif q >= 1 then
		p.fwd = m.distance * reach
	end
	squash(p, 0.16 * bump(t, 0.98, 0.07))
	local roar = math.clamp((t - 1.0) / 0.3, 0, 1)
	if roar > 0 and roar < 1 then
		p.yaw += math.sin(t * 70) * 0.03 * (1 - roar)
		p.pitch += math.rad(6) * math.sin(roar * math.pi)
	end
	return p
end

-- Rises into the air turning, flares at the top, floats back down.
MOVES.soar = function(t, m, h, _reach)
	local p = newPose(emerge(t))
	local air = FxKit.ease((t - 0.25) / 0.6) - FxKit.ease((t - 1.35) / 0.5)
	p.up = m.height * h * air + math.sin(t * 5) * 0.04 * h * air
	p.yaw = math.pi * 2 * FxKit.ease((t - 0.25) / 0.9)
	local flare = 1 + 0.15 * bump(t, 0.92, 0.15)
	p.sx *= flare
	p.sy *= flare
	p.sz *= flare
	return p
end

-- Climbs slowly out of the ground (no pop), rears up and roars.
MOVES.loom = function(t, _m, h, _reach)
	local p = newPose(1)
	p.up = -h * (1 - FxKit.easeOut(t / 0.95))
	p.pitch = math.rad(16) * bump(t, 1.2, 0.35)
	local roar = math.clamp((t - 1.1) / 0.6, 0, 1)
	if roar > 0 and roar < 1 then
		p.yaw = math.sin(t * 60) * 0.035 * (1 - roar)
		local s = 1 + 0.06 * math.sin(roar * math.pi)
		p.sx, p.sy, p.sz = s, s, s
	end
	return p
end

function AnimalReveal.MoveOf(animal: { [string]: any }): string
	local def = GameConfig.Animals[animal.species]
	local rarity = animal.rarity or (def and def.rarity) or "Common"
	local name = C.MoveBySpecies[animal.species] or C.MoveByRarity[rarity] or "rise"
	return if MOVES[name] and C.Moves[name] then name else "rise"
end

---------------------------------------------------------------------------------------------------------------------
-- Effects
---------------------------------------------------------------------------------------------------------------------

local function colourList(list: { { number } }): { Color3 }
	local out = {}
	for _, c in list do
		table.insert(out, FxKit.rgb(c))
	end
	return out
end

-- Rings of our own drawn images (Max, 2026-12-09: "Instead of boring circles from roblox u create an image"), in place of
-- FxKit.shock's CylinderHandleAdornment rings (polygons in one flat colour). The images are in art/vfx/rings (drawn by
-- oneshot-vfx scripts/rings/make_rings.py and make_anime_rings.py): ring_burst (five brush strokes with a crisp edge,
-- a torn inside and speed streaks), ring_glow (a soft glowing line), ring_shock (a leading edge fading inward) and
-- ring_lines (manga hit lines). A ring is: a dark partner (so it reads on a light floor or sky), a soft glow, the burst
-- ring in the ring's colour with a white-hot thin copy, and a second, later burst ring (the anime double ring); a ring
-- in the air adds the hit lines behind the animal for a moment. Flat particles on the floor, camera-facing in the air
-- (pushed back by half the animal's depth, so the body stays in front of it). From the reveal's low camera a flat ring
-- is seen almost edge-on (a thin ellipse, its torn edge lost: seen 2026-12-11), so a ring on the floor also raises a
-- low dome of torn arcs (dome_scrap, camera-facing, cut by the floor, behind the animal), as in the anime vortex test.
-- A particle's Size is half its width and the images' line sits at 0.8 of it, so Size = 1.25 x the ring's radius; a
-- scrap's band edge sits at 0.94 of it. About 6-10 particles a ring.
-- Drawn only once all four names are in VfxTextures with the ids of Max's upload (or as rbxasset preview paths in the
-- VFX chat's test place); until then the old FxKit.shock ring is drawn, so the game looks the same before the upload.
local function ringReady(): boolean
	local tex = C.RingTextures
	return tex ~= nil
		and FxKit.hasTexture(tex.burst)
		and FxKit.hasTexture(tex.glow)
		and FxKit.hasTexture(tex.shock)
		and FxKit.hasTexture(tex.lines)
		and FxKit.hasTexture(tex.scrap)
end

local function imageRing(at: Vector3, flat: boolean, r0: number, r1: number, seconds: number, main: any, hot: Color3, dark: Color3, parent: Instance, depth: number?, dome: boolean?)
	local tex = C.RingTextures
	local anchor = FxKit.anchor(CFrame.new(at), parent) -- a flat ring: `at` is already 0.05-0.1 above the floor
	local attach = FxKit.make("Attachment", {}, anchor)
	local orient = if flat then Enum.ParticleOrientation.VelocityPerpendicular else Enum.ParticleOrientation.FacingCamera
	local z = if flat then 0 else -(depth or 0) * 0.5
	-- the ring's radius over its life: out fast, then slowing (easeOut); `lag` holds it at r0 for that share of its life
	local function size(grow: number, lag: number): { any }
		local keys = {}
		for _, p in { 0, 0.08, 0.18, 0.3, 0.45, 0.65, 1 } do
			local e = FxKit.easeOut(math.clamp((p - lag) / (1 - lag), 0, 1))
			table.insert(keys, { p, 1.25 * (r0 + (r1 - r0) * e) * grow })
		end
		return keys
	end
	local function ring(texture: string, colour: any, alpha: any, le: number, bright: number, grow: number, lag: number, life: number, spin: { number }, li: number?)
		FxKit.emitter(attach, {
			texture = texture,
			color = colour,
			size = size(grow, lag),
			life = { life, life },
			speed = { 0.01, 0.01 },
			orient = orient,
			rot = { 0, 360 },
			spin = spin,
			alpha = alpha,
			le = le,
			bright = bright,
			li = li,
			z = z,
		}):Emit(1)
	end
	local still = { 0, 0 }
	ring(tex.shock, dark, { { 0, 0.35 }, { 0.4, 0.5 }, { 1, 1 } }, 0, 1, 1.03, 0, seconds, still, 0.4) -- the dark partner
	ring(tex.glow, main, { { 0, 0 }, { 0.5, 0.15 }, { 1, 1 } }, 0.3, 1.3, 1, 0, seconds, still)
	ring(tex.burst, main, { { 0, 0 }, { 0.45, 0 }, { 1, 1 } }, 0.35, 1.4, 0.98, 0, seconds, { -40, 40 })
	ring(tex.burst, hot, { { 0, 0.25 }, { 0.3, 0.45 }, { 1, 1 } }, 0.8, 1.5, 0.95, 0, seconds * 0.7, { -40, 40 })
	ring(tex.burst, main, { { 0, 1 }, { 0.22, 1 }, { 0.3, 0.15 }, { 0.75, 0.35 }, { 1, 1 } }, 0.35, 1.3, 0.8, 0.22, seconds * 1.25, { -60, 60 })
	if not flat then
		ring(tex.lines, main, { { 0, 0.15 }, { 0.5, 0.45 }, { 1, 1 } }, 0.6, 1.5, 1.25, 0, math.min(0.3, seconds * 0.6), still)
	elseif dome then
		-- the dome: torn arcs of 0.85 x the ring's radius over the floor (rotation -55..55 keeps each arc above it); each
		-- arc gets its own slice of that range, so they spread round the animal instead of piling on one side
		local function scraps(colour: any, le: number, alpha: any, count: number, li: number?)
			local keys = {}
			for _, p in { 0, 0.08, 0.18, 0.3, 0.45, 0.65, 1 } do
				table.insert(keys, { p, 0.85 * (r0 + (r1 - r0) * FxKit.easeOut(p)) / 0.94 })
			end
			-- one emitter per arc: a property changed between two Emit calls in one frame applies to both (as with an
			-- Attachment's position), so slices on one emitter all landed in the last slice
			local slice = 110 / count
			for i = 1, count do
				local lo = -55 + slice * (i - 1)
				FxKit.emitter(attach, {
					texture = tex.scrap,
					color = colour,
					size = keys,
					life = { seconds * 1.1, seconds * 1.3 }, -- the dome outlives the flat ring a little: the low camera sees it
					rot = { lo, lo + slice },
					spin = { -15, 15 },
					alpha = alpha,
					le = le,
					bright = 1.2,
					li = li,
					z = -(depth or 0) * 0.5,
				}):Emit(1)
			end
		end
		scraps(dark, 0, { { 0, 0.4 }, { 0.4, 0.6 }, { 1, 1 } }, 2, 0.4)
		scraps(main, 0.35, { { 0, 0.1 }, { 0.4, 0.25 }, { 0.75, 0.7 }, { 1, 1 } }, 4)
		scraps(hot, 0.8, { { 0, 0.3 }, { 0.2, 0.6 }, { 0.5, 1 }, { 1, 1 } }, 1)
	end
end

-- A thin ring at an impact: the image ring once the images are in, else the old adornment ring.
local function impactRing(at: Vector3, flat: boolean, toward: Vector3, r0: number, r1: number, seconds: number, pal: FxKit.Palette, parent: Instance, width: number, depth: number?)
	if ringReady() then
		imageRing(at, flat, r0, r1, seconds, pal.main, pal.hot, pal.dark, parent, depth, depth ~= nil)
	else
		FxKit.shock(if flat then CFrame.new(at + UP * 0.02) else FxKit.facing(at, toward), r0, r1, seconds, pal, parent, width)
	end
end

-- The rare sting on the move's beat (the sounds are AudioConfig's: RareLegendary .. RareCelestial, and a low boom under
-- Celestial's). Optional: without the Sfx module or an entry nothing plays.
local function sting(rarity: string)
	local module = script.Parent:FindFirstChild("Sfx")
	if not module then
		return
	end
	local ok, Sfx = pcall(require, module)
	if ok and type(Sfx) == "table" and type((Sfx :: any).play) == "function" then
		pcall((Sfx :: any).play, "Rare" .. rarity)
		if rarity == "Celestial" then
			pcall((Sfx :: any).play, "RareCelestialBoom")
		end
	end
end

-- The white puff it pops out of, and a thin ring on the ground.
local function puff(feet: Vector3, h: number, parent: Instance)
	local E = C.Emerge
	local anchor = FxKit.anchor(CFrame.new(feet + UP * h * 0.3), parent)
	local attach = FxKit.make("Attachment", {}, anchor)
	FxKit.emitter(attach, {
		texture = "puff",
		color = Color3.new(1, 1, 1),
		life = E.puff.life,
		speed = { 2 * h, 4 * h },
		spread = 180,
		drag = 4,
		rot = { 0, 360 },
		spin = { -60, 60 },
		size = { { 0, E.puff.size[1] * h }, { 0.3, E.puff.size[2] * h }, { 1, E.puff.size[2] * h * 0.6 } },
		alpha = { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } },
		le = 0.2,
		bright = 1.05,
	}):Emit(E.puff.count)
	local white = { main = Color3.new(1, 1, 1), hot = Color3.new(1, 1, 1), dark = Color3.fromRGB(200, 210, 230), accent = Color3.new(1, 1, 1), rainbow = false }
	impactRing(feet + UP * 0.06, true, UP, E.ring.from * h, E.ring.to * h, E.ring.seconds, white :: any, parent, 0.08 * h)
end

-- Layers in C.Vfx's form, each bursting from points round the animal's outline, not from its middle (seen 2026-11-30:
-- from the middle of a big animal the flames, smoke and splash were hidden inside its body). One attachment and
-- emitter per point: moving one attachment between Emit calls in the same frame puts every particle at the last point
-- (measured 2026-12-02), so the first version burst each layer from a single spot.
local function outlineLayers(layers: { any }, body: Vector3, h: number, k: number, radius: number, parent: Instance)
	local points = C.LayerPoints
	for _, layer in layers do
		local anchor = FxKit.anchor(CFrame.new(body), parent)
		local spec = {
			texture = layer.texture,
			color = colourList(layer.color),
			life = layer.life,
			speed = { layer.speed[1] * k, layer.speed[2] * k },
			spread = layer.spread,
			accel = Vector3.new(0, (layer.up or 0) * k, 0),
			drag = layer.drag or 0,
			rot = { 0, 360 },
			spin = layer.spin or { 0, 0 },
			size = { { 0, layer.size[1] * h }, { 0.25, layer.size[2] * h }, { 1, layer.size[3] * h } },
			alpha = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
			le = layer.glow or 0,
			bright = if (layer.glow or 0) > 0.5 then 1.6 else 1.05,
		}
		local turn = rng:NextNumber(0, math.pi * 2)
		local each = math.max(1, math.ceil(layer.count / points))
		for j = 1, points do
			local a = turn + (j - 1) / points * math.pi * 2
			local attach = FxKit.make("Attachment", {}, anchor)
			attach.WorldPosition = body + UP * h * (layer.y or 0) + Vector3.new(math.cos(a), 0, math.sin(a)) * radius
			FxKit.emitter(attach, spec):Emit(each)
		end
	end
end

-- The tier's own effect (Divine, Celestial): a sunburst behind the animal or a crown of stars over its head, its
-- layers, and a soft ring on the ground. `th` is the size the tier's layers are measured by (a long whale counts as
-- tall as half its length, so its sunburst is not a speck behind it).
local function tierEffect(T: any, pal: FxKit.Palette, centre: Vector3, body: Vector3, ground: Vector3, h: number, th: number, depth: number, radius: number, toward: Vector3, parent: Instance)
	local k = math.sqrt(th / 3)
	local rays = T.rays
	if rays then
		-- behind the animal: pushed back from the camera by its depth, so the body stays in front of the light
		local anchor = FxKit.anchor(CFrame.new(centre), parent)
		local attach = FxKit.make("Attachment", {}, anchor)
		local size = { { 0, rays.size[1] * th }, { 0.18, rays.size[2] * th }, { 1, rays.size[3] * th } }
		local back = -(depth * 0.5 + 0.5)
		FxKit.emitter(attach, { texture = "rays", color = FxKit.rgb(rays.dark), size = { { 0, rays.size[1] * th * 1.04 }, { 0.18, rays.size[2] * th * 1.04 }, { 1, rays.size[3] * th * 1.04 } }, life = { rays.life, rays.life }, rot = { 0, 360 }, spin = { rays.spin, rays.spin }, alpha = { { 0, 0.55 }, { 0.25, 0.7 }, { 0.5, 1 }, { 1, 1 } }, le = 0, li = 0.3, z = back - 0.05 }):Emit(1)
		FxKit.emitter(attach, { texture = "rays", color = colourList(rays.color), size = size, life = { rays.life, rays.life }, rot = { 0, 360 }, spin = { rays.spin, rays.spin }, alpha = { { 0, 0 }, { 0.35, 0.15 }, { 1, 1 } }, le = rays.glow, bright = 1.4, z = back }):Emit(1)
		FxKit.emitter(attach, { texture = "glow", color = pal.hot, size = { { 0, 0.3 * th }, { 0.2, 0.75 * th }, { 1, 0.5 * th } }, life = { rays.life * 0.6, rays.life * 0.6 }, alpha = { { 0, 0.2 }, { 0.4, 0.45 }, { 1, 1 } }, le = 1, bright = 1.2, z = back + 0.05 }):Emit(1)
	end
	local stars = T.stars
	if stars then
		-- one attachment and emitter per star (one emitter firing N times would show one star at a time), on an arc over
		-- the head, popping one after another; all of them are alive together for a moment
		local right = UP:Cross(toward)
		right = if right.Magnitude > 1e-3 then right.Unit else Vector3.new(1, 0, 0)
		local anchor = FxKit.anchor(CFrame.new(centre), parent)
		local n = stars.count
		local emitters = {}
		for i = 1, n do
			local x = (i - (n + 1) / 2) * stars.gap * th
			local lift = stars.arc * h + (body.Y - ground.Y) - 0.12 * th * math.abs(i - (n + 1) / 2)
			local attach = FxKit.make("Attachment", {}, anchor)
			attach.WorldPosition = ground + UP * lift + right * x + toward * (depth * 0.25)
			local colour = FxKit.rgb(stars.colors[(i - 1) % #stars.colors + 1])
			local s = stars.size * th * (if i == math.ceil(n / 2) then 1.35 else 1)
			emitters[i] = FxKit.emitter(attach, { texture = "star4", color = colour, size = { { 0, 0 }, { 0.15, s }, { 0.6, s * 0.85 }, { 1, 0 } }, life = { stars.life, stars.life }, rot = { 0, 0 }, spin = { 40, 40 }, alpha = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } }, le = stars.glow, bright = 1.3, z = 1 })
		end
		local order = {}
		for i = 1, n do
			order[i] = i
		end
		-- from the middle out, so the crown opens
		table.sort(order, function(a, b)
			return math.abs(a - (n + 1) / 2) < math.abs(b - (n + 1) / 2)
		end)
		local t, fired = 0, 0
		FxKit.animate(function(dt: number): boolean
			if not parent.Parent then
				return false
			end
			t += dt
			while fired < n and t >= fired * stars.every do
				fired += 1
				emitters[order[fired]]:Emit(1)
			end
			return fired < n
		end)
	end
	local motes = T.motes
	if motes then
		-- scattered through a box round the body (from six outline points they bunched into glowing lumps: draft v2) and
		-- drawn in front of it (ZOffset half its depth), so the ones inside the body still show
		local host = FxKit.host(CFrame.new(centre), Vector3.new(motes.box[1], motes.box[2], motes.box[3]) * th, parent)
		FxKit.emitter(host, {
			texture = motes.texture,
			color = colourList(motes.color),
			size = { { 0, motes.size[1] * th }, { 0.25, motes.size[2] * th }, { 1, motes.size[3] * th } },
			life = motes.life,
			speed = { motes.speed[1] * k, motes.speed[2] * k },
			spread = 25,
			accel = Vector3.new(0, motes.up * k, 0),
			drag = motes.drag,
			rot = { 0, 360 },
			spin = motes.spin or { 0, 0 },
			alpha = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
			le = motes.glow,
			bright = 1.5,
			shape = Enum.ParticleEmitterShape.Box,
			style = Enum.ParticleEmitterShapeStyle.Volume,
			z = depth * 0.5,
		}):Emit(motes.count)
	end
	if T.layers then
		outlineLayers(T.layers, body, th, k, radius, parent)
	end
	local ring = T.ring
	-- only with our ring images uploaded (an unknown texture name would draw a big default sparkle on the floor)
	if ring and ringReady() then
		local main = FxKit.rgb(ring.color)
		local r0, r1 = math.max(ring.from * th, radius * 0.6), math.max(ring.to * th, radius * 1.4)
		imageRing(ground + UP * 0.08, true, r0, r1, ring.seconds, if ring.accent then { main, FxKit.rgb(ring.accent) } else main, pal.hot, pal.dark, parent, depth, true)
		-- a soft pool of the tier's light on the floor under it (ground_pool), the top tiers' ground anchor
		local tex = C.RingTextures
		if FxKit.hasTexture(tex.pool) then
			local anchor = FxKit.anchor(CFrame.new(ground + UP * 0.06), parent)
			FxKit.emitter(FxKit.make("Attachment", {}, anchor), {
				texture = tex.pool,
				color = main,
				size = { { 0, r0 * 1.25 }, { 0.25, r1 * 0.9 }, { 1, r1 * 1.05 } },
				life = { ring.seconds * 1.6, ring.seconds * 1.6 },
				speed = { 0.01, 0.01 },
				orient = Enum.ParticleOrientation.VelocityPerpendicular,
				alpha = { { 0, 0.3 }, { 0.3, 0.45 }, { 1, 1 } },
				le = 0.5,
				bright = 1.2,
			}):Emit(1)
		end
	end
end

-- The basic effect of a Legendary, Mythic, Secret, Divine or Celestial animal, on its move's beat. `body` is where the
-- animal's feet are at that moment (in the air for the Phoenix), `ground` the floor under it, `reach` its longest side.
local function rareEffect(animal: { [string]: any }, rarity: string, body: Vector3, ground: Vector3, h: number, reach: number, radius: number, toward: Vector3, parent: Instance, screen: boolean)
	local R = C.Rarity[rarity]
	if not R then
		return
	end
	local pal = FxKit.palette(R)
	local centre = body + UP * h * 0.5
	sting(rarity)
	local k = math.sqrt(h / 3) -- speeds grow with the square root of the size
	-- the rarity's flash and sparkles (the references: a gold flash for Legendary, pink for Mythic); the flash is small
	-- and ahead of the face, so the animal stays clean (vault: VFX Readability and Value); the top tiers' is bigger
	local flash = R.flash or 1
	if screen then
		FxKit.screen().flash(pal.main:Lerp(Color3.new(1, 1, 1), 0.35), 0.35, R.screen)
	end
	local star = 1 + (flash - 1) * 0.5 -- the star grows by half as much: a big star hid a small animal (2026-12-07)
	-- both grow with the animal (2026-12-07, Max: "raise the caps"; the star was capped at 3 studs and the sparkles'
	-- scale at 1.6, so a giant's were specks): the star stays a share of its height, the sparkles follow the square root
	-- of its size up to C.Sparkles.knee and its height beyond, so animals under about 7.7 studs tall are unchanged
	FxKit.flash(centre + toward * reach * 0.5, pal, h * C.FlashSize * star, parent)
	local knee = C.Sparkles.knee or 1.6
	local sparkle = math.max(k, 0.7)
	if sparkle > knee then
		sparkle = knee * (sparkle / knee) ^ 2
	end
	-- a giant's body is deep: from its middle most sparkles stayed inside it (seen 2026-12-07 on a 43-stud Gulper), so
	-- above the knee the burst moves out to the front of the body, all the way at twice the knee (about 15 studs tall)
	local ahead = math.clamp((sparkle - knee) / knee, 0, 1)
	FxKit.burst(centre + toward * reach * 0.5 * ahead, pal, R.sparkles or C.Sparkles.count, sparkle, parent, toward)
	-- the tier's own effect (Divine, Celestial)
	local T = C.Tier and C.Tier[rarity]
	if T then
		-- depth: its longest side, as a long animal may point at the camera when it faces the viewer
		tierEffect(T, pal, centre, body, ground, h, math.max(h, reach * (C.TierGrow or 0)), reach, radius, toward, parent)
	end
	-- the animal's own layers
	local recipe = C.Vfx[animal.species]
	if not recipe then
		return
	end
	outlineLayers(recipe.layers, body, h, k, radius, parent)
	local ring = recipe.ring
	if ring then
		local rp = FxKit.palette({ main = ring.color, hot = { 255, 255, 255 }, dark = R.dark, accent = ring.color })
		local r0, r1 = ring.from * h, ring.to * h
		if ring.flat then
			-- round the animal's footprint: by height alone a long, low animal's ring stayed under its body
			r0, r1 = math.max(r0, radius * 0.6), math.max(r1, radius * 1.4)
		else
			r1 = math.max(r1, reach * 0.6) -- round the whole animal, wings and tail too
		end
		impactRing(if ring.flat then ground + UP * 0.08 else centre, ring.flat == true, toward, r0, r1, ring.seconds, rp, parent, 0.1 * h, reach)
	end
	if recipe.shake then
		FxKit.shake(recipe.shake)
	end
end

---------------------------------------------------------------------------------------------------------------------
-- Play
---------------------------------------------------------------------------------------------------------------------

export type Handle = { seconds: number, move: string, Stop: () -> () }

function AnimalReveal.Play(target: Instance, animal: { [string]: any }, feet: Vector3, opts: { [string]: any }?): Handle
	local o = opts or {}
	local name = AnimalReveal.MoveOf(animal)
	local m = C.Moves[name]
	local move = MOVES[name]
	local handle: Handle = { seconds = m.seconds, move = name, Stop = function() end }
	local pose = poser(target)
	if not pose then
		return handle
	end
	local def = GameConfig.Animals[animal.species]
	local rarity = animal.rarity or (def and def.rarity) or "Common"
	local size = pose.size
	local h = size.Y
	local reach = math.max(size.X, size.Y, size.Z)
	local toward: Vector3 = o.toward or Vector3.new(0, 0, -1)
	if not o.toward then
		local camera = Workspace.CurrentCamera
		if camera then
			local d = camera.CFrame.Position - feet
			d = Vector3.new(d.X, 0, d.Z)
			if d.Magnitude > 1e-3 then
				toward = d.Unit
			end
		end
	end
	local right = UP:Cross(toward)
	right = if right.Magnitude > 1e-3 then right.Unit else Vector3.new(1, 0, 0)
	local group = FxKit.group("Reveal_" .. tostring(animal.species), m.seconds + 3, true) :: Model
	local rare = C.RareRarities[rarity] == true

	local function place(p: Pose)
		local rot = CFrame.fromAxisAngle(UP, p.yaw) * CFrame.fromAxisAngle(right, -p.pitch) * CFrame.fromAxisAngle(toward, p.roll)
		local base = feet + UP * p.up + toward * p.fwd
		local centre = base + rot:VectorToWorldSpace(UP * (h * p.sy * 0.5))
		pose.set(CFrame.new(centre) * rot * pose.rotation, Vector3.new(p.sx, p.sy, p.sz))
	end

	puff(feet, h, group)
	place(move(0, m, h, reach))

	local I = C.Idle
	local final = move(m.seconds, m, h, reach)
	local t = 0
	local hit = false
	local stopped = false
	handle.Stop = function()
		stopped = true
	end
	FxKit.animate(function(dt: number): boolean
		if stopped or not pose.alive() then
			return false
		end
		t += dt
		if t < m.seconds then
			place(move(t, m, h, reach))
		else
			if o.idle == false then
				place(final)
				return false
			end
			-- idle: breathe and sway round the move's last pose
			local i = t - m.seconds
			local p = table.clone(final)
			local b = math.sin(i * I.rate)
			p.sy *= 1 + I.breathe * b
			p.sx *= 1 - I.breathe * 0.5 * b
			p.sz *= 1 - I.breathe * 0.5 * b
			p.yaw += math.rad(I.sway) * math.sin(i * I.swayRate)
			place(p)
		end
		if not hit and t >= m.impact then
			hit = true
			if rare then
				-- where the animal is on the beat: in the air for a soar, forward after a charge or a leap
				local now = move(math.min(t, m.seconds), m, h, reach)
				local body = feet + UP * math.max(0, now.up) + toward * now.fwd
				local radius = math.max(size.X, size.Z) * 0.5 * C.LayerRadius
				-- the full-screen flash only when the player has not turned FLASHING EFFECTS off (Settings, round 30)
				local player = Players.LocalPlayer
				local flashing = player ~= nil and player:GetAttribute("Setting_FlashingEffects") ~= false
				rareEffect(animal, rarity, body, feet + toward * now.fwd, h, reach, radius, toward, group, o.screen ~= false and flashing)
			end
		end
		return true
	end)
	return handle
end

return AnimalReveal
