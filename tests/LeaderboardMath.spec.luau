--!nonstrict
-- Dig for Animals spec: LeaderboardMath. Pure logic only (the leaderboards' display rules).
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Game = ReplicatedStorage:WaitForChild("Game")
local LeaderboardMath = require(Game.Pure.LeaderboardMath)
local GameConfig = require(Game.GameConfig)

local TEXT = { rank = "#%d", unranked = "%d+", unlisted = "-" }

local function big(n)
	return tostring(n)
end

local function rows(n, firstUserId)
	local out = {}
	for i = 1, n do
		table.insert(out, { rank = i, userId = firstUserId + i - 1, displayName = "P" .. i, value = 1000 - i })
	end
	return out
end

return function()
	describe("LeaderboardMath.minutes", function()
		it("writes minutes, then hours and minutes, rounded down", function()
			expect(LeaderboardMath.minutes(0, big)).to.equal("0m")
			expect(LeaderboardMath.minutes(45.9, big)).to.equal("45m")
			expect(LeaderboardMath.minutes(60, big)).to.equal("1h")
			expect(LeaderboardMath.minutes(725, big)).to.equal("12h 5m")
			expect(LeaderboardMath.minutes(99 * 60 + 59, big)).to.equal("99h 59m")
		end)
		it("writes hours only from 100 hours, through the number format", function()
			expect(LeaderboardMath.minutes(412 * 60 + 30, big)).to.equal("412h")
		end)
		it("never shows a negative, NaN or infinite time", function()
			expect(LeaderboardMath.minutes(-5, big)).to.equal("0m")
			expect(LeaderboardMath.minutes(0 / 0, big)).to.equal("0m")
			expect(LeaderboardMath.minutes(math.huge, big)).to.equal("0m")
		end)
	end)

	describe("LeaderboardMath.place", function()
		it("shows nothing before the first read", function()
			expect(LeaderboardMath.place(nil, false, 7, 50, TEXT)).to.equal("")
			expect(LeaderboardMath.place(rows(3, 1), false, 2, 50, TEXT)).to.equal("")
		end)
		it("finds the viewer's own row", function()
			expect(LeaderboardMath.place(rows(20, 100), true, 112, 50, TEXT)).to.equal("#13")
		end)
		it("says 50+ when a full read leaves the viewer out, and - when the board has room", function()
			expect(LeaderboardMath.place(rows(50, 100), true, 7, 50, TEXT)).to.equal("50+")
			expect(LeaderboardMath.place(rows(12, 100), true, 7, 50, TEXT)).to.equal("-")
			expect(LeaderboardMath.place({}, true, 7, 50, TEXT)).to.equal("-")
		end)
	end)

	describe("LeaderboardMath.clean", function()
		it("keeps good rows and drops bad ones", function()
			local raw = {
				{ rank = 1, userId = 5, displayName = "Ana", value = 10 },
				{ rank = 2, userId = 6, displayName = 42, value = 9 },
				{ rank = 3, userId = 7, displayName = "Bo", value = 0 / 0 },
				"not a row",
				{ rank = 5, userId = 9, displayName = "Cy", value = 7 },
			}
			local out = LeaderboardMath.clean(raw, 100, 32)
			expect(#out).to.equal(2)
			expect(out[1].displayName).to.equal("Ana")
			expect(out[2].userId).to.equal(9)
		end)
		it("refuses what is not a list, caps the rows and cuts long names whole", function()
			expect(LeaderboardMath.clean("rows", 100, 32)).to.equal(nil)
			expect(#LeaderboardMath.clean(rows(150, 1), 100, 32)).to.equal(100)
			local out = LeaderboardMath.clean({ { rank = 1, userId = 1, displayName = "ÅÄÖabc", value = 1 } }, 100, 4)
			expect(out[1].displayName).to.equal("ÅÄÖa")
		end)
	end)

	describe("GameConfig.Leaderboards", function()
		it("has three boards with unique ids and store names that fit", function()
			local seen = {}
			for _, board in GameConfig.Leaderboards.boards do
				expect(seen[board.id]).to.equal(nil)
				seen[board.id] = true
				expect(#board.storeName <= 40).to.equal(true)
				expect(string.match(board.id, "^[%w_]+$") ~= nil).to.equal(true)
			end
			expect(#GameConfig.Leaderboards.boards).to.equal(3)
		end)
		it("fits its rows above the viewer's line on a 9-stud board", function()
			local D = GameConfig.Leaderboards.display
			local height = 9 * D.pixels
			local stripTop = height - D.strip.bottom - D.strip.height
			expect(D.rows.top + D.rowsShown * D.rows.pitch <= stripTop).to.equal(true)
		end)
	end)
end
