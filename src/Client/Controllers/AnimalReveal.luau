--!strict
-- Dig for Animals: AnimalReveal (client)
-- Install: StarterPlayerScripts/Client/Controllers/AnimalReveal (ModuleScript)
--
-- A caught animal shows itself (Max, 2026-11-30, from three recordings of another game's catch reveal): it pops out
-- of a white puff, does its OWN move (AnimalRevealConfig.MoveBySpecies: the T-Rex leaps at the camera and lands, the
-- Phoenix soars and flares, the Core Dragon climbs out of the ground and roars ...), then breathes and sways until it
-- is taken away. Legendary, Mythic and Secret animals add a BASIC effect on the move's beat: the rarity's flash and
-- sparkles plus a few layers that show the animal (AnimalRevealConfig.Vfx). Commons get the puff only.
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
-- rare effects seen on frozen frames. Not seen: wiggle, a model of many parts, the shaft, a phone. Not wired in.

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
	FxKit.shock(CFrame.new(feet + UP * 0.08), E.ring.from * h, E.ring.to * h, E.ring.seconds, white, parent, 0.08 * h)
end

-- The basic effect of a Legendary, Mythic or Secret animal, on its move's beat. `body` is where the animal's feet are
-- at that moment (in the air for the Phoenix), `ground` the floor under it, `reach` its longest side.
local function rareEffect(animal: { [string]: any }, rarity: string, body: Vector3, ground: Vector3, h: number, reach: number, radius: number, toward: Vector3, parent: Instance, screen: boolean)
	local R = C.Rarity[rarity]
	if not R then
		return
	end
	local pal = FxKit.palette(R)
	local centre = body + UP * h * 0.5
	local k = math.sqrt(h / 3) -- speeds grow with the square root of the size
	-- the rarity's flash and sparkles (the references: a gold flash for Legendary, pink for Mythic); the flash is small
	-- and ahead of the face, so the animal stays clean (vault: VFX Readability and Value)
	if screen then
		FxKit.screen().flash(pal.main:Lerp(Color3.new(1, 1, 1), 0.35), 0.35, R.screen)
	end
	FxKit.flash(centre + toward * reach * 0.5, pal, math.min(3, h * C.FlashSize), parent)
	FxKit.burst(centre, pal, C.Sparkles.count, math.clamp(k, 0.7, 1.6), parent, toward)
	-- the animal's own layers
	local recipe = C.Vfx[animal.species]
	if not recipe then
		return
	end
	-- Each layer bursts from points round the animal's outline, not from its middle (seen 2026-11-30: from the middle
	-- of a big animal the flames, smoke and splash were hidden inside its body). One attachment and emitter per point:
	-- moving one attachment between Emit calls in the same frame puts every particle at the last point (measured
	-- 2026-12-02), so the first version burst each layer from a single spot.
	local points = C.LayerPoints
	for _, layer in recipe.layers do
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
	local ring = recipe.ring
	if ring then
		local rp = FxKit.palette({ main = ring.color, hot = { 255, 255, 255 }, dark = R.dark, accent = ring.color })
		local frame = if ring.flat then CFrame.new(ground + UP * 0.1) else FxKit.facing(centre, toward)
		FxKit.shock(frame, ring.from * h, ring.to * h, ring.seconds, rp, parent, 0.1 * h)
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
				rareEffect(animal, rarity, body, feet + toward * now.fwd, h, reach, radius, toward, group, o.screen ~= false)
			end
		end
		return true
	end)
	return handle
end

return AnimalReveal
