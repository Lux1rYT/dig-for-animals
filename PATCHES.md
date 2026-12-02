# Patches to vendor/lihfolk-systems

The folder was copied from plugin v2.5.0 (see `vendor/lihfolk-systems/VERSION`).
Every change to it is listed here.

## 001 — In-memory store for an unpublished Studio place (2026-11-25)

**File:** `src/Server/PlayerData.luau`

**Why:** `DataStoreService:GetDataStore` fails in a place file that has never
been published, so `PlayerData.Start` errors and no profile can load. Nothing
in the game can run without a profile, so the game could not be play-tested.

**What:** if `GetDataStore` fails **and** `RunService:IsStudio()` **and**
`game.PlaceId == 0`, `Start` uses a table-backed stand-in that implements
`UpdateAsync` (deep-copying in and out), prints a loud warning, and skips the
request-budget wait. In every other case the original error is unchanged.

**Safety:** a live server is never Studio and never has `PlaceId == 0`, so the
branch is unreachable in production. The lease, token fence, `prepare`,
`findUnsavable` and release paths are untouched and still run against the stand-in.

**Limits:** data lives for one play session. It does not exercise JSON
round-tripping, throttling or real lease contention. Persistence, lock and
load-failure tests still need a published place.

**Remove when:** never required; it is inert once the place is published.
