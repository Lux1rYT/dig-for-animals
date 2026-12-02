--!strict
-- Style swatch (WORLD_BRIEF 9.2 and Phase 1): one small sample scene, built once per surface-pattern option,
-- plus a piece of the 24-sided ring to show a joint, plus a helper that dresses a whole greybox band so the
-- options can be measured. Options:
--   "Texture"   one Texture instance per visible face, showing our transparent overlay tile
--   "Material"  one MaterialVariant (our tile drawn on light grey) that the part's colour tints
--   "Parts"     no image: every checker square is its own part (the baseline the brief warns about)
--   "Plain"     no pattern at all (the control for measurements)
-- The tile images are previewed through EditableImages filled from art/world/gen/_tiles (made by
-- art/world/textures/make_tile.py), so nothing is uploaded. EditableImages are not saved with the place:
-- run Swatch.loadTiles() again after reopening it.
-- Status: run in Studio 2026-11-27.

local AssetService = game:GetService("AssetService")
local HttpService = game:GetService("HttpService")
local MaterialService = game:GetService("MaterialService")

local Kit = require(script.Parent.Kit)

local Swatch = {}

Swatch.SQUARE = 4 -- studs per checker square (the dig-block size)
Swatch.MATERIAL_NAME = "DFA_CheckerTile"
Swatch.SERVER = "http://127.0.0.1:34999/_tiles/"
Swatch.DARKEN = 0.115 -- the "Parts" option's darker squares, as a share of black: the v001 soft tile's value, which the Parts swatch in the place was built with (make_tile.py v002 draws the soft tile at 0.15)

Swatch.Palette = {
	grass = Color3.fromRGB(118, 200, 88),
	sand = Color3.fromRGB(238, 216, 152),
	cliff = Color3.fromRGB(184, 128, 84),
	cap = Color3.fromRGB(140, 218, 96),
	trunkA = Color3.fromRGB(152, 102, 64),
	trunkB = Color3.fromRGB(128, 84, 52),
	leafA = Color3.fromRGB(86, 178, 82),
	leafB = Color3.fromRGB(108, 200, 96),
	cloud = Color3.fromRGB(250, 252, 255),
	fence = Color3.fromRGB(172, 122, 78),
	lampPost = Color3.fromRGB(90, 70, 60),
	glow = Color3.fromRGB(255, 214, 110),
}

local tiles: { overlay: any, grey: any, strong: any }? = nil

local function decodeHex(hex: string): buffer
	local n = #hex // 2
	local buf = buffer.create(n)
	local val = table.create(128, 0)
	for c = 48, 57 do
		val[c] = c - 48
	end
	for c = 97, 102 do
		val[c] = c - 87
	end
	local STEP = 4000
	for start = 1, #hex, STEP do
		local bytes = { string.byte(hex, start, math.min(#hex, start + STEP - 1)) }
		local at = (start - 1) // 2
		for k = 1, #bytes, 2 do
			buffer.writeu8(buf, at + (k - 1) // 2, val[bytes[k]] * 16 + val[bytes[k + 1]])
		end
	end
	return buf
end

local function loadImage(file: string, size: number): any
	local hex = HttpService:GetAsync(Swatch.SERVER .. file .. "?t=" .. tostring(os.clock()))
	local image = AssetService:CreateEditableImage({ Size = Vector2.new(size, size) })
	image:WritePixelsBuffer(Vector2.zero, Vector2.new(size, size), decodeHex(hex))
	return image
end

function Swatch.loadTiles(): any
	if not tiles then
		tiles = {
			overlay = loadImage("tile_overlay_512.hex", 512),
			grey = loadImage("tile_grey_512.hex", 512),
			strong = loadImage("tile_overlay_strong_512.hex", 512),
		}
	end
	return tiles
end

-- Our one custom material. It is used by name on parts, never as a global override.
function Swatch.material(): MaterialVariant
	local t = Swatch.loadTiles()
	local old = MaterialService:FindFirstChild(Swatch.MATERIAL_NAME)
	if old then
		old:Destroy()
	end
	local mv = Instance.new("MaterialVariant")
	mv.Name = Swatch.MATERIAL_NAME
	mv.BaseMaterial = Enum.Material.SmoothPlastic
	mv.StudsPerTile = Swatch.SQUARE * 2
	mv.MaterialPattern = Enum.MaterialPattern.Regular;
	(mv :: any).ColorMapContent = Content.fromObject(t.grey)
	mv.Parent = MaterialService
	return mv
end

-- Which face of a flat triangle from Kit.triangle points up.
local function topFace(p: BasePart): Enum.NormalId
	if p:IsA("WedgePart") then
		return if p.CFrame.XVector.Y > 0 then Enum.NormalId.Right else Enum.NormalId.Left
	end
	return Enum.NormalId.Top
end

function Swatch.texture(part: BasePart, face: Enum.NormalId, tileU: number?, tileV: number?, offsetU: number?, offsetV: number?, strong: boolean?): Texture
	local t = Swatch.loadTiles()
	local tex = Instance.new("Texture")
	tex.Name = "Tile_" .. face.Name
	tex.Face = face
	tex.StudsPerTileU = tileU or Swatch.SQUARE * 2
	tex.StudsPerTileV = tileV or Swatch.SQUARE * 2
	tex.OffsetStudsU = offsetU or 0
	tex.OffsetStudsV = offsetV or 0;
	(tex :: any).ColorMapContent = Content.fromObject(if strong then t.strong else t.overlay)
	tex.Parent = part
	return tex
end

-- Wall samples for the mid and dark biomes (added after the CP1 council review): the soft tile next to the
-- strong one, and the two motifs that replace the tile where walls are near black: glowing edge lines and
-- glowing cracks. Colours come from bible_data.json. `origin` is the middle of the row at ground level.
function Swatch.darkSamples(origin: Vector3): Folder
	local root = Kit.folder(nil, "Swatch_DarkBiomes")
	local W, H = 32, 24
	local samples = {
		{ name = "CrystalFalls_soft", wall = Color3.fromHex("#1E6068"), cap = Color3.fromHex("#34B39A"), strong = false },
		{ name = "CrystalFalls_strong", wall = Color3.fromHex("#2A7F8A"), cap = Color3.fromHex("#34B39A"), strong = true },
		{ name = "NeonGrid_lines", wall = Color3.fromHex("#22366A"), cap = Color3.fromHex("#2E4F96"), strong = true, lines = Color3.fromHex("#29E6FF"), windows = Color3.fromHex("#E6E21A") },
		{ name = "EmberCore_cracks", wall = Color3.fromHex("#4A3436"), cap = Color3.fromHex("#6B4A3E"), strong = true, cracks = Color3.fromHex("#FF8A1F") },
		{ name = "VoidIsles_specks", wall = Color3.fromHex("#4A2E7A"), cap = Color3.fromHex("#6B4FA8"), strong = true, specks = Color3.fromHex("#F23CE0") },
	}
	for i, s in samples do
		local x = (i - (#samples + 1) / 2) * (W + 8)
		local base = CFrame.new(origin + Vector3.new(x, 0, 0))
		local wall = Kit.box(root, s.name, Vector3.new(W, H, 4), base * CFrame.new(0, H / 2, 0), { color = s.wall, kit = "swatch_wall" })
		Swatch.texture(wall, Enum.NormalId.Back, nil, nil, nil, nil, s.strong)
		local cap = Kit.box(root, s.name .. "_Cap", Vector3.new(W + 2, 4, 6), base * CFrame.new(0, H + 2, 0), { color = s.cap, kit = "swatch_cap" })
		Swatch.texture(cap, Enum.NormalId.Back, nil, nil, nil, nil, s.strong)
		Kit.box(root, s.name .. "_Floor", Vector3.new(W + 2, 1, 16), base * CFrame.new(0, -0.5, 8), { color = s.wall:Lerp(Color3.new(0, 0, 0), 0.25), kit = "swatch_floor" })
		local z = 2.15
		local function neon(name: string, size: Vector3, px: number, py: number, color: Color3)
			Kit.box(root, s.name .. "_" .. name, size, base * CFrame.new(px, py, z), { color = color, material = Enum.Material.Neon, kit = "swatch_glow" })
		end
		if s.lines then
			-- glowing lines on the tile grid, every two squares, and a few lit windows
			for gx = -W / 2 + 8, W / 2 - 8, 8 do
				neon("LineV", Vector3.new(0.4, H, 0.3), gx, H / 2, s.lines)
			end
			for gy = 8, H - 8, 8 do
				neon("LineH", Vector3.new(W, 0.4, 0.3), 0, gy, s.lines)
			end
			for _, w in { { -10, 14 }, { 6, 6 }, { 10, 18 } } do
				neon("Window", Vector3.new(2.4, 2.4, 0.3), w[1], w[2], s.windows)
			end
		end
		if s.cracks then
			-- a stepped crack made of short glowing blocks
			local px, py = -9, 22
			for step = 1, 9 do
				local horizontal = step % 2 == 0
				local len = if horizontal then 4 else 3
				neon("Crack", if horizontal then Vector3.new(len, 0.8, 0.3) else Vector3.new(0.8, len, 0.3), px + (if horizontal then len / 2 else 0), py - (if horizontal then 0 else len / 2), s.cracks)
				if horizontal then
					px += len
				else
					py -= len
				end
			end
		end
		if s.specks then
			local rng = Random.new(7)
			for _ = 1, 14 do
				neon("Speck", Vector3.new(0.8, 0.8, 0.3), rng:NextInteger(-14, 14), rng:NextInteger(2, H - 2), s.specks)
			end
		end
		Kit.label(cap, s.name, 5, 16)
	end
	return root
end

-- Puts the pattern on one part. `faces` lists the faces a player can see ("Up" means the top of any piece).
function Swatch.apply(option: string, part: BasePart, faces: { string }, tileU: number?)
	if option == "Material" then
		part.Material = Enum.Material.SmoothPlastic
		part.MaterialVariant = Swatch.MATERIAL_NAME
	elseif option == "Texture" then
		for _, f in faces do
			local face = if f == "Up" then topFace(part) else (Enum.NormalId :: any)[f]
			-- on the flat triangles and on tops the tile stays square; on walls U may be fitted to the ring
			Swatch.texture(part, face, if f == "Up" then nil else tileU)
		end
	end
end

-- A wall or floor made of one part per checker square (option "Parts").
local function tiled(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, look: any)
	local sq = Swatch.SQUARE
	local dark = color:Lerp(Color3.new(0, 0, 0), Swatch.DARKEN)
	-- split along the two largest axes
	local nx, ny, nz = math.max(1, math.round(size.X / sq)), math.max(1, math.round(size.Y / sq)), math.max(1, math.round(size.Z / sq))
	local thin = math.min(size.X, size.Y, size.Z)
	if thin == size.X then
		nx = 1
	elseif thin == size.Y then
		ny = 1
	else
		nz = 1
	end
	for ix = 1, nx do
		for iy = 1, ny do
			for iz = 1, nz do
				local cell = Vector3.new(size.X / nx, size.Y / ny, size.Z / nz)
				local offset = Vector3.new((ix - (nx + 1) / 2) * cell.X, (iy - (ny + 1) / 2) * cell.Y, (iz - (nz + 1) / 2) * cell.Z)
				local l = table.clone(look)
				l.color = if (ix + iy + iz) % 2 == 0 then color else dark
				Kit.box(parent, name, cell, cf * CFrame.new(offset), l)
			end
		end
	end
end

-- The sample scene: checkered ground and path, a cliff with a cap and an uneven lip, a tree, a cloud, a fence
-- and one glowing prop. `origin` is the middle of the ground at ground level.
function Swatch.scene(option: string, origin: Vector3): Folder
	local P = Swatch.Palette
	local root = Kit.folder(nil, "Swatch_" .. option)
	root:SetAttribute("Option", option)
	local base = CFrame.new(origin)
	local function surface(name: string, size: Vector3, cf: CFrame, color: Color3, faces: { string }, collide: boolean?)
		local look = { color = color, collide = collide, kit = "swatch_" .. name }
		if option == "Parts" then
			tiled(root, name, size, cf, color, look)
		else
			Swatch.apply(option, Kit.box(root, name, size, cf, look), faces)
		end
	end
	surface("Ground", Vector3.new(48, 4, 48), base * CFrame.new(0, -2, 0), P.grass, { "Top" }, true)
	surface("Path", Vector3.new(8, 4, 48), base * CFrame.new(-12, -1.9, 0), P.sand, { "Top" })
	surface("Cliff", Vector3.new(32, 24, 12), base * CFrame.new(4, 12, -18), P.cliff, { "Back", "Left", "Right" }, true)
	surface("Cap", Vector3.new(34, 4, 14), base * CFrame.new(4, 26, -18), P.cap, { "Top", "Back", "Left", "Right" })
	-- the uneven lip: blocks of the cap colour hanging over the cliff face
	for i, lip in { { -9, 8, 4 }, { -1, 4, 2 }, { 5, 8, 6 }, { 13, 4, 3 } } do
		surface("Lip" .. i, Vector3.new(lip[2], lip[3], 1), base * CFrame.new(4 + lip[1], 24 - lip[3] / 2, -11.5), P.cap, { "Back" })
	end
	-- tree: segmented trunk and flat leaf slabs
	local tree = base * CFrame.new(14, 0, 8)
	for s = 1, 4 do
		Kit.box(root, "Trunk" .. s, Vector3.new(3, 4, 3), tree * CFrame.new(0, s * 4 - 2, 0), { color = if s % 2 == 1 then P.trunkA else P.trunkB, kit = "tree_block" })
	end
	Kit.box(root, "Leaf1", Vector3.new(14, 3, 14), tree * CFrame.new(0, 17.5, 0), { color = P.leafA, kit = "tree_block" })
	Kit.box(root, "Leaf2", Vector3.new(10, 3, 10), tree * CFrame.new(1, 20.5, -1), { color = P.leafB, kit = "tree_block" })
	Kit.box(root, "Leaf3", Vector3.new(6, 3, 6), tree * CFrame.new(-1, 23.5, 1), { color = P.leafA, kit = "tree_block" })
	-- cloud: a few flat blocks
	local cloud = base * CFrame.new(-10, 38, -6)
	for i, c in { { 0, 0, 0, 16, 3, 8 }, { 5, 2.5, 1, 10, 3, 6 }, { -6, 1.5, -1, 8, 3, 6 }, { 1, -2, 2, 10, 2, 5 } } do
		local part = Kit.box(root, "Cloud" .. i, Vector3.new(c[4], c[5], c[6]), cloud * CFrame.new(c[1], c[2], c[3]), { color = P.cloud, kit = "cloud_block" })
		part:SetAttribute("LF_AllowFloat", true)
	end
	-- fence: posts and rails
	local fence = base * CFrame.new(2, 0, 16)
	for i = 0, 4 do
		Kit.box(root, "FencePost" .. i, Vector3.new(1.4, 5, 1.4), fence * CFrame.new(i * 6 - 12, 2.5, 0), { color = P.fence, kit = "fence_post" })
	end
	for _, y in { 2, 4 } do
		Kit.box(root, "FenceRail", Vector3.new(24, 0.8, 0.6), fence * CFrame.new(0, y, 0), { color = P.fence, kit = "fence_rail" })
	end
	-- one glowing prop: a lantern on a post
	local lamp = base * CFrame.new(-4, 0, 6)
	Kit.box(root, "LampPost", Vector3.new(1.2, 8, 1.2), lamp * CFrame.new(0, 4, 0), { color = P.lampPost, kit = "lamp" })
	local glow = Kit.box(root, "LampGlow", Vector3.new(3, 3, 3), lamp * CFrame.new(0, 9.5, 0), { color = P.glow, material = Enum.Material.Neon, kit = "lamp" })
	Kit.box(root, "LampCap", Vector3.new(4, 1, 4), lamp * CFrame.new(0, 11.5, 0), { color = P.lampPost, kit = "lamp" })
	local light = Instance.new("PointLight")
	light.Color = P.glow
	light.Range = 18
	light.Brightness = 1.2
	light.Shadows = false
	light.Parent = glow
	return root
end

-- Three sides of the pit ring (a cliff with a cap) so one joint can be inspected up close.
-- `fit` stretches the tile sideways so a whole number of squares fits every side (Texture option only).
function Swatch.joint(option: string, cfg: any, fit: boolean): Folder
	local P = Swatch.Palette
	local root = Kit.folder(nil, "Joint_" .. option .. (if fit then "_fitted" else ""))
	local apothem = cfg.PIT_RADIUS
	local skip = {}
	for i = 2, cfg.PIT_SIDES - 2 do
		skip[i] = true
	end
	local side = Kit.halfSide(cfg, apothem) * 2
	local squares = math.round(side / Swatch.SQUARE)
	local tileU = if fit then side / squares * 2 else nil
	local walls = Kit.ringWall(root, cfg, "Cliff", apothem, 20, 24, 8, { color = P.cliff, kit = "ring_wall" }, skip)
	for _, w in walls do
		Swatch.apply(option, w, { "Back" }, tileU)
	end
	local caps = Kit.folder(root, "Cap")
	Kit.ringSolid(caps, cfg, "Cap", apothem - 1, apothem + 12, 24, 4, { color = P.cap, kit = "ring_cap" }, skip)
	for _, c in caps:GetChildren() do
		if c:IsA("BasePart") then
			Swatch.apply(option, c, if c:IsA("WedgePart") then { "Up" } else { "Up", "Back" }, tileU)
		end
	end
	root:SetAttribute("SideLength", side)
	root:SetAttribute("SquaresPerSide", squares)
	return root
end

-- Dresses the shell of a greybox band (cliffs, backdrop, caps, slab) with one option, for measurements.
function Swatch.dressBand(option: string, band: Instance): number
	local added = 0
	for _, d in band:GetDescendants() do
		if d:IsA("BasePart") and (d.Parent.Name == "Shell" or d.Parent.Name == "Terraces") then
			local faces = if d.Name:find("^Cap") or d.Name:find("^Slab") then { "Up", "Back" } else { "Back" }
			if d:IsA("WedgePart") then
				faces = { "Up" }
			end
			Swatch.apply(option, d, faces)
			added += if option == "Texture" then #faces else 0
		end
	end
	return added
end

-- All ten biome palettes on real walls (added after the CP1 council review), from BiomePalette (generated by
-- bible_build.py). Per biome: the backdrop bands behind, a wall with its tile, a cap with an uneven lip, a dig
-- floor of base and alternate blocks with one ore block, an accent block and a glow piece (plus the wall motif
-- where the wall is too dark for the tile alone). `origin` is the middle of the row at floor level.
function Swatch.paletteWalls(origin: Vector3, palette: { any }): Folder
	local root = Kit.folder(nil, "Swatch_PaletteWalls")
	local W, H, GAP = 24, 24, 6
	for i, p in palette do
		local x = (i - (#palette + 1) / 2) * (W + GAP)
		local base = CFrame.new(origin + Vector3.new(x, 0, 0))
		local strong = p.tile == "strong"
		-- backdrop: five flat bands behind the wall
		for k, c in p.backdrop do
			local bandH = (H + 16) / #p.backdrop
			Kit.box(root, p.name .. "_Back" .. k, Vector3.new(W + GAP, bandH, 1), base * CFrame.new(0, H + 16 - (k - 0.5) * bandH, -10), { color = c, kit = "swatch_back" })
		end
		local wall = Kit.box(root, p.name .. "_Wall", Vector3.new(W, H, 4), base * CFrame.new(0, H / 2, -6), { color = p.cliff, kit = "swatch_wall" })
		Swatch.texture(wall, Enum.NormalId.Back, nil, nil, nil, nil, strong)
		local cap = Kit.box(root, p.name .. "_Cap", Vector3.new(W + 2, 3, 7), base * CFrame.new(0, H + 1.5, -5.5), { color = p.cap, kit = "swatch_cap" })
		Swatch.texture(cap, Enum.NormalId.Back, nil, nil, nil, nil, strong)
		Swatch.texture(cap, Enum.NormalId.Top, nil, nil, nil, nil, strong)
		for k, lip in { { -7, 6, 3 }, { 1, 4, 1.5 }, { 7, 6, 4 } } do
			Kit.box(root, p.name .. "_Lip" .. k, Vector3.new(lip[2], lip[3], 1), base * CFrame.new(lip[1], H - lip[3] / 2, -1.5), { color = p.cap, kit = "swatch_cap" })
		end
		-- dig floor: 4-stud blocks in base and alternate colours, one ore block
		for gx = 1, 6 do
			for gz = 1, 3 do
				local ore = gx == 4 and gz == 2
				local c = if ore then (p.orePart or p.ore) elseif (gx + gz) % 2 == 0 then p.digBase else p.digAlternate
				Kit.box(root, p.name .. "_Dig", Vector3.new(4, 4, 4), base * CFrame.new(-W / 2 + (gx - 0.5) * 4, -2, -4 + (gz - 0.5) * 4), { color = c, material = if ore then Enum.Material.Neon else nil, kit = "swatch_dig" })
			end
		end
		Kit.box(root, p.name .. "_Accent", Vector3.new(4, 6, 4), base * CFrame.new(-7, 3, -1), { color = p.accent, kit = "swatch_accent" })
		Kit.box(root, p.name .. "_Glow", Vector3.new(2, 8, 2), base * CFrame.new(8, 4, -1), { color = p.glowPart or p.glow, material = Enum.Material.Neon, kit = "swatch_glow" })
		if p.motif ~= "" then
			local z = -3.85
			if string.find(p.motif, "lines") then
				for gx = -W / 2 + 8.4258, W / 2 - 1, 8.4258 do
					Kit.box(root, p.name .. "_LineV", Vector3.new(0.4, H, 0.3), base * CFrame.new(gx, H / 2, z), { color = p.glowPart or p.glow, material = Enum.Material.Neon, kit = "swatch_glow" })
				end
				for _, wy in { { -6, 15 }, { 3, 7 }, { 7, 18 } } do
					Kit.box(root, p.name .. "_Window", Vector3.new(2.4, 2.4, 0.3), base * CFrame.new(wy[1], wy[2], z), { color = p.accent, material = Enum.Material.Neon, kit = "swatch_glow" })
				end
			elseif string.find(p.motif, "cracks") then
				local px, py = -8, 21
				for step = 1, 9 do
					local horizontal = step % 2 == 0
					local len = if horizontal then 4 else 3
					Kit.box(root, p.name .. "_Crack", if horizontal then Vector3.new(len, 0.8, 0.3) else Vector3.new(0.8, len, 0.3), base * CFrame.new(px + (if horizontal then len / 2 else 0), py - (if horizontal then 0 else len / 2), z), { color = p.glowPart or p.glow, material = Enum.Material.Neon, kit = "swatch_glow" })
					if horizontal then
						px += len
					else
						py -= len
					end
				end
			elseif string.find(p.motif, "specks") then
				local rng = Random.new(7)
				for _ = 1, 14 do
					Kit.box(root, p.name .. "_Speck", Vector3.new(1.2, 1.2, 0.3), base * CFrame.new(rng:NextInteger(-10, 10), rng:NextInteger(2, H - 2), z), { color = p.accent, material = Enum.Material.Neon, kit = "swatch_glow" })
				end
			end
		end
		Kit.label(cap, p.name, 4, 16)
	end
	return root
end

return Swatch
