# Christmas 2026: the GUI chat's pieces (2026-12-18)

The GUI chat made these for Christmas, which ships in its own publish on Dec 21–22 (the master moved it out of the Dec 20 build later on 2026-12-18). They are repo files only: nothing is in the dev place and nothing is committed. Game code syncs them.

## Files

| File | What changed |
|---|---|
| `src/Client/Gui/Journal.luau` | New optional `State.season` (type `Season`): a block over the biomes with the banner `banner_<season id>`, an EVENT chip, "Until Jan 6" or "Event over", a one-line note, its own bar. `biome = 0` scrolls to it. An event animal not found yet says "Dig in any biome while the event runs to find it." on its card. |
| `src/Client/Gui/OddsPanel.luau` | `Row.event: boolean?` and `State.season: string?`. Event rows move under the biome's own, below a "CHRISTMAS 2026" sign and a one-line note, each with a candy-stripe band and a red edge. |
| `src/Client/Gui/Theme.luau` | `PEPPERMINT` in `Theme.Chip.mutations`; new `Theme.Season` (Christmas2026 and Default looks). |
| `src/Client/Gui/AssetMap.luau` | Regenerated: `sky_Snowfall` and `banner_Christmas2026` on `atlas_xmas`; the four animals' rectangles moved (the sheet is new). |
| `src/Client/Gui/Assets.luau` | Comment only (what `atlas_xmas` holds). |
| `art/ui/upload_xmas/` | The new Christmas sheet (990 x 340, six images), its manifest and README. The launch sheets in `art/ui/upload/` are unchanged (same checksums). |
| `art/ui/icons2d/build_icons2d.py`, `art/ui/make_dig_art.py`, `art/ui/make_ui_textures.py`, `art/ui/preview/Preview.luau` | The art scripts and the preview's Christmas states. |

The sky pill, banner and odds row already use `"sky_" .. id` with the Golden Hour fallback, so Snowfall needs no code: its picture shows once `Assets.Ids.atlas_xmas` has Max's id.

## Checked

In the UI preview place (the GUI chat's own Studio, closed without saving), with the sheet loaded from a local file: `journal_xmas`, `journal_xmas_over`, `journal_xmas_card` and `odds_xmas` on the Galaxy A16, iPhone 7 and iPad. `Check.luau`: smallest text 12.7 px, smallest tap 44.8 px, smallest gap 8.2 px on the A16. Captures are in the vault under `Projects/Dig for Animals/Captures/gui_xmas_*_2026-12-18_a16.jpg`. The controller lines below are reviewed, not run.

## Lines for `src/Client/Controllers/OddsScreens.luau` (game code's file)

### `startOdds`, `stateOf`: name the season of the event rows

After the loop that builds `rows` (your patch already passes `event = row.event`):

```lua
		-- Christmas 2026 (GUI chat): the season of the event rows, for their sign and colours (Theme.Season)
		local season: string? = nil
		for _, row in layer.rows do
			local def = if row.event then GameConfig.Animals[row.id] else nil
			if def and type(def.event) == "string" then
				season = def.event
			end
		end
```

and add `season = season,` to the state it returns. Without it the rows still group and mark, with the Default look ("EVENT ANIMALS", orange).

### `startIndex`, `stateOf`: the Christmas block

Before its `return`:

```lua
		-- Christmas 2026 (GUI chat): the season's block (Journal State.season). Shown while the season is open (the
		-- Season_Christmas2026 attribute) or once the player has caught one of its animals; its animals count in
		-- found/total only while it is shown. Commonest first, like the biomes.
		local season: any = nil
		do
			local id = "Christmas2026"
			local live = ReplicatedStorage:GetAttribute("Season_" .. id) == true
			local reply: { [string]: any } = {}
			for _, layer in odds.layers do
				for _, r in layer.rows do
					if r.event and not reply[r.id] then
						reply[r.id] = r
					end
				end
			end
			local rows = {}
			for _, ev in GameConfig.EventAnimals do
				if ev.season == id then
					table.insert(rows, ev)
				end
			end
			table.sort(rows, function(a, b)
				return a.oneIn < b.oneIn
			end)
			local animals, got = {}, 0
			local deepest = attr("OpenLayer", 1)
			for _, ev in rows do
				local n = caught(ev.id)
				if n > 0 then
					got += 1
				end
				local r = reply[ev.id]
				table.insert(animals, {
					id = ev.id,
					name = ev.title,
					rarity = ev.tier,
					found = n > 0,
					caught = n,
					oneIn = if r then r.oneIn else nil,
					base = if r then r.base else `1 in {Ui.number(ev.oneIn)}`,
					-- an event animal earns by the biome it was caught in: shown for the player's deepest open biome
					income = `+{Ui.number(HudController.Income(ev.id, "None", "Normal", deepest))}/s`,
					mutations = owned[ev.id],
				})
			end
			if live or got > 0 then
				local t = os.date("*t", GameConfig.Seasons[id].to - 1) :: any -- its last day, in the player's own time
				local months = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" }
				season = { id = id, name = "Christmas 2026", live = live, ends = `Until {months[t.month]} {t.day}`, animals = animals }
				found += got
				total += #animals
			end
		end
```

and add `season = season,` to the returned state. `biome` can stay `openBiome(odds.layers)`; `biome = 0` would open the Index at the Christmas block instead.

Two things for game code to decide:
- While Snowfall runs, `odds.mutations` carries Peppermint, so the Index card shows 12 mutations then and 11 after. Filter `eventOnly` rows there if that should not happen.
- The Index should rebuild when `Season_Christmas2026` changes (it opens or closes while the panel is open).
