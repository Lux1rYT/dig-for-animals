# Dig for Animals: notes for Claude

This folder is the game's code (Rojo project, see `README.md`). Everything else lives in the
Obsidian vault at `D:\roblox obs\roblox`, which this project can read
(`.claude/settings.local.json` adds it as a working folder; `ROBLOXDEV_VAULT` points to it too).

## Start of every session

1. Read `D:\roblox obs\roblox\Memory\Memory Index.md`, then the notes it lists that fit the task.
   Your long-term memory for this game is there, not under `~/.claude`.
2. For game design, briefs, phase summaries and open questions, start at
   `D:\roblox obs\roblox\Projects\Dig for Animals\Dig for Animals.md`.
3. For what the reference library holds (galleries, UI and icons, sounds, reward-moment blueprint,
   VFX values) and which skill covers each part, read
   `D:\roblox obs\roblox\RobloxDev Vault Overview.md`.

## Saving memories

Write new memories as Obsidian notes in the vault, following the rules in
`D:\roblox obs\roblox\Memory\Memory Index.md` (one fact per note under `Memory/User/`, `Memory/Feedback/`,
`Memory/Projects/` or `Memory/Reference/`, frontmatter with `type`, `created`, `tags`, absolute dates),
then add a line to that index.

## Skills

All skills are installed for every project, so they work here without copying anything:

- `easy-*`, `3d-stud`, `lihfolk-stud-voxel`: build models from the vault galleries
- `robloxdev-ui-library`, `robloxdev-reward-moments`, `robloxdev-sound-library`,
  `robloxdev-reference-finder`, `robloxdev-vfx-references`: use the vault's reference folders
- `lihfolk:*` (knowledge base and systems) and `vfxmith:vfx` (effects): plugins

## Keep the vault out of this repo

Do not copy vault files (references, icons, sounds, captures) into this folder. They include third-party
material that must not be committed or shipped. Read them where they are and link to them by path.
