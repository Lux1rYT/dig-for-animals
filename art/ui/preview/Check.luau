--!strict
-- Dig for Animals: the phone-rule checker for the GUI drafts (Studio Edit mode only; a dev tool,
-- never shipped). It measures the DRAWN result of each screen state on a device:
--   text      12 px or more; no cut text; wrapped text that fits its box; scaled text no wider than its box
--   taps      44 px or more, 8 px or more between buttons, every button on screen
--   HUD       frames on screen and not overlapping; Roblox's own controls (menu, unibar, stick, jump)
--             as obstacles
--   decor     (round 13) no decor drawn over a button (tufts, lantern, gems, rocks, the peeking
--             animal, the dirt pile, the header icon and title sign); decor behind a button is fine
-- Rounds 9 to 12 kept this only in Studio memory (_G.GuiCheck); round 13 saved it here.
--
--   local Check = require(<this module>)
--   Check.reset()
--   Check.run(P, "phone", { "shop", "boosts" }, { "DraftShop" }, false)  -> "" when clean
--   Check.stats  -- the smallest text, tap and gap seen since reset()

local StarterGui = game:GetService("StarterGui")

local Check = {}

Check.stats = { text = math.huge, tap = math.huge, gap = math.huge }

function Check.reset()
	Check.stats = { text = math.huge, tap = math.huge, gap = math.huge }
end

local DECOR = {
	Tuft1 = true, Tuft2 = true, Tuft3 = true, Tuft4 = true, Flower = true, Mushroom = true, Lantern = true,
	Gem = true, Sparkle = true, RockLeft = true, RockRight = true, Peek = true, Pile = true,
	HeaderIcon = true, TitleSign = true,
}

local function visible(obj: Instance): boolean
	local node: Instance? = obj
	while node and node ~= StarterGui do
		if node:IsA("GuiObject") and not node.Visible then
			return false
		end
		if node:IsA("ScreenGui") then
			return node.Enabled
		end
		node = node.Parent
	end
	return true
end

local function scaleOf(obj: Instance): number
	local s = 1
	local node: Instance? = obj
	while node and node ~= StarterGui do
		for _, c in node:GetChildren() do
			if c:IsA("UIScale") then
				s *= c.Scale
			end
		end
		node = node.Parent
	end
	return s
end

type Rect = { x: number, y: number, w: number, h: number, name: string }

-- the part of an object that shows (clipped by the scrollers it is in), or nil
local function shown(o: GuiObject): Rect?
	local x0, y0 = o.AbsolutePosition.X, o.AbsolutePosition.Y
	local x1, y1 = x0 + o.AbsoluteSize.X, y0 + o.AbsoluteSize.Y
	local node = o.Parent
	while node and node ~= StarterGui do
		if node:IsA("ScrollingFrame") or (node:IsA("GuiObject") and node.ClipsDescendants) then
			local p, s = node.AbsolutePosition, node.AbsoluteSize
			x0, y0, x1, y1 = math.max(x0, p.X), math.max(y0, p.Y), math.min(x1, p.X + s.X), math.min(y1, p.Y + s.Y)
		end
		node = node.Parent
	end
	if x1 - x0 < 1 or y1 - y0 < 1 then
		return nil
	end
	return { x = x0, y = y0, w = x1 - x0, h = y1 - y0, name = o.Name }
end

local function gapOf(a: Rect, b: Rect): number
	local gx = math.max(b.x - (a.x + a.w), a.x - (b.x + b.w))
	local gy = math.max(b.y - (a.y + a.h), a.y - (b.y + b.h))
	return math.max(gx, gy)
end

-- decor sits behind a button when both hang off the same frame and the decor's ZIndex is lower,
-- or the button is inside something drawn above the decor
local function behind(decor: GuiObject, button: GuiObject): boolean
	local node: Instance? = button
	while node and node.Parent do
		if node.Parent == decor.Parent and node:IsA("GuiObject") then
			return decor.ZIndex < node.ZIndex
		end
		node = node.Parent
	end
	return false
end

function Check.run(P: any, dev: string, states: { string }, guiNames: { string }, hud: boolean?): string
	local st = Check.stats
	local info = P.device(dev)
	local cam = workspace.CurrentCamera
	local W, H = cam.ViewportSize.X, cam.ViewportSize.Y
	local small = math.min(W, H) <= 500
	local obstacles: { Rect } = {}
	if hud and dev ~= "desktop" then
		table.insert(obstacles, { x = 12, y = 7, w = 44, h = 44, name = "RbxMenu" })
		table.insert(obstacles, { x = 64, y = 7, w = 98, h = 44, name = "RbxUnibar" })
		if small then
			table.insert(obstacles, { x = W - 95, y = H - 90, w = 70, h = 70, name = "RbxJump" })
			table.insert(obstacles, { x = 40, y = H - 150, w = 110, h = 110, name = "RbxStick" })
		else
			table.insert(obstacles, { x = W - 170, y = H - 210, w = 120, h = 120, name = "RbxJump" })
			table.insert(obstacles, { x = 60, y = H - 230, w = 160, h = 160, name = "RbxStick" })
		end
	end
	local lines = {}
	for _, which in states do
		P.show(which)
		task.wait(0.15)
		P.relayout()
		task.wait(0.25)
		local fails = {}
		local buttons: { { r: Rect, inst: GuiObject } } = {}
		local frames: { Rect } = {}
		local decor: { { r: Rect, inst: GuiObject } } = {}
		for _, gname in guiNames do
			local g = StarterGui:FindFirstChild(gname)
			if g and g:IsA("ScreenGui") and g.Enabled then
				for _, d in g:GetDescendants() do
					if (d:IsA("TextLabel") or d:IsA("TextButton")) and visible(d) and d.Text ~= "" and d.TextTransparency < 0.9 then
						local px = if d.TextScaled then d.TextBounds.Y else d.TextSize * scaleOf(d)
						if px > 0 then
							st.text = math.min(st.text, px)
							if px < 12 then
								table.insert(fails, string.format("text '%s' %.1f", string.sub(d.Text, 1, 16), px))
							end
						end
						if d.AutomaticSize == Enum.AutomaticSize.None and d.TextTruncate == Enum.TextTruncate.None then
							if d.TextScaled then
								if d.TextBounds.X > d.AbsoluteSize.X + 1 then
									table.insert(fails, "scaled text wider than its box '" .. string.sub(d.Text, 1, 22) .. "'")
								end
							elseif d.TextWrapped then
								if not d.TextFits then
									table.insert(fails, "wrapped text overflows '" .. string.sub(d.Text, 1, 22) .. "'")
								end
							elseif not d.TextFits then
								table.insert(fails, "cut '" .. string.sub(d.Text, 1, 22) .. "'")
							end
						end
					end
					if d:IsA("GuiButton") and visible(d) and d.AbsoluteSize.X > 1 then
						local m = math.min(d.AbsoluteSize.X, d.AbsoluteSize.Y)
						local r = shown(d)
						if r then
							st.tap = math.min(st.tap, m)
							if m < 44 then
								table.insert(fails, string.format("tap %s %.0f", d.Name, m))
							end
							table.insert(buttons, { r = r, inst = d })
							-- a full-screen tap catcher (a scrim) is not a button on the screen's edge
							local full = d.AbsoluteSize.X >= W - 2 and d.AbsoluteSize.Y >= H - 2
							if not full and (r.x < -1 or r.y < -1 or r.x + r.w > W + 1 or r.y + r.h > H + 1) then
								table.insert(fails, string.format("button off screen %s", d.Name))
							end
						end
					end
					if d:IsA("GuiObject") and DECOR[d.Name] and visible(d) then
						local r = shown(d)
						if r then
							table.insert(decor, { r = r, inst = d })
						end
					end
					if hud and d:IsA("Frame") and (d.Parent == g or (d.Parent and d.Parent.Name == "TopRow")) and visible(d) and d:FindFirstChild("Fit") then
						table.insert(frames, { x = d.AbsolutePosition.X, y = d.AbsolutePosition.Y, w = d.AbsoluteSize.X, h = d.AbsoluteSize.Y, name = d.Name })
					end
				end
			end
		end
		-- a pop-up's backdrop (a button named Detail...) covers the buttons under it: they cannot be
		-- tapped while it shows, so they are not neighbours of the pop-up's own buttons
		local scrims = {}
		for _, b in buttons do
			if b.inst.Name:find("^Detail") then
				table.insert(scrims, b)
			end
		end
		local kept = {}
		for _, b in buttons do
			local covered = false
			for _, sc in scrims do
				if b.inst ~= sc.inst and not b.inst:IsDescendantOf(sc.inst) and gapOf(b.r, sc.r) < 0 then
					covered = true
				end
			end
			if not covered then
				table.insert(kept, b)
			end
		end
		buttons = kept
		for i = 1, #buttons do
			-- a full-screen scrim holds the buttons over it: it is not their neighbour
			local a = buttons[i]
			local aFull = a.inst.AbsoluteSize.X >= W - 2 and a.inst.AbsoluteSize.Y >= H - 2
			for j = i + 1, #buttons do
				local b = buttons[j]
				local bFull = b.inst.AbsoluteSize.X >= W - 2 and b.inst.AbsoluteSize.Y >= H - 2
				if not aFull and not bFull and not a.inst:IsDescendantOf(b.inst) and not b.inst:IsDescendantOf(a.inst) and not a.inst.Name:find("^Detail") and not b.inst.Name:find("^Detail") then
					local gap = gapOf(a.r, b.r)
					st.gap = math.min(st.gap, gap)
					if gap < 8 then
						table.insert(fails, string.format("gap %s/%s %.0f", a.r.name, b.r.name, gap))
					end
				end
			end
			for _, o in obstacles do
				-- a full-screen tap catcher (a scrim, the reveal's TAP TO SKIP) is not a placed button
				local gap = gapOf(a.r, o)
				if gap < 8 and not aFull then
					table.insert(fails, string.format("near %s/%s %.0f", a.r.name, o.name, gap))
				end
			end
			for _, dc in decor do
				-- a full-screen scrim and the button the decor belongs in are not "covered"
				if not aFull and not a.inst.Name:find("^Detail") and gapOf(dc.r, a.r) < -2 and not behind(dc.inst, a.inst) and not a.inst:IsDescendantOf(dc.inst) then
					table.insert(fails, string.format("decor %s over button %s", dc.r.name, a.r.name))
				end
			end
		end
		for i = 1, #frames do
			local a = frames[i]
			if a.x < -1 or a.y < -1 or a.x + a.w > W + 1 or a.y + a.h > H + 1 then
				table.insert(fails, string.format("offscreen %s", a.name))
			end
			-- round 15: a HUD frame never lies on Roblox's own controls (the dig bar near the stick)
			for _, o in obstacles do
				if gapOf(a, o) < 0 then
					table.insert(fails, string.format("frame %s on %s", a.name, o.name))
				end
			end
			for j = i + 1, #frames do
				if gapOf(a, frames[j]) < 0 then
					table.insert(fails, "overlap " .. a.name .. "/" .. frames[j].name)
				end
			end
		end
		if #fails > 0 then
			table.insert(lines, dev .. " " .. which .. ": " .. table.concat(fails, "; "))
		end
	end
	table.insert(lines, info)
	return table.concat(lines, "\n")
end

return Check
