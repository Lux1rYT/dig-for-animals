-- Dig for Animals: check Max's 15 pass and product ids (game code, 2026-12-18).
-- Read-only: it only prints. Paste into the Studio command bar (View > Command Bar) with the LIVE experience's place
-- open ("Dig For Animals", placeId 123439356753822), or whichever experience the passes and products were created on.
-- Do not save the place afterwards; nothing here changes it.
-- Why: from any other place, GetProductInfoAsync answers "Item not found" for these ids, so game code cannot check them.
local MS = game:GetService("MarketplaceService")
local SLOPLAB = 312246105
local list = {
	{ "DoubleCoins", 84909121390158, "pass", 399 },
	{ "FastDig", 102387745929480, "pass", 199 },
	{ "Vip", 134200053554252, "pass", 249 },
	{ "Training2", 83944568986664, "product", 9 },
	{ "Training4", 124241229183057, "product", 25 },
	{ "Training8", 86873172762570, "product", 59 },
	{ "Training16", 80801883554376, "product", 129 },
	{ "RainbowCake", 103937444620400, "product", 49 },
	{ "RainbowCake3", 113125171872779, "product", 129 },
	{ "RainbowCake10", 123026688418370, "product", 399 },
	{ "LuckyHour", 124637072576008, "product", 49 },
	{ "Coins1h", 119121269147031, "product", 19 },
	{ "Coins5h", 122666515192960, "product", 79 },
	{ "Coins15h", 122490613985186, "product", 199 },
	{ "Coins48h", 123848609033805, "product", 499 },
}
print("place", game.PlaceId, "universe", game.GameId)
for _, row in list do
	local key, id, kind, want = row[1], row[2], row[3], row[4]
	local infoType = if kind == "pass" then Enum.InfoType.GamePass else Enum.InfoType.Product
	local ok, info = pcall(function()
		return MS:GetProductInfoAsync(id, infoType)
	end)
	if not ok then
		print(key, kind, id, "ERROR", info)
	else
		local c = info.Creator or {}
		local priceOk = info.PriceInRobux == want
		local creatorOk = c.CreatorTargetId == SLOPLAB
		print(string.format("%-13s %-7s %q price %s (want %d) %s | for sale %s | creator %s %s %s",
			key, kind, tostring(info.Name), tostring(info.PriceInRobux), want, if priceOk then "OK" else "MISMATCH",
			tostring(info.IsForSale), tostring(c.CreatorType), tostring(c.CreatorTargetId), if creatorOk then "OK" else "CHECK"))
	end
end
