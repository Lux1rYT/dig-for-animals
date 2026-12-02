# Dig for Animals

Roblox game. Design notes, brief and decisions live in the Obsidian vault at
`D:\roblox obs\roblox\Projects\Dig for Animals\`.

## Layout

| Path | What |
|---|---|
| `src/Shared/GameConfig.luau` | the one module with every tunable number |
| `src/Shared/Pure/` | deterministic logic shared by server and client |
| `src/Config/` | `LihFolkConfig` (derived from GameConfig), `LihFolkSecrets` |
| `src/Server/Main.server.luau` | the only server Script |
| `src/Server/Game/Services/` | game services |
| `src/Client/` | the only LocalScript and its controllers |
| `tests/` | game specs (TestEZ style, run with the library's Runner) |
| `vendor/lihfolk-systems/` | LihFolk Systems library v2.5.0 (see `VERSION`, `PATCHES.md`) |
| `tools/` | `make_bundle.py`, `sync.luau` (push scripts into an open Studio without the Rojo plugin) |
| `.tools/rojo/` | Rojo 7.7.1 (not committed) |
| `build/` | built places (not committed) |

## Commands

```
.tools/rojo/rojo.exe build default.project.json -o build/DigForAnimals.rbxl
.tools/rojo/rojo.exe build test.project.json -o build/DigForAnimalsDev.rbxl
```

`default.project.json` is the place to publish. `test.project.json` is the same
plus the spec folders; use it for development.

Specs, in **Play** mode on the server (edit mode caches required modules):
`require(game.ServerScriptService.LihFolkTests.Runner)(game.ServerScriptService.LihFolkTests)`

## Updating an open Studio place without the Rojo plugin

```
python tools/make_bundle.py test.project.json
cd build/sync && python -m http.server 34999 --bind 127.0.0.1
```
then run `tools/sync.luau` in Studio (edit mode). It creates or updates scripts
and never deletes anything.

## Saving

Until the place is published, `PlayerData` runs on an in-memory store
(`PATCHES.md`, patch 001): nothing is saved between play sessions.
