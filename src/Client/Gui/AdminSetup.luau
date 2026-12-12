--!strict
-- Dig for Animals: Gui/AdminSetup
-- Install: StarterPlayerScripts/Client/Gui/AdminSetup (ModuleScript)
--
-- DIGCAST TX-1, the SETUP drawer (the header's SET key). It lies over the bay's place (560, 78, 308 x 296) on a scrim
-- that dims the page; a tap on the scrim closes it. Rows: KEY SOUNDS, MOTION (also follows the device's Reduced Motion),
-- CONFIRM (HOLD 0.8 s or TAP), THIS CONFIRM, SCOPE ON OPEN (THIS or LAST), DRY RUN (the server checks and reports
-- "would apply on n" but changes nothing; the brand plate gets a DRY RUN tape), OPEN KEY, SIZE, LINK TEST, and the admin
-- list (read only: the server's config list of user ids, Max's choice 2026-12-07). Not wired.
--
-- state.setup = { sounds, motion, confirm, thisConfirm, scopeOnOpen, dryRun, openKey, size, link = { ms }?,
--   roster = { { name, role } } }

local Kit = require(script.Parent.AdminKit)
local C, F = Kit.C, Kit.F
local box, text, corner = Kit.box, Kit.text, Kit.corner
local LEFT = Kit.LEFT

local AdminSetup = {}

-- each row: the state key, its label and the values a tap steps through (the first is the default)
local ROWS = {
	{ key = "sounds", label = "KEY SOUNDS", values = { "ON", "OFF" } },
	{ key = "motion", label = "MOTION", values = { "FULL", "REDUCED" } },
	{ key = "confirm", label = "CONFIRM", values = { "HOLD 0.8 s", "TAP" } },
	{ key = "thisConfirm", label = "THIS CONFIRM", values = { "OFF", "ON" } },
	{ key = "scopeOnOpen", label = "SCOPE ON OPEN", values = { "THIS", "LAST" } },
	{ key = "dryRun", label = "DRY RUN", values = { "OFF", "ON" } },
	{ key = "openKey", label = "OPEN KEY", values = { "F2", "F4", ";" } },
	{ key = "size", label = "SIZE", values = { "100%", "110%", "90%" } },
}

function AdminSetup.new(panel: Frame, ctx: any)
	local values: { [string]: string } = {}
	for _, r in ROWS do
		values[r.key] = r.values[1]
	end

	local root: TextButton = Kit.make("TextButton", { Name = "DetailScrim", Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(Kit.W, 308), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.5, Text = "", AutoButtonColor = false, ZIndex = 30, Visible = false }, panel)
	root.Activated:Connect(function()
		ctx.drawer(false)
	end)
	-- the drawer is a button itself, so a tap between its rows does not reach the scrim and close it
	local drawer: TextButton = Kit.make("TextButton", { Name = "Drawer", Position = UDim2.fromOffset(560, 6), Size = UDim2.fromOffset(308, 290), BackgroundColor3 = C.body, Text = "", AutoButtonColor = false, ZIndex = 31 }, root)
	corner(drawer, 8)
	Kit.stroke(drawer, 2, C.housingEdge)
	text(drawer, "Title", 14, 4, 200, 26, "SETUP", F.silk, 17, C.ink, LEFT, 32)
	text(drawer, "Sub", 120, 4, 174, 26, "THIS DESK ONLY", F.mono, 17, C.dim, Kit.RIGHT, 32)
	local list = Kit.list(drawer, "Rows", 12, 34, 290, 254, Kit.GAP, 32)

	local valueLabels: { [string]: TextLabel } = {}
	for i, r in ROWS do
		local row = box(list, "Row" .. i, 0, 0, 280, 60, nil, 33)
		row.LayoutOrder = i
		text(row, "Label", 0, 0, 140, 60, r.label, F.bodyBold, 17, C.ink, LEFT, 34)
		local cy = Kit.cycler(row, "Value", 148, 0, 132, nil, function()
			local vals = r.values
			local at = table.find(vals, values[r.key]) or 0
			values[r.key] = vals[at % #vals + 1]
			ctx.request({ action = "Setup.Set", scope = { kind = "THIS" }, args = { key = r.key, value = values[r.key] } })
			ctx.rerender()
		end, 34)
		valueLabels[r.key] = cy.value
	end

	-- LINK TEST: a no-op round trip; the time shows under the label
	local linkRow = box(list, "LinkRow", 0, 0, 280, 60, nil, 33)
	linkRow.LayoutOrder = #ROWS + 1
	text(linkRow, "Label", 0, 4, 140, 26, "LINK TEST", F.bodyBold, 17, C.ink, LEFT, 34)
	local linkResult = text(linkRow, "Result", 0, 32, 140, 22, "", F.mono, 17, C.dim, LEFT, 34)
	local linkKey = Kit.legendKey(linkRow, "Test", 148, 0, 132, 60, "TEST", F.key, 20, 34)
	linkKey.Activated:Connect(function()
		ctx.request({ action = "Setup.LinkTest", scope = { kind = "THIS" }, args = {} })
	end)

	-- the admin list, read only
	local rosterTitle = text(list, "RosterTitle", 0, 0, 280, 26, "ADMINS", F.silk, 17, C.dim, LEFT, 33)
	rosterTitle.LayoutOrder = #ROWS + 2
	local rosterHolder = box(list, "Roster", 0, 0, 280, 0, nil, 33)
	rosterHolder.LayoutOrder = #ROWS + 3
	rosterHolder.AutomaticSize = Enum.AutomaticSize.Y
	Kit.make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, rosterHolder)

	local function render(s: any, _v: any)
		local st = s.setup or {}
		for _, r in ROWS do
			local raw = st[r.key]
			if raw ~= nil then
				values[r.key] = if typeof(raw) == "boolean" then (if raw then "ON" else "OFF") else tostring(raw)
			end
			local label = valueLabels[r.key]
			label.Text = values[r.key]
			local changed = values[r.key] ~= r.values[1]
			label.TextColor3 = if r.key == "dryRun" and values[r.key] == "ON" then C.redGlow elseif changed then C.amber else C.ink
		end
		linkResult.Text = if st.link then string.format("%d ms", st.link.ms) else "not run"
		linkResult.TextColor3 = if st.link then C.green else C.dim
		for _, c in rosterHolder:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		for i, a in st.roster or {} do
			local line = text(rosterHolder, "Admin" .. i, 0, 0, 280, 24, string.format("%s · %s", a.name, a.role), F.mono, 17, if a.role == "OWNER" then C.amber else C.ink, LEFT, 34)
			line.LayoutOrder = i
		end
	end

	return {
		root = root,
		render = render,
	}
end

return AdminSetup
