--!nonstrict
-- Dig for Animals spec: the three launch passes and the launch codes (S5, 2026-12-12; Max's picks 2026-12-10).
-- Config shape, the Fast Dig speed in DropMath.timeline, and the code list's rules. Pure logic and config.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Game = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(Game.GameConfig)
local DropMath = require(Game.Pure.DropMath)
local LihFolkConfig = require(ReplicatedStorage:WaitForChild("LihFolkConfig"))
local Secrets = require(ServerStorage:WaitForChild("LihFolkSecrets"))
local VendorCodes = require(ServerScriptService:WaitForChild("LihFolk"):WaitForChild("Codes"))
local Fixture = require(script.Parent.WorldFixture)

return function()
	local P = GameConfig.Passes

	describe("GameConfig.Passes", function()
		it("has Max's three passes, each with an id slot and a Shop entry", function()
			expect(#P.order).to.equal(3)
			for _, key in { "DoubleCoins", "FastDig", "Vip" } do
				expect(table.find(P.order, key) ~= nil).to.equal(true)
				expect(type(GameConfig.PassIds[key])).to.equal("number")
				expect(LihFolkConfig.Shop.passes[key].id).to.equal(GameConfig.PassIds[key])
				expect(type(P[key].title)).to.equal("string")
				expect(type(P[key].icon)).to.equal("string")
			end
		end)
		it("gates only x2 Coins as a paid modifier (Max: hidden for restricted accounts)", function()
			expect(LihFolkConfig.Shop.passes.DoubleCoins.paidModifier).to.equal(true)
			expect(LihFolkConfig.Shop.passes.FastDig.paidModifier).to.equal(nil)
			expect(LihFolkConfig.Shop.passes.Vip.paidModifier).to.equal(nil)
		end)
		it("doubles income and makes the drop 1.5x faster", function()
			expect(P.DoubleCoins.incomeMultiplier).to.equal(2)
			expect(P.FastDig.speed).to.equal(1.5)
		end)
	end)

	describe("DropMath.timeline with the Fast Dig speed", function()
		local D = GameConfig.Drop
		local rows = Fixture.rows()
		it("is unchanged at speed 1 or without a speed", function()
			for _, depth in { 40, 300, rows[#rows].to - 5 } do
				local a = DropMath.timeline(D, rows, depth)
				local b = DropMath.timeline(D, rows, depth, 1)
				expect(b.landAt).to.equal(a.landAt)
				expect(b.total).to.equal(a.total)
				expect(#b.samples).to.equal(#a.samples)
			end
		end)
		it("shortens only the fall: the throw and the landing keep their time", function()
			for _, depth in { 40, 300, rows[#rows].to - 5 } do
				local slow = DropMath.timeline(D, rows, depth)
				local fast = DropMath.timeline(D, rows, depth, P.FastDig.speed)
				expect(fast.fallAt).to.equal(slow.fallAt)
				local fallSlow, fallFast = slow.landAt - slow.fallAt, fast.landAt - fast.fallAt
				expect(fallFast < fallSlow).to.equal(true)
				-- 1/speed of the fall, give or take the sample step on each stretch
				expect(math.abs(fallFast - fallSlow / P.FastDig.speed) <= 0.1 * #slow.events).to.equal(true)
				expect(fast.total - fast.landAt).to.equal(slow.total - slow.landAt)
				expect(fast.samples[#fast.samples]).to.equal(slow.samples[#slow.samples])
			end
		end)
		it("never runs slower than speed 1", function()
			local a = DropMath.timeline(D, rows, 300)
			local b = DropMath.timeline(D, rows, 300, 0.5)
			expect(b.landAt).to.equal(a.landAt)
		end)
	end)

	describe("the launch codes (ServerStorage.LihFolkSecrets)", function()
		local C = Secrets.Codes
		it("has DIGIN on, MERRYDIG Dec 24 to Jan 7, 1KLIKES held", function()
			expect(C.codes.DIGIN.enabled).to.equal(true)
			expect(C.codes.DIGIN.startsAt).to.equal(nil)
			expect(C.codes.DIGIN.expiresAt).to.equal(nil)
			expect(C.codes.MERRYDIG.enabled).to.equal(true)
			expect(os.date("!%Y-%m-%d", C.codes.MERRYDIG.startsAt)).to.equal("2026-12-24")
			expect(os.date("!%Y-%m-%d", C.codes.MERRYDIG.expiresAt - 1)).to.equal("2027-01-07")
			expect(C.codes["1KLIKES"].enabled).to.equal(false)
		end)
		it("writes every code normalised, with known rewards", function()
			for key, def in C.codes do
				expect(VendorCodes.normalise(key)).to.equal(key)
				expect(#def.rewards > 0).to.equal(true)
				for _, r in def.rewards do
					expect(r.kind == "luckyHour" or r.kind == "item" or r.kind == "income").to.equal(true)
				end
			end
		end)
		it("gives only real, free items (launch review 2026-12-12)", function()
			local catalog = LihFolkConfig.Inventory.items
			for _, def in C.codes do
				for _, r in def.rewards do
					if r.kind == "item" then
						expect(catalog[r.item] ~= nil).to.equal(true)
						-- a code never hands out the Robux-bought variant (the free Rainbow Cake is its own item)
						expect(GameConfig.Snacks[r.item] == nil or GameConfig.Snacks[r.item].paid ~= true).to.equal(true)
					end
				end
			end
		end)
		it("reads typed codes trimmed and case-insensitively", function()
			expect(VendorCodes.normalise(" digin ")).to.equal("DIGIN")
			expect(VendorCodes.normalise("Merry Dig")).to.equal("MERRYDIG")
			expect(VendorCodes.normalise("x")).to.equal(nil)
			expect(VendorCodes.normalise("DIG-IN")).to.equal(nil)
		end)
		it("hides MERRYDIG before Dec 24, expires it after Jan 7, refuses a second use", function()
			local m = C.codes.MERRYDIG
			expect(VendorCodes.check(m, nil, m.startsAt - 1)).to.equal("NotFound")
			expect(VendorCodes.check(m, nil, m.startsAt)).to.equal(nil)
			expect(VendorCodes.check(m, nil, m.expiresAt)).to.equal("Expired")
			expect(VendorCodes.check(m, m.startsAt + 5, m.startsAt + 10)).to.equal("AlreadyRedeemed")
		end)
		it("keeps the code list out of ReplicatedStorage (clients must not read held codes)", function()
			expect(GameConfig.Codes).to.equal(nil)
			expect(LihFolkConfig.Codes).to.equal(nil)
		end)
	end)
end
