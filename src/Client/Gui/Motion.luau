--!strict
-- Dig for Animals: Gui/Motion
-- Install: StarterPlayerScripts/Client/Gui/Motion (ModuleScript)
--
-- Every animation of the GUI drafts goes through this module (round 13, 2026-12-02; the
-- roblox-ui-builder rule "all UI tweens go through one motion module with named tokens").
--
--   Motion.tween(target, "press", goal)  a short property tween with a named token (TweenService)
--   Motion.run(fn, owner?)                a clock-driven animation: fn(t, dt) every frame from t = 0
--                                         until it returns true (or its owner leaves the game)
--   Motion.idle(owner, fn)                a loop that only runs while owner is shown: its Visible,
--                                         its ancestors' and its ScreenGui's Enabled (idle UI costs nothing)
--   Motion.burst(layer, at, opts)         dirt clods thrown from a point, with dust puffs
--   Motion.ease(a, style, direction)      Roblox's own easing curves (TweenService:GetValue)
--   Motion.reduced()                      true under Reduced Motion: callers swap movement for fades
--
-- One Heartbeat connection drives every run and idle loop; it disconnects when none are left.
-- The clock can be frozen and moved by hand, so the preview can capture any moment of an
-- animation exactly: Motion.freeze(true), then Motion.seek(seconds).
-- Values (times, scales, distances) live in Theme.Motion; nothing here hard-codes a panel.
-- Status: draft, run in the UI preview place only (frozen-clock captures); not yet played on a phone.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Assets = require(script.Parent.Assets)

local Motion = {}

-- Named tweens: { seconds, style, direction }. Exits are faster than entrances and never overshoot.
Motion.Tokens = {
	hover = { 0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out },
	press = { 0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out },
	release = { 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out },
	toggle = { 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out },
	fill = { 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out },
	fade = { 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out },
	pop = { 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out },
	exit = { 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In },
} :: { [string]: { any } }

---------------------------------------------------------------------------
-- reduced motion
---------------------------------------------------------------------------

local override: boolean? = nil

-- The player's own setting (Settings screen) wins over the platform's.
function Motion.setReduced(value: boolean?)
	override = value
end

function Motion.reduced(): boolean
	if override ~= nil then
		return override
	end
	local ok, value = pcall(function()
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

---------------------------------------------------------------------------
-- tweens and easing
---------------------------------------------------------------------------

function Motion.tween(target: Instance, token: string, goal: { [string]: any }): Tween
	local t = Motion.Tokens[token] or Motion.Tokens.fade
	local tw = TweenService:Create(target, TweenInfo.new(t[1], t[2], t[3]), goal)
	tw:Play()
	return tw
end

function Motion.ease(alpha: number, style: Enum.EasingStyle, direction: Enum.EasingDirection): number
	return TweenService:GetValue(math.clamp(alpha, 0, 1), style, direction)
end

-- 0 -> 1 -> 0 over 0..1 (a hump), for glints and pulses
function Motion.hump(u: number): number
	if u <= 0 or u >= 1 then
		return 0
	end
	return math.sin(math.pi * u)
end

---------------------------------------------------------------------------
-- the clock and the runners
---------------------------------------------------------------------------

type Runner = {
	fn: (number, number) -> boolean?,
	owner: Instance?,
	start: number,
	last: number,
	idle: boolean,
	stopped: boolean,
}

export type Handle = { stop: () -> () }

local runners: { Runner } = {}
local connection: RBXScriptConnection? = nil
local frozen = false
local clock = 0 -- seconds; advances by Heartbeat's dt unless frozen

function Motion.now(): number
	return clock
end

-- Shown on screen: Visible all the way up, and its ScreenGui enabled.
local function shown(owner: Instance): boolean
	local node: Instance? = owner
	while node do
		if node:IsA("GuiObject") then
			if not node.Visible then
				return false
			end
		elseif node:IsA("ScreenGui") then
			return node.Enabled
		elseif node:IsA("LayerCollector") then
			return node.Enabled
		end
		node = node.Parent
	end
	return false
end

local function step(dt: number)
	local i = 1
	while i <= #runners do
		local r = runners[i]
		local alive = not r.stopped and (r.owner == nil or (r.owner :: Instance):IsDescendantOf(game))
		if alive then
			if r.idle then
				if shown(r.owner :: Instance) then
					local ok, err = pcall(r.fn, clock - r.start, clock - r.last)
					if not ok then
						warn("[Motion] idle loop stopped:", err)
						r.stopped = true
					end
				end
				r.last = clock
			else
				local ok, finished = pcall(r.fn, clock - r.start, clock - r.last)
				r.last = clock
				if not ok then
					warn("[Motion] animation stopped:", finished)
					r.stopped = true
				elseif finished == true then
					r.stopped = true
				end
			end
		else
			r.stopped = true
		end
		if r.stopped then
			table.remove(runners, i)
		else
			i += 1
		end
	end
	if #runners == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end

local function ensure()
	if connection == nil and not frozen then
		connection = RunService.Heartbeat:Connect(function(dt)
			clock += dt
			step(dt)
		end)
	end
end

local function add(r: Runner): Handle
	table.insert(runners, r)
	ensure()
	return {
		stop = function()
			r.stopped = true
		end,
	}
end

-- A one-off animation: fn(t, dt) every frame from t = 0 until it returns true.
function Motion.run(fn: (number, number) -> boolean?, owner: Instance?): Handle
	local r: Runner = { fn = fn, owner = owner, start = clock, last = clock, idle = false, stopped = false }
	local handle = add(r)
	-- draw the first frame now, so nothing flashes at its end state for a frame
	local ok, finished = pcall(fn, 0, 0)
	if not ok then
		warn("[Motion] animation stopped:", finished)
		r.stopped = true
	elseif finished == true then
		r.stopped = true
	end
	return handle
end

-- A loop that runs only while owner is shown; t keeps counting while it is hidden.
function Motion.idle(owner: Instance, fn: (number, number) -> ()): Handle
	return add({ fn = fn :: any, owner = owner, start = clock, last = clock, idle = true, stopped = false })
end

-- Preview only: stop real time; seek moves the clock by hand and steps everything once.
function Motion.freeze(on: boolean)
	frozen = on
	if on and connection then
		connection:Disconnect()
		connection = nil
	elseif not on then
		ensure()
	end
end

function Motion.seek(seconds: number)
	local dt = seconds - clock
	clock = seconds
	step(dt)
end

function Motion.isFrozen(): boolean
	return frozen
end

---------------------------------------------------------------------------
-- dirt bursts
---------------------------------------------------------------------------

export type BurstOpts = {
	count: number?, -- clods
	spread: number?, -- width of the line they leave from (units)
	up: number?, -- launch speed upwards (units a second)
	side: number?, -- sideways speed (units a second)
	size: number?, -- clod size (units)
	life: number?, -- seconds
	gravity: number?, -- units a second squared
	puffs: number?, -- dust puffs
	zIndex: number?,
	seed: number?,
	color: Color3?, -- dust colour
	images: { string }?, -- what is thrown (dirt clods unless given; gems for big rewards)
}

-- Round 22c (Max: "When u press the dig button many times the dirt piles up and can cause lagging"): one layer holds
-- at most MAX_LIVE clods and puffs at a time, so a burst on a busy layer throws only what is left of the room (none
-- when it is full); and with the clock running, a real-time timer clears a burst even if its animation stalls.
local MAX_LIVE = 24 -- the biggest single burst is PERFECT's 18 gems and 2 puffs
local LIVE: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any

-- Throws dirt clods up from a point (in layer's own units) and lets them fall and fade, with a
-- few dust puffs. layer is a see-through frame that does not take input. No-op under Reduced Motion.
function Motion.burst(layer: GuiObject, at: Vector2, opts: BurstOpts?): Handle?
	if Motion.reduced() then
		return nil
	end
	local o: BurstOpts = opts or {}
	local room = MAX_LIVE - (LIVE[layer] or 0)
	local count = math.min(o.count or 12, room)
	if count <= 0 then
		return nil
	end
	local puffCount = math.clamp(room - count, 0, o.puffs or 3)
	LIVE[layer] = (LIVE[layer] or 0) + count + puffCount
	local spread = o.spread or 200
	local up = o.up or 420
	local side = o.side or 260
	local size = o.size or 30
	local life = o.life or 0.65
	local gravity = o.gravity or 1500
	local z = o.zIndex or 40
	local rnd = Random.new(o.seed or math.floor(os.clock() * 1000))
	local clods = {}
	for i = 1, count do
		local s = size * rnd:NextNumber(0.6, 1.25)
		local image = Instance.new("ImageLabel")
		image.Name = "Clod"
		image.BackgroundTransparency = 1
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.Size = UDim2.fromOffset(s, s)
		image.ZIndex = z
		image.ScaleType = Enum.ScaleType.Fit
		local pool = o.images
		Assets.Apply(image, if pool and #pool > 0 then pool[(i - 1) % #pool + 1] else "decor_clod" .. tostring((i % 3) + 1))
		local x0 = at.X + rnd:NextNumber(-0.5, 0.5) * spread
		local dir = if spread > 0 then (x0 - at.X) / (spread * 0.5) else rnd:NextNumber(-1, 1)
		clods[i] = {
			image = image,
			x0 = x0,
			y0 = at.Y + rnd:NextNumber(-6, 6),
			vx = dir * side * rnd:NextNumber(0.5, 1.2) + rnd:NextNumber(-40, 40),
			vy = -up * rnd:NextNumber(0.6, 1.15),
			spin = rnd:NextNumber(-420, 420),
			delay = rnd:NextNumber(0, 0.06),
		}
		image.Parent = layer
	end
	local puffs = {}
	for i = 1, puffCount do
		local image = Instance.new("ImageLabel")
		image.Name = "Puff"
		image.BackgroundTransparency = 1
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.ImageColor3 = o.color or Color3.fromRGB(214, 176, 132)
		image.ZIndex = z - 1
		Assets.Apply(image, "glow")
		puffs[i] = { image = image, x = at.X + (i - (puffCount + 1) / 2) * spread * 0.32, s = rnd:NextNumber(0.8, 1.2) }
		image.Parent = layer
	end
	-- clears the burst once: at the end of its animation, or on the timer
	local done = false
	local function finish()
		if done then
			return
		end
		done = true
		for _, c in clods do
			c.image:Destroy()
		end
		for _, p in puffs do
			p.image:Destroy()
		end
		LIVE[layer] = math.max((LIVE[layer] or 0) - count - puffCount, 0)
	end
	if not frozen then
		task.delay(life + 1, finish)
	end
	return Motion.run(function(t)
		for _, c in clods do
			local tt = math.max(t - c.delay, 0)
			c.image.Position = UDim2.fromOffset(c.x0 + c.vx * tt, c.y0 + c.vy * tt + 0.5 * gravity * tt * tt)
			c.image.Rotation = c.spin * tt
			c.image.ImageTransparency = math.clamp((tt - life * 0.6) / (life * 0.4), 0, 1)
		end
		for _, p in puffs do
			local a = math.clamp(t / (life * 0.8), 0, 1)
			local s = (60 + 160 * Motion.ease(a, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)) * p.s
			p.image.Size = UDim2.fromOffset(s, s * 0.7)
			p.image.Position = UDim2.fromOffset(p.x, at.Y - s * 0.12)
			p.image.ImageTransparency = 0.35 + 0.65 * a
		end
		if t >= life + 0.08 then
			finish()
			return true
		end
		return false
	end, layer)
end

---------------------------------------------------------------------------
-- the collect flight (round 13, part 2)
---------------------------------------------------------------------------

export type FlyOpts = {
	layer: GuiObject, -- a see-through full-screen frame above the HUD (screen pixels, no UIScale)
	from: Vector2, -- where the sprites start (absolute screen pixels)
	target: GuiObject, -- what they fly to (read live every frame, so it may move)
	image: string, -- Assets name of the sprite
	count: number?, -- sprites (at most 4: the library's cash stream cap)
	size: number?, -- sprite size in pixels
	onLand: ((index: number, count: number) -> ())?, -- one call per landing (update the count, bump the icon)
	seed: number?,
}

-- Rewards fly to their counter on the HUD, after the RobloxDev UI library's "+1 Miner Evolution"
-- collect flight: each sprite fades in and scatters upwards (0.38 s Quart Out) while it grows
-- (0.32 s Back Out), leaves at 0.42 s + 0.16 s per sprite, flies a quadratic Bezier arc
-- (0.55 s Cubic Out) to the target and lands there (onLand: the game updates the count and bumps
-- the icon 1.25x and the value 1.08x). Under Reduced Motion every landing happens at once.
function Motion.fly(o: FlyOpts): Handle?
	local count = math.clamp(o.count or 4, 1, 4)
	if Motion.reduced() then
		for i = 1, count do
			if o.onLand then
				o.onLand(i, count)
			end
		end
		return nil
	end
	local size = o.size or 54
	local rnd = Random.new(o.seed or 7)
	local origin = o.layer.AbsolutePosition
	local sprites = {}
	for i = 1, count do
		local image = Instance.new("ImageLabel")
		image.Name = "Fly"
		image.BackgroundTransparency = 1
		image.AnchorPoint = Vector2.new(0.5, 0.5)
		image.ScaleType = Enum.ScaleType.Fit
		image.ZIndex = 50
		image.Size = UDim2.fromOffset(0, 0)
		Assets.Apply(image, o.image)
		image.Parent = o.layer
		local start = o.from - origin + Vector2.new(rnd:NextNumber(-12, 12), rnd:NextNumber(-12, 12))
		local spread = (i - (count + 1) / 2) * size * 0.9
		sprites[i] = {
			image = image,
			start = start,
			scatter = start + Vector2.new(spread + rnd:NextNumber(-14, 14), -size * rnd:NextNumber(0.9, 1.5)),
			leave = 0.42 + 0.16 * (i - 1),
			landed = false,
		}
	end
	local last = 0.42 + 0.16 * (count - 1) + 0.55
	return Motion.run(function(t)
		local to = o.target.AbsolutePosition + o.target.AbsoluteSize / 2 - o.layer.AbsolutePosition
		for i, sp in sprites do
			if not sp.landed then
				local grow = Motion.ease(t / 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				local pos: Vector2
				local scale = grow
				if t < sp.leave then
					local e = Motion.ease(t / 0.38, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
					pos = sp.start:Lerp(sp.scatter, e)
					sp.image.ImageTransparency = 1 - math.clamp(t / 0.12, 0, 1)
				else
					local u = Motion.ease((t - sp.leave) / 0.55, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
					local p0, p2 = sp.scatter, to
					local p1 = (p0 + p2) / 2 + Vector2.new(0, -math.max(80, (p0 - p2).Magnitude * 0.35))
					pos = p0:Lerp(p1, u):Lerp(p1:Lerp(p2, u), u)
					scale = 1 - 0.4 * u
					if t - sp.leave >= 0.55 then
						sp.landed = true
						sp.image:Destroy()
						if o.onLand then
							o.onLand(i, count)
						end
					end
				end
				if not sp.landed then
					sp.image.Position = UDim2.fromOffset(pos.X, pos.Y)
					sp.image.Size = UDim2.fromOffset(size * scale, size * scale)
				end
			end
		end
		return t >= last
	end, o.layer)
end

-- A counter's pop when something lands on it: target grows to `peak` and settles (0.22 s).
function Motion.bump(target: GuiObject, peak: number): Handle?
	if Motion.reduced() then
		return nil
	end
	local scale = target:FindFirstChild("Bump") :: UIScale?
	if not scale then
		local made = Instance.new("UIScale")
		made.Name = "Bump"
		made.Parent = target
		scale = made
	end
	local s = scale :: UIScale
	return Motion.run(function(t)
		local u = math.clamp(t / 0.22, 0, 1)
		s.Scale = 1 + (peak - 1) * (1 - Motion.ease(u, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		return u >= 1
	end, target)
end

return Motion
