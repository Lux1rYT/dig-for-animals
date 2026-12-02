--!strict
-- Dig for Animals: LeaderboardMath (pure)
-- Install: ReplicatedStorage/Game/Pure/LeaderboardMath (ModuleScript)
--
-- The display rules of the three leaderboards (LeaderboardController), kept pure so the specs can test them: the
-- playtime text, the viewer's place, and the check on rows that arrive from the server. Texts and limits come from
-- GameConfig.Leaderboards (Max, 2026-12-02: "Yes, those three").
-- Status: run in Studio 2026-12-02 (local test place): its specs pass, and the boards showed "#4", "50+", "-",
-- "2m" and a cut name from it.

local LeaderboardMath = {}

export type Row = { rank: number, userId: number, displayName: string, value: number }
export type PlaceText = { rank: string, unranked: string, unlisted: string }

function LeaderboardMath.finite(x: any): boolean
	return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

-- Whole active minutes, rounded down: "45m", "12h 5m", "12h"; from 100 hours on, hours only, written by `big`
-- (the HUD's number format: "412h"). The widest below that is "99h 59m".
function LeaderboardMath.minutes(minutes: number, big: (number) -> string): string
	local m = if LeaderboardMath.finite(minutes) then math.max(0, math.floor(minutes)) else 0
	if m < 60 then
		return `{m}m`
	end
	local hours, rest = m // 60, m % 60
	if hours >= 100 then
		return big(hours) .. "h"
	end
	return if rest == 0 then `{hours}h` else `{hours}h {rest}m`
end

-- The viewer's place among the rows read: their row's rank; `unranked` (with the row count asked for) when a full
-- read leaves them out; `unlisted` when the board has room but no row for them yet (their first write is still to
-- come); nothing before the first read.
function LeaderboardMath.place(rows: { Row }?, ready: boolean, userId: number, topN: number, text: PlaceText): string
	if not (rows and ready) then
		return ""
	end
	for _, row in rows do
		if row.userId == userId then
			return string.format(text.rank, row.rank)
		end
	end
	return if #rows >= topN then string.format(text.unranked, topN) else text.unlisted
end

-- At most `chars` characters of a text, never cutting one in half (any text if it is not valid UTF-8).
function LeaderboardMath.cut(text: string, chars: number): string
	local ok, stop = pcall(utf8.offset, text, chars + 1)
	return if ok and stop then string.sub(text, 1, stop - 1) else text
end

-- The rows as the server sent them, checked: at most maxRows, numbers that are finite numbers, a name that is text
-- (cut to maxName characters). Rows that fail are left out. nil when it is not a list at all.
function LeaderboardMath.clean(raw: any, maxRows: number, maxName: number): { Row }?
	if type(raw) ~= "table" then
		return nil
	end
	local finite = LeaderboardMath.finite
	local out: { Row } = {}
	for i = 1, math.min(#raw, maxRows) do
		local row = raw[i]
		if type(row) == "table" and finite(row.rank) and finite(row.userId) and finite(row.value) and type(row.displayName) == "string" then
			table.insert(out, { rank = row.rank, userId = row.userId, displayName = LeaderboardMath.cut(row.displayName, maxName), value = row.value })
		end
	end
	return out
end

return LeaderboardMath
