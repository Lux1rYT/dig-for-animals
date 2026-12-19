--!nonstrict
-- Dig for Animals spec: PlotLayout (where animals stand on a plot, phase S2). Pure logic.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local PlotLayout = require(Game.Pure.PlotLayout)
local GameConfig = require(Game.GameConfig)

local P = GameConfig.Plot

local function a(uid, w, d, t)
	return { uid = uid, w = w, d = d, t = t or 0 }
end

local function inside(p, r, w, d)
	return p.x - w / 2 >= r[1] - 1e-6 and p.x + w / 2 <= r[2] + 1e-6 and p.z - d / 2 >= r[3] - 1e-6 and p.z + d / 2 <= r[4] + 1e-6
end

local function overlap(p, aw, ad, q, bw, bd)
	return math.abs(p.x - q.x) < (aw + bw) / 2 and math.abs(p.z - q.z) < (ad + bd) / 2
end

-- the footprint as placed (giants are side-on and may be scaled)
local function placed(p, an)
	local w, d = an.w * p.scale, an.d * p.scale
	if p.yaw == 90 then
		w, d = d, w
	end
	return w, d
end

return function()
	describe("PlotLayout.layout", function()
		it("puts small animals on the spot markers, oldest first", function()
			local list = { a("b", 4, 6, 20), a("a", 3, 5, 10), a("c", 5, 5, 30) }
			local out = PlotLayout.layout(list, 0, P)
			expect(out.a.area).to.equal("spot")
			expect(out.a.spot).to.equal(1)
			expect(out.b.spot).to.equal(2)
			expect(out.c.spot).to.equal(3)
			local s1 = PlotLayout.spots(P)[1]
			expect(out.a.x).to.equal(s1[1])
			expect(out.a.z).to.equal(s1[2])
		end)

		it("gives the same places whatever order the list arrives in", function()
			local list = {}
			for i = 1, 20 do
				table.insert(list, a(`u{i}`, 3 + (i % 5) * 3, 4 + (i % 4) * 4, i))
			end
			local reversed = {}
			for i = #list, 1, -1 do
				table.insert(reversed, list[i])
			end
			local one, two = PlotLayout.layout(list, 1, P), PlotLayout.layout(reversed, 1, P)
			for uid, p in one do
				expect(two[uid].x).to.equal(p.x)
				expect(two[uid].z).to.equal(p.z)
				expect(two[uid].area).to.equal(p.area)
			end
		end)

		it("places every animal, inside its area, with no two overlapping", function()
			local list = {}
			for i = 1, 30 do
				table.insert(list, a(`u{i}`, 2 + (i % 6) * 2.5, 3 + (i % 5) * 3, i))
			end
			table.insert(list, a("big", 18, 26, 99))
			for _, open in { 0, 1, 2 } do
				local out = PlotLayout.layout(list, open, P)
				local byUid = {}
				for _, an in list do
					byUid[an.uid] = an
					expect(out[an.uid]).to.be.ok()
				end
				local uids = {}
				for uid in out do
					table.insert(uids, uid)
				end
				for i = 1, #uids do
					local p, an = out[uids[i]], byUid[uids[i]]
					local w, d = placed(p, an)
					if p.area == "paddock" then
						expect(inside(p, P.paddock, w, d)).to.equal(true)
					elseif p.area == "expansion1" then
						expect(open >= 1).to.equal(true)
						expect(inside(p, P.expansions[1], w, d)).to.equal(true)
					elseif p.area == "expansion2" then
						expect(open >= 2).to.equal(true)
						expect(inside(p, P.expansions[2], w, d)).to.equal(true)
					elseif p.area == "giant" then
						expect(inside(p, P.giants, w, d)).to.equal(true)
					end
					for j = i + 1, #uids do
						local q, bn = out[uids[j]], byUid[uids[j]]
						local bw, bd = placed(q, bn)
						expect(overlap(p, w, d, q, bw, bd)).to.equal(false)
					end
				end
			end
		end)

		it("keeps clear of the plot's props", function()
			local list = {}
			for i = 1, 14 do
				table.insert(list, a(`m{i}`, 13, 13, i)) -- too big for a spot: free ground only
			end
			local out = PlotLayout.layout(list, 2, P)
			for _, an in list do
				local p = out[an.uid]
				if p.area ~= "giant" then
					for _, b in P.blockers do
						expect(overlap(p, an.w, an.d, { x = b[1], z = b[2] }, b[3], b[4])).to.equal(false)
					end
				end
			end
		end)

		it("uses an expansion only once it is open", function()
			local list = {}
			for i = 1, 12 do
				table.insert(list, a(`s{i}`, 4, 4, i))
			end
			for i = 1, 6 do
				table.insert(list, a(`m{i}`, 14, 14, 100 + i))
			end
			local closed = PlotLayout.layout(list, 0, P)
			local opened = PlotLayout.layout(list, 1, P)
			local inExp = 0
			for _, p in closed do
				expect(p.area == "expansion1" or p.area == "expansion2").to.equal(false)
			end
			for _, p in opened do
				if p.area == "expansion1" then
					inExp += 1
				end
			end
			expect(inExp > 0).to.equal(true)
		end)

		it("stands a giant side-on behind the paddock, and shrinks one too big for the giants' area", function()
			local out = PlotLayout.layout({ a("rex", 14, 90, 1), a("dragon", 30, 134, 2) }, 0, P)
			expect(out.rex.area).to.equal("giant")
			expect(out.rex.yaw).to.equal(90)
			expect(out.rex.scale).to.equal(1)
			expect(out.rex.z > P.paddock[4]).to.equal(true)
			expect(out.dragon.area).to.equal("giant")
			expect(out.dragon.scale < 1).to.equal(true)
			expect(out.dragon.scale >= P.giantMinScale).to.equal(true)
			expect(134 * out.dragon.scale <= P.giants[2] - P.giants[1]).to.equal(true)
		end)

		it("keeps the back of the plot for giants, so two Huge giants and a full expansion never overlap", function()
			-- the 2026-12-05 play test: a Huge Core Dragon and a Huge T-Rex fell back to one overlapping spot because the
			-- expansion's animals had taken the front of the giants' area first
			local list = { a("dragon", 60, 172, 1), a("rex", 40, 136, 2), a("bear", 19, 39, 3) }
			for i = 1, 12 do
				table.insert(list, a(`s{i}`, 4, 4, 10 + i))
			end
			for i = 1, 6 do
				table.insert(list, a(`m{i}`, 14, 18, 30 + i))
			end
			local out = PlotLayout.layout(list, 1, P)
			local byUid = {}
			for _, an in list do
				byUid[an.uid] = an
			end
			expect(out.dragon.area).to.equal("giant")
			expect(out.rex.area).to.equal("giant")
			for _, uid in { "dragon", "rex" } do
				local w, d = placed(out[uid], byUid[uid])
				expect(inside(out[uid], P.giants, w, d)).to.equal(true)
			end
			local uids = {}
			for uid in out do
				table.insert(uids, uid)
			end
			for i = 1, #uids do
				local p, an = out[uids[i]], byUid[uids[i]]
				local w, d = placed(p, an)
				for j = i + 1, #uids do
					local q, bn = out[uids[j]], byUid[uids[j]]
					local bw, bd = placed(q, bn)
					expect(overlap(p, w, d, q, bw, bd)).to.equal(false)
				end
			end
		end)
	end)

	describe("PlotLayout.openFor", function()
		-- fence levels (2026-12-18): a plot holds 10 to 20, so only Expansion1 opens (at 14, fence level 3)
		it("opens Expansion1 at 13; Expansion2 never opens on a plot of at most 20 (decision 5, fence levels)", function()
			expect(PlotLayout.openFor(10, P)).to.equal(0)
			expect(PlotLayout.openFor(12, P)).to.equal(0)
			expect(PlotLayout.openFor(13, P)).to.equal(1)
			expect(PlotLayout.openFor(14, P)).to.equal(1)
			expect(PlotLayout.openFor(20, P)).to.equal(1)
			expect(PlotLayout.openFor(30, P)).to.equal(1)
		end)
	end)
end
