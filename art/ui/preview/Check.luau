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

-- round 30: the guide's hand, at the frame each state is captured at. The glove is two boxes of its picture (the palm
-- with the cuff, and the finger), turned and squashed as drawn (Guide's debug()). It must not lie more than 2 px on
-- words (a label's drawn text; its own button's words are fine) or on another button, nor on Roblox's own controls on
-- touch unless a panel covers them; its fingertip lies inside its button; 60 % of it or more is on the screen.
local GLOVE_PARTS = {
	{ 0.215, 0.082, 0.785, 0.66, "palm" },
	{ 0.31, 0.47, 0.53, 0.918, "finger" },
}

local function corners(hand: { centre: Vector2, size: Vector2, rotation: number }, b: { any }): { Vector2 }
	local r = math.rad(hand.rotation)
	local c, s = math.cos(r), math.sin(r)
	local out = {}
	for _, uv in { { b[1], b[2] }, { b[3], b[2] }, { b[3], b[4] }, { b[1], b[4] } } do
		local x, y = (uv[1] - 0.5) * hand.size.X, (uv[2] - 0.5) * hand.size.Y
		table.insert(out, hand.centre + Vector2.new(x * c - y * s, x * s + y * c))
	end
	return out
end

-- how deep a turned box and a rect overlap (px; 0 or less: apart), by separating axes
local function depth(poly: { Vector2 }, r: Rect): number
	local box = { Vector2.new(r.x, r.y), Vector2.new(r.x + r.w, r.y), Vector2.new(r.x + r.w, r.y + r.h), Vector2.new(r.x, r.y + r.h) }
	local axes = { Vector2.new(1, 0), Vector2.new(0, 1), (poly[2] - poly[1]).Unit, (poly[4] - poly[1]).Unit }
	local least = math.huge
	for _, a in axes do
		local a0, a1, b0, b1 = math.huge, -math.huge, math.huge, -math.huge
		for _, p in poly do
			local v = p:Dot(a)
			a0, a1 = math.min(a0, v), math.max(a1, v)
		end
		for _, p in box do
			local v = p:Dot(a)
			b0, b1 = math.min(b0, v), math.max(b1, v)
		end
		least = math.min(least, math.min(a1, b1) - math.max(a0, b0))
	end
	return least
end

-- a label's drawn text (its TextBounds placed by its alignment), clipped to its box
local function textRect(d: TextLabel | TextButton): Rect?
	local box = shown(d)
	if not box then
		return nil
	end
	local tb = d.TextBounds
	local w, h = math.min(tb.X, d.AbsoluteSize.X), math.min(tb.Y, d.AbsoluteSize.Y)
	local x, y = d.AbsolutePosition.X, d.AbsolutePosition.Y
	if d.TextXAlignment == Enum.TextXAlignment.Center then
		x += (d.AbsoluteSize.X - w) / 2
	elseif d.TextXAlignment == Enum.TextXAlignment.Right then
		x += d.AbsoluteSize.X - w
	end
	if d.TextYAlignment == Enum.TextYAlignment.Center then
		y += (d.AbsoluteSize.Y - h) / 2
	elseif d.TextYAlignment == Enum.TextYAlignment.Bottom then
		y += d.AbsoluteSize.Y - h
	end
	local x0, y0 = math.max(x, box.x), math.max(y, box.y)
	local x1, y1 = math.min(x + w, box.x + box.w), math.min(y + h, box.y + box.h)
	if x1 - x0 < 1 or y1 - y0 < 1 then
		return nil
	end
	return { x = x0, y = y0, w = x1 - x0, h = y1 - y0, name = string.sub(d.Text, 1, 16) }
end

Check.guideStats = { cost = 0, words = math.huge }

-- states: guide states whose hand points (the hand must show in each); returns "" when clean, else one line per state
function Check.guide(P: any, dev: string, states: { string }): string
	local info = P.device(dev)
	local cam = workspace.CurrentCamera
	local W, H = cam.ViewportSize.X, cam.ViewportSize.Y
	local small = math.min(W, H) <= 500
	local controls: { Rect } = {}
	if dev ~= "desktop" then
		table.insert(controls, { x = 12, y = 7, w = 44, h = 44, name = "RbxMenu" })
		table.insert(controls, { x = 64, y = 7, w = 98, h = 44, name = "RbxUnibar" })
		if small then
			table.insert(controls, { x = W - 95, y = H - 90, w = 70, h = 70, name = "RbxJump" })
			table.insert(controls, { x = 40, y = H - 150, w = 110, h = 110, name = "RbxStick" })
		else
			table.insert(controls, { x = W - 170, y = H - 210, w = 120, h = 120, name = "RbxJump" })
			table.insert(controls, { x = 60, y = H - 230, w = 160, h = 160, name = "RbxStick" })
		end
	end
	local lines = {}
	for _, which in states do
		P.show(which)
		task.wait(0.15)
		P.relayout()
		task.wait(0.25)
		local d = (_G :: any).GuiDraft
		-- round 30, phase B: the preview freezes the guide's clock, so its spot search keeps what it saw on its first
		-- frame (a scroller's cards still laying out). Two beats on, the search has run again and the side has settled,
		-- and the tap is back at the same moment of its beat. Not on the first throw: its bar would swing on
		if not string.find(which, "^first_throw") then
			local Motion = d.mods.Motion
			P.advance(Motion, Motion.now() + 2 * d.mods.Theme.Motion.guide.beat)
		end
		local g = d.guide.debug()
		local fails = {}
		if not g.shown or not g.hand or not g.tip or not g.target then
			table.insert(fails, "no hand")
		else
			local t, tip = g.target, g.tip
			if not (tip.X >= t.x and tip.X <= t.x + t.w and tip.Y >= t.y and tip.Y <= t.y + t.h) then
				table.insert(fails, string.format("tip (%.0f, %.0f) off its button", tip.X, tip.Y))
			end
			local parts = {}
			for _, b in GLOVE_PARTS do
				table.insert(parts, { name = b[5], poly = corners(g.hand, b) })
			end
			-- on the screen: one 16 x 16 grid over the glove's box, counting only points on the palm or the finger, so
			-- each part counts by its area and their overlap counts once (review, round 30)
			local inside, n = 0, 0
			local hand = g.hand
			local rr = math.rad(hand.rotation)
			local cr, sr = math.cos(rr), math.sin(rr)
			for i = 0, 15 do
				for j = 0, 15 do
					local u = 0.215 + (0.785 - 0.215) * (i + 0.5) / 16
					local v = 0.082 + (0.918 - 0.082) * (j + 0.5) / 16
					local on = false
					for _, b in GLOVE_PARTS do
						if u >= b[1] and u <= b[3] and v >= b[2] and v <= b[4] then
							on = true
						end
					end
					if on then
						local x, y = (u - 0.5) * hand.size.X, (v - 0.5) * hand.size.Y
						local q = hand.centre + Vector2.new(x * cr - y * sr, x * sr + y * cr)
						n += 1
						if q.X >= 0 and q.Y >= 0 and q.X <= W and q.Y <= H then
							inside += 1
						end
					end
				end
			end
			if inside / n < 0.6 then
				table.insert(fails, string.format("hand %.0f%% on screen", 100 * inside / n))
			end
			-- the target's own words and the button it belongs to are fine
			local hits: { [string]: boolean } = {}
			local function test(r: Rect, what: string)
				for _, part in parts do
					local dd = depth(part.poly, r)
					if dd > 2 and not hits[what .. r.name] then
						hits[what .. r.name] = true
						table.insert(fails, string.format("%s on %s %s (%.0f px)", part.name, what, r.name, dd))
					end
				end
			end
			-- painted panels (half the screen each way or more): a control whose centre lies under one is covered
			local panels: { Rect } = {}
			for _, gui in StarterGui:GetChildren() do
				-- DraftGhosts draws Roblox's own controls for the captures (tested below as controls)
				if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= "DraftGhosts" then
					for _, o in gui:GetDescendants() do
						if o:IsA("GuiObject") and visible(o) then
							-- the button pointed at, and everything inside its box, is its own
							local tr = g.target
							local ab, ow = o.AbsolutePosition, o.AbsoluteSize
							local own = ab.X >= tr.x - 1 and ab.Y >= tr.y - 1 and ab.X + ow.X <= tr.x + tr.w + 1 and ab.Y + ow.Y <= tr.y + tr.h + 1
							if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and o.TextTransparency < 0.9 and not own then
								local r = textRect(o)
								if r then
									test(r, "words")
								end
							end
							if o:IsA("GuiButton") and not own then
								local r = shown(o)
								-- a full-screen catch-all (a scrim) is not a button to keep off
								if r and not (r.w >= W * 0.9 and r.h >= H * 0.9) and not (r.x <= tr.x and r.y <= tr.y and r.x + r.w >= tr.x + tr.w and r.y + r.h >= tr.y + tr.h) then
									test(r, "button")
								end
							end
							-- a panel (a painted frame half the screen each way or more) over the controls
							-- (not the HUD, and not a panel's full-screen dim: Kit.backdrop's `<gui>Backdrop` covers nothing)
							local scrim = ow.X >= W * 0.9 and ow.Y >= H * 0.9
							if ow.X >= W * 0.5 and ow.Y >= H * 0.5 and not scrim and (o.BackgroundTransparency < 1 or (o:IsA("ImageLabel") and o.Image ~= "")) and gui.Name ~= "DraftHud" and not string.find(gui.Name, "Backdrop$") then
								table.insert(panels, { x = ab.X, y = ab.Y, w = ow.X, h = ow.Y, name = o.Name })
							end
						end
					end
				end
			end
			for _, c in controls do
				local cx, cy = c.x + c.w / 2, c.y + c.h / 2
				local covered = false
				for _, pr in panels do
					if cx >= pr.x and cx <= pr.x + pr.w and cy >= pr.y and cy <= pr.y + pr.h then
						covered = true
					end
				end
				if not covered then
					test(c, "control")
				end
			end
			if g.cost then
				Check.guideStats.cost = math.max(Check.guideStats.cost, g.cost)
			end
		end
		table.insert(lines, if #fails > 0 then dev .. " " .. which .. ": " .. table.concat(fails, "; ") else "")
	end
	local out = {}
	for _, l in lines do
		if l ~= "" then
			table.insert(out, l)
		end
	end
	return table.concat(out, "\n")
end

return Check
