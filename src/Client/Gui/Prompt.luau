--!strict
-- Dig for Animals: Gui/Prompt
-- Install: StarterPlayerScripts/Client/Gui/Prompt (ModuleScript)
--
-- The world's ProximityPrompts in the GUI's style (draft, round 10, 2026-12-02): every station, the claim pad
-- and anything else the world session marks with a prompt zone. Roblox's own prompt is a small grey box; ours
-- is a navy card with the station's name over the action ("SHOVELS & GEAR" / OPEN SHOP) and, on the left, what
-- to press for this player's input:
--   keyboard  a white key cap with the key (the game uses F: E is dig and smash, WorldDress)
--   gamepad   a yellow Y button
--   touch     a green tap button with a pointing glove; the whole card is the button (Roblox draws no touch
--             button for a custom prompt, so the card calls InputHoldBegin / InputHoldEnd itself)
-- A prompt with a hold time fills a bar under the card while it is held (its own text says "Hold to ..."). Sizes are screen pixels (a
-- BillboardGui), the same on every device: the card is 66 px tall on touch (the phone rule is 44), its text
-- 15 and 22 px (the rule is 12).
-- watch(container) draws every prompt whose Style is Custom while Roblox says it is shown; adopt(root) makes
-- the prompts under root Custom. The container must be the PlayerGui (a BillboardGui only takes taps there).
-- Not wired into the game yet.

local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")

local Theme = require(script.Parent.Theme)
local Kit = require(script.Parent.Kit)

local Prompt = {}

export type Drawn = { bill: BillboardGui, setHold: (number) -> (), destroy: () -> () }

local KEY_NAMES: { [string]: string } = { ButtonX = "X", ButtonY = "Y", ButtonA = "A", ButtonB = "B" }

local function keyText(code: Enum.KeyCode): string
	return KEY_NAMES[code.Name] or code.Name
end

-- Draws one prompt. input: "keyboard" | "gamepad" | "touch". alwaysOnTop defaults to true (the preview passes
-- false: Studio's captures leave AlwaysOnTop billboards out).
function Prompt.draw(prompt: ProximityPrompt, container: Instance, input: string, alwaysOnTop: boolean?): Drawn
	local touch = input == "touch"
	local w, h = if touch then 260 else 236, if touch then 66 else 58
	local holdTime = prompt.HoldDuration
	local bill = Instance.new("BillboardGui")
	bill.Name = "Prompt_" .. prompt.Name
	bill.Adornee = prompt.Parent :: any
	bill.Size = UDim2.fromOffset(w, h + 18)
	bill.StudsOffsetWorldSpace = Vector3.new(0, 2.5, 0)
	bill.AlwaysOnTop = alwaysOnTop ~= false
	bill.LightInfluence = 0
	bill.Active = touch
	bill.ResetOnSpawn = false
	bill.ClipsDescendants = false

	local holder = Kit.frame({ Name = "Holder", Size = UDim2.fromOffset(w, h), Parent = bill })
	local pop = Kit.new("UIScale", { Name = "Pop", Parent = holder })
	-- the card: a button on touch, a frame otherwise
	local card: GuiObject
	if touch then
		local b = Kit.new("TextButton", { Name = "Card", Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = holder })
		card = b
	else
		card = Kit.frame({ Name = "Card", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = holder })
	end
	Kit.corner(card, 14)
	Kit.stroke(card, 3)
	Kit.gradient(card, Theme.Color.BodyTop, Theme.Color.BodyBottom)
	local studs = Kit.tile("stud", 20, { ImageTransparency = 0.88, ZIndex = 1, Parent = card })
	Kit.corner(studs, 14)

	-- what to press
	local capSize = h - 14
	local cap = Kit.frame({ Name = "Cap", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0), Size = UDim2.fromOffset(capSize, capSize), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = card })
	Kit.stroke(cap, 3)
	if input == "gamepad" then
		Kit.round(cap)
		Kit.gradient(cap, Color3.fromRGB(255, 226, 90), Color3.fromRGB(236, 176, 20))
		Kit.text({ Text = keyText(prompt.GamepadKeyCode), TextSize = 26, Font = "Display", Color = Theme.Ink, Stroke = 0, ZIndex = 3, Parent = cap })
	elseif touch then
		Kit.round(cap)
		Kit.gradient(cap, Theme.Swatch.Green.top, Theme.Swatch.Green.bottom)
		Kit.image("icon_hand", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.8, 0.8), Rotation = 28, ZIndex = 3, Parent = cap }) -- round 30: the new glove points down; 28 tips it down-left, a tap
	else
		Kit.corner(cap, 9)
		Kit.gradient(cap, Color3.new(1, 1, 1), Color3.fromRGB(206, 210, 224))
		-- the key's lower lip
		local lip = Kit.frame({ Name = "Lip", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = Color3.fromRGB(150, 154, 172), ZIndex = 2, Parent = cap })
		Kit.corner(lip, 9)
		Kit.text({ Text = keyText(prompt.KeyboardKeyCode), Position = UDim2.fromOffset(0, -2), TextSize = 26, Font = "Display", Color = Theme.Ink, Stroke = 0, ZIndex = 3, Parent = cap })
	end

	-- the words: the station over the action
	local x0 = capSize + 16
	local object = Kit.text({ Name = "Object", Text = string.upper(prompt.ObjectText), Position = UDim2.fromOffset(x0, 5), Size = UDim2.new(1, -x0 - 10, 0, 18), TextSize = 15, Font = "Body", Color = Color3.fromRGB(200, 206, 235), Stroke = 0, X = "left", ZIndex = 3, Parent = card })
	object.TextTruncate = Enum.TextTruncate.AtEnd
	local action = Kit.text({ Name = "Action", Text = string.upper(prompt.ActionText), Position = UDim2.fromOffset(x0, 21), Size = UDim2.new(1, -x0 - 10, 1, -24), TextSize = 22, Font = "Display", Stroke = 2.5, X = "left", ZIndex = 3, Parent = card })
	action.TextTruncate = Enum.TextTruncate.AtEnd
	-- no separate HOLD word: a hold prompt's own text says it ("Hold to open"), and the bar below fills while
	-- held (a HOLD label crowded out the station's name on the desktop capture)

	-- the hold bar under the card
	local bar = Kit.progress({ Size = UDim2.new(1, -24, 0, 12), Position = UDim2.new(0, 12, 0, h + 4), Fill = 0, Swatch = "Yellow", Text = "", ZIndex = 2, Parent = bill })
	bar.root.Visible = false

	local function setHold(share: number)
		bar.root.Visible = holdTime > 0 and share > 0
		bar.set(share)
	end

	-- touch: the card itself holds the prompt
	local connections: { RBXScriptConnection } = {}
	if touch then
		local button = card :: TextButton
		table.insert(connections, button.InputBegan:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				prompt:InputHoldBegin()
				pop.Scale = 0.94
			end
		end))
		table.insert(connections, button.InputEnded:Connect(function(io)
			if io.UserInputType == Enum.UserInputType.Touch or io.UserInputType == Enum.UserInputType.MouseButton1 then
				prompt:InputHoldEnd()
				pop.Scale = 1
			end
		end))
	end
	-- the hold bar fills while the prompt is held (any input)
	local heldAt: number? = nil
	table.insert(connections, prompt.PromptButtonHoldBegan:Connect(function()
		heldAt = os.clock()
	end))
	table.insert(connections, prompt.PromptButtonHoldEnded:Connect(function()
		heldAt = nil
		setHold(0)
	end))
	table.insert(connections, prompt.Triggered:Connect(function()
		pop.Scale = 1.1
		Kit.tween(pop, 0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
	end))
	if holdTime > 0 then
		table.insert(connections, RunService.RenderStepped:Connect(function()
			local t = heldAt
			if t then
				setHold(math.clamp((os.clock() - t) / holdTime, 0, 1))
			end
		end))
	end

	bill.Parent = container
	pop.Scale = 0.6
	Kit.tween(pop, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })

	local function destroy()
		for _, c in connections do
			c:Disconnect()
		end
		bill:Destroy()
	end
	return { bill = bill, setHold = setHold, destroy = destroy }
end

-- The input a prompt is shown for, from Roblox's own PromptShown argument.
local function inputName(inputType: Enum.ProximityPromptInputType): string
	if inputType == Enum.ProximityPromptInputType.Touch then
		return "touch"
	elseif inputType == Enum.ProximityPromptInputType.Gamepad then
		return "gamepad"
	end
	return "keyboard"
end

-- Draws every Custom prompt while Roblox shows it. Returns a function that stops watching.
function Prompt.watch(container: Instance): () -> ()
	local drawn: { [ProximityPrompt]: Drawn } = {}
	local shown = ProximityPromptService.PromptShown:Connect(function(prompt, inputType)
		if prompt.Style ~= Enum.ProximityPromptStyle.Custom then
			return
		end
		local old = drawn[prompt]
		if old then
			old.destroy()
		end
		drawn[prompt] = Prompt.draw(prompt, container, inputName(inputType))
	end)
	local hidden = ProximityPromptService.PromptHidden:Connect(function(prompt)
		local d = drawn[prompt]
		if d then
			d.destroy()
			drawn[prompt] = nil
		end
	end)
	return function()
		shown:Disconnect()
		hidden:Disconnect()
		for _, d in drawn do
			d.destroy()
		end
		table.clear(drawn)
	end
end

-- Makes the prompts under root (and later ones) use this style.
function Prompt.adopt(root: Instance): RBXScriptConnection
	local function take(x: Instance)
		if x:IsA("ProximityPrompt") then
			x.Style = Enum.ProximityPromptStyle.Custom
		end
	end
	for _, x in root:GetDescendants() do
		take(x)
	end
	return root.DescendantAdded:Connect(take)
end

return Prompt
