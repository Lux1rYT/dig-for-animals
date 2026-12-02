--!strict
-- Dig for Animals: ShovelController (client)
-- Install: StarterPlayerScripts/Client/Controllers/ShovelController (ModuleScript)
--
-- Shows every player's best shovel in their right hand and swings it when they dig. Purely cosmetic: the tier
-- comes from the server-owned ShovelTier attribute and nothing here changes an outcome. Each client builds the
-- shovels for all players itself, so nothing extra is replicated. The models are the stud shovels of 2026-12-02:
-- one Model per GameConfig.Shovels id, built on this client from ReplicatedStorage.<ArtConfig.Shovels.package>
-- (ShovelBuild and one Data module per id) the first time an id is needed, and kept in
-- ReplicatedStorage.<ArtConfig.Shovels.folder>. When the package or a model is missing the player holds nothing.
-- Dig effects (ground hits, power strikes, swing bursts) only run when switched on in ArtConfig.DigFx; all are off.
-- The old per-tier auras (ShovelFxConfig) only run when ArtConfig.Shovels.auras is on; it is off for the new models.
-- The arm pose is kept alive (tend) and the shovel fitted to each character's size (fit): 2026-12-02.
-- Status (2026-12-02, long shovels): run in a dev place with the Part-built shovels: models built on the client
-- (only the ones needed), the arm pose kept after the character's Animate script stopped it, the fit by sliding on
-- a height-0.9 avatar (tip 0.20 and 0.14 studs above the feet at tiers 1 and 24), tier 24 with its floating pieces
-- turning, no effects. Reviewed, not run: the forward swing in this controller (its frames were checked by hand
-- with the same formula), two players, a phone. Before that: run in Studio (2026-11-26) with the old short models.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local ArtConfig = require(GameShared:WaitForChild("ArtConfig")) :: any
local ShovelStrike = require(script.Parent.ShovelStrike)
local ShovelFx = require(script.Parent.ShovelFx)
local FxConfig = require(GameShared:WaitForChild("ShovelFxConfig")) :: any

local ShovelController = {}

-- Set by DiveController: called when the local player's power strike lands (camera shake, flash, sound). Only
-- used while ArtConfig.DigFx.powerStrikes is on.
ShovelController.OnPower = nil :: ((Color3) -> ())?

type Held = {
	model: Model, weld: Weld, base: CFrame, tier: number, swingAt: number, swinging: boolean, emitters: { ParticleEmitter },
	track: AnimationTrack?, floats: { { weld: Weld, base: CFrame, phase: number } }, axis: CFrame, swings: number,
	power: boolean, rig: ShovelFx.Rig?,
	-- for keeping the pose: whose hand it is in, the hand's tool frame, when to look next, and whether the shovel has
	-- been fitted to this character's size since the arm was last raised
	character: Model, hand: BasePart, at: CFrame, checkAt: number, fitted: boolean,
}

local A = ArtConfig.Shovels
local S = ArtConfig.Strikes
local D = ArtConfig.DigFx
local held: { [Player]: Held } = {}
local equipCount: { [Player]: number } = {} -- the newest equip call for a player wins (building a model can wait)
local shovelBuild: any = nil

-- The model for one shovel id. A Model already in ReplicatedStorage.<A.folder> under that id is used as it is;
-- otherwise this client builds it from the shovel's Data module and keeps it there for the next time.
local function templateFor(id: string): Model?
	local folder = ReplicatedStorage:FindFirstChild(A.folder)
	local found = folder and folder:FindFirstChild(id)
	if found and found:IsA("Model") then
		return found
	end
	local package = ReplicatedStorage:WaitForChild(A.package, 10)
	-- the wait can let another call build the same shovel first
	folder = ReplicatedStorage:FindFirstChild(A.folder)
	found = folder and folder:FindFirstChild(id)
	if found and found:IsA("Model") then
		return found
	end
	local data = package and package:FindFirstChild("Data")
	local module = data and data:FindFirstChild(id)
	local builder = package and package:FindFirstChild("ShovelBuild")
	if not module or not module:IsA("ModuleScript") or not builder or not builder:IsA("ModuleScript") then
		return nil
	end
	local ok, result = pcall(function(): any
		shovelBuild = shovelBuild or (require :: any)(builder)
		return shovelBuild.build((require :: any)(module))
	end)
	if not ok or typeof(result) ~= "Instance" or not result:IsA("Model") then
		warn(`[ShovelController] could not build the shovel {id}: {tostring(result)}`)
		return nil
	end
	if not folder then
		local made = Instance.new("Folder")
		made.Name = A.folder
		made.Parent = ReplicatedStorage
		folder = made
	end
	result.Parent = folder
	return result
end

local function drop(player: Player)
	local entry = held[player]
	if entry then
		if entry.track then
			entry.track:Stop(0.1)
		end
		if entry.rig then
			entry.rig:Destroy()
		end
		entry.model:Destroy()
		held[player] = nil
	end
end

-- Raises the right arm with the character's own stock "tool held" pose: the Animation object that every
-- character's Animate script carries, so no asset id is written here. Returns nil when a character has none.
local function raiseArm(character: Model): AnimationTrack?
	local animate = character:FindFirstChild("Animate")
	local slot = animate and animate:FindFirstChild("toolnone")
	local animation = slot and slot:FindFirstChildOfClass("Animation")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animation or not animator then
		return nil
	end
	local ok, track = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	if not ok or not track then
		return nil
	end
	track.Priority = Enum.AnimationPriority.Action
	track.Looped = true
	track:Play(0.15)
	return track
end

-- Where the shovel's grip frame (up = toward the top of the handle, front = the blade's face) sits in the hand.
-- With the arm raised it lies on the hand's tool frame, which stands the shovel upright in front of the body; with
-- the arm hanging it lies along the arm instead, blade down.
local function poseFor(at: CFrame, raised: boolean): CFrame
	if raised then
		return at * CFrame.Angles(math.rad(-A.holdPitch), 0, 0) * CFrame.new(0, -A.holdShift, 0)
	end
	return CFrame.new(at.Position) * CFrame.Angles(math.rad(-A.hangPitch), 0, 0) * CFrame.new(0, -A.hangShift, 0)
end

-- Characters come in many sizes and the shovels are long: on a small character the hand is lower and the tip would
-- sink into the ground. Slides the shovel up through the hand (never down) until its tip clears the level of the
-- feet, so the hand ends up a little lower on the handle. Leaning it instead would swing the blade into the legs.
local function fit(entry: Held)
	local humanoid = entry.character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	local body = entry.model.PrimaryPart
	local tip = body and body:FindFirstChild("Tip")
	if not humanoid or not root or not tip or not tip:IsA("Attachment") then
		return
	end
	local legs = if humanoid.RigType == Enum.HumanoidRigType.R6 then 2 else 0
	local feet = root.Position.Y - root.Size.Y / 2 - humanoid.HipHeight - legs
	local base = poseFor(entry.at, entry.track ~= nil)
	local grip = entry.hand.CFrame * base * entry.axis:Inverse() -- where the shovel's Body would be
	local short = feet + A.tipClear - (grip * tip.CFrame).Position.Y
	if short > 0 then
		local slide = math.min(short / math.max(grip.UpVector.Y, 0.3), A.fitSlide)
		base = base * entry.axis:Inverse() * CFrame.new(0, slide, 0) * entry.axis
	end
	entry.base = base
	if not entry.swinging then
		entry.weld.C0 = base
	end
end

-- Keeps the arm raised and the shovel fitted. The character's own Animate script stops every playing track when it
-- starts, which can be just after the shovel was put in the hand, and its toolnone slot can arrive late.
local function tend(entry: Held)
	local track = entry.track
	if track and track.IsPlaying and track.Length > 0 and not track.Looped then
		track.Looped = true -- set before the animation had loaded, the flag is overwritten by the asset's own
	end
	if not track or not track.IsPlaying then
		local again = raiseArm(entry.character)
		if again or track then
			-- the pose came (back), or is gone for good: lay the shovel in the hand for the arm as it now is
			if track then
				track:Destroy()
			end
			entry.track = again
			entry.fitted = false
			entry.base = poseFor(entry.at, again ~= nil)
			if not entry.swinging then
				entry.weld.C0 = entry.base
			end
		end
		track = again
	end
	if not entry.fitted and not entry.swinging and (not track or track.WeightCurrent >= 0.99) then
		entry.fitted = true
		fit(entry)
	end
end

-- The hand and the frame in it that a held tool sits in. R15 first; R6 as a fallback.
local function handOf(character: Model): (BasePart?, CFrame)
	local hand = character:FindFirstChild("RightHand")
	if hand and hand:IsA("BasePart") then
		local grip = hand:FindFirstChild("RightGripAttachment")
		return hand, if grip and grip:IsA("Attachment") then grip.CFrame else CFrame.new(0, -0.16, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	end
	local arm = character:FindFirstChild("Right Arm")
	if arm and arm:IsA("BasePart") then
		return arm, CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(-90), 0, 0)
	end
	return nil, CFrame.new()
end

local function equip(player: Player)
	drop(player)
	local ticket = (equipCount[player] or 0) + 1
	equipCount[player] = ticket
	local character = player.Character
	local tier = player:GetAttribute("ShovelTier")
	local def = GameConfig.Shovels[if type(tier) == "number" then tier else 1]
	local template = if character and def then templateFor(def.id) else nil
	-- templateFor may have waited for the shovel package: a newer call for this player wins
	if not character or not template or equipCount[player] ~= ticket or player.Character ~= character then
		return
	end
	local hand, at = handOf(character)
	if not hand then
		return
	end
	local model = template:Clone()
	local body = model.PrimaryPart
	local grip = body and body:FindFirstChild("Grip")
	if not body or not grip or not grip:IsA("Attachment") then
		model:Destroy()
		return
	end
	local floats = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			-- Floating pieces (star-metal cubes, prism shards, the halo) circle the handle; see the frame loop.
			local joint = d:GetAttribute("Float") and d:FindFirstChildOfClass("Weld")
			if joint then
				table.insert(floats, { weld = joint, base = joint.C0, phase = #floats * 1.7 })
			end
		end
	end
	-- The pose is looked after from here on by tend (frame loop): the arm raised again when its pose stops, and the
	-- lean fitted to this character's size once the arm is up.
	local track = raiseArm(character)
	local base = poseFor(at, track ~= nil)
	local weld = Instance.new("Weld")
	weld.Name = "ShovelGrip"
	weld.Part0 = hand
	weld.Part1 = body
	weld.C0 = base
	weld.C1 = grip.CFrame
	weld.Parent = body
	model.Name = "Shovel"
	model.Parent = character
	local index = if type(tier) == "number" then tier else 1
	-- This shovel's own look in the hand (aura). The emitters for its ground hits (rig) are only built while dig
	-- effects are switched on.
	local emitters: { ParticleEmitter } = if A.auras then ShovelFx.Aura(model, index, D.swingTrail) else {}
	local rig = if D.groundHits or D.powerStrikes then ShovelFx.Rig(index) else nil
	held[player] = {
		model = model, weld = weld, base = base, tier = index, swingAt = 0, swinging = false, emitters = emitters, track = track,
		floats = floats, axis = grip.CFrame, swings = 0, power = false, rig = rig,
		character = character, hand = hand, at = at, checkAt = os.clock() + A.poseCheck, fitted = false,
	}
end

-- Where the blade lands: the floor under the shovel's tip, and how far that is from the camera.
local function landing(player: Player, entry: Held): (Vector3?, number)
	local character = player.Character
	local body = entry.model.PrimaryPart
	local tip = body and body:FindFirstChild("Tip")
	local camera = Workspace.CurrentCamera
	if not character or not tip or not tip:IsA("Attachment") or not camera then
		return nil, 0
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character, ShovelStrike.Folder(), ShovelFx.Folder() }
	local from = tip.WorldPosition + Vector3.new(0, 3, 0)
	local hit = Workspace:Raycast(from, Vector3.new(0, -14, 0), params)
	local origin = if hit then hit.Position else tip.WorldPosition - Vector3.new(0, 0.5, 0)
	return origin, (camera.CFrame.Position - origin).Magnitude
end

-- The blade lands: this shovel's own ground hit, and on a power swing its strike on top.
local function land(player: Player, entry: Held, power: boolean)
	local origin, distance = landing(player, entry)
	if not origin then
		return
	end
	local mine = player == Players.LocalPlayer
	local rig = entry.rig
	if D.groundHits and rig and (mine or distance <= FxConfig.hitBeyond) then
		rig:Hit(origin)
	end
	if not power or not D.powerStrikes or (not mine and distance > S.cullBeyond) then
		return
	end
	local recipe, scale = ShovelStrike.For(entry.tier)
	local palette = ShovelFx.Palette(entry.tier)
	local layer = GameConfig.Biomes[player:GetAttribute("Layer") or 1] -- (power strikes are off; ArtConfig.Layers has no biome looks)
	local style = layer and ArtConfig.Layers[layer.id]
	local ground = if style then Color3.fromRGB(style.shades[1][1], style.shades[1][2], style.shades[1][3]) else nil
	local lite = not mine and distance > S.liteBeyond
	ShovelStrike.Play(origin, recipe, { scale = scale, ground = ground, palette = palette, rainbow = entry.tier == S.rainbowTier, lite = lite })
	if not lite and rig then
		rig:Strike(origin, scale)
	end
	if mine and ShovelController.OnPower then
		ShovelController.OnPower(Color3.fromRGB(palette.main[1], palette.main[2], palette.main[3]))
	end
	for _, emitter in entry.emitters do
		local count = emitter:GetAttribute("EmitCount")
		emitter:Emit((if type(count) == "number" then count else 4) * 3)
	end
end

-- One dig swing: the shovel lifts, its blade swings out in front and comes down again (ArtConfig.Shovels.swingPitch
-- below zero sends the blade forward; above zero pulls it back under the body). With the dig effects switched on (ArtConfig.DigFx) its
-- effects also burst, and every Nth swing is a power swing with a strike. Returns true when this one was a power swing.
function ShovelController.Swing(player: Player?): boolean
	local who = player or Players.LocalPlayer
	local entry = held[who]
	if not entry then
		return false
	end
	entry.swingAt = os.clock()
	entry.swinging = true
	entry.swings += 1
	local power = D.powerStrikes and S.every > 0 and entry.swings % S.every == 0
	entry.power = power
	if D.groundHits or power then
		task.delay(A.swingSeconds * S.contact, function()
			if held[who] == entry then
				land(who, entry, power)
			end
		end)
	end
	if D.swingBurst then
		for _, emitter in entry.emitters do
			-- EmitCount is the attribute VFX plugins write for "emit"; without it a share of the per-second rate bursts.
			local count = emitter:GetAttribute("EmitCount")
			emitter:Emit(if type(count) == "number" then count else math.max(1, math.floor(emitter.Rate * A.swingEmit)))
		end
	end
	return entry.power
end

local function watch(player: Player)
	player.CharacterAdded:Connect(function(character: Model)
		character:WaitForChild("Humanoid", 10)
		if not character:WaitForChild("RightHand", 5) then
			character:WaitForChild("Right Arm", 2)
		end
		equip(player)
	end)
	player.CharacterRemoving:Connect(function()
		drop(player)
	end)
	player:GetAttributeChangedSignal("ShovelTier"):Connect(function()
		equip(player)
	end)
	if player ~= Players.LocalPlayer then
		-- Other players: their depth only changes when the server accepted a swing.
		player:GetAttributeChangedSignal("Depth"):Connect(function()
			ShovelController.Swing(player)
		end)
	end
	if player.Character then
		task.spawn(equip, player)
	end
end

function ShovelController.Start()
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerAdded:Connect(watch)
	Players.PlayerRemoving:Connect(function(player: Player)
		drop(player)
		equipCount[player] = nil
	end)
	if RunService:IsStudio() and D.powerStrikes then
		-- Studio only, for testing: change the LocalPlayer attribute "DebugPowerSwing" to play a power swing now.
		Players.LocalPlayer:GetAttributeChangedSignal("DebugPowerSwing"):Connect(function()
			local entry = held[Players.LocalPlayer]
			if entry then
				entry.swings = S.every - 1
				ShovelController.Swing()
			end
		end)
	end
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		for _, entry in held do
			if now >= entry.checkAt then
				entry.checkAt = now + A.poseCheck
				tend(entry)
			end
			if #entry.floats > 0 then
				-- Turn each floating piece round the handle's axis and bob it a little.
				for _, piece in entry.floats do
					local turn = entry.axis * CFrame.Angles(0, now * A.floatSpin + piece.phase * 0.15, 0) * CFrame.new(0, math.sin(now * 2 + piece.phase) * A.floatBob, 0) * entry.axis:Inverse()
					piece.weld.C0 = turn * piece.base
				end
			end
			if entry.swinging then
				local t = (now - entry.swingAt) / A.swingSeconds
				if t >= 1 then
					entry.swinging = false
					entry.weld.C0 = entry.base
				else
					local boost = if entry.power then S.swingBoost else 1
					local lean = math.rad(A.swingPitch) * boost * math.sin(math.pi * t)
					local lift = A.swingLift * boost * math.sin(2 * math.pi * t)
					entry.weld.C0 = entry.base * CFrame.new(0, lift, 0) * CFrame.Angles(-lean, 0, 0)
				end
			end
		end
	end)
end

return ShovelController
