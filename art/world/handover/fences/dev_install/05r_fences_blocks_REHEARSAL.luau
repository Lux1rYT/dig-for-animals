-- Fence levels, REHEARSAL ONLY (a copy of the dev place, before the import), the kit as BLOCKS from its data: build ServerStorage.PlotFences.Level1 to Level6 from the kit, tag today's fence PlotFence,
-- remove Expansion2 from every plot, then check. The switch for Christmas must be off.
local SS = game:GetService("ServerStorage")
local W = workspace.World
assert(W:GetAttribute("Christmas") == nil, "the Christmas switch is on: stop and look")
local F = require(SS.WorldGen.PlotFences) :: any
local built = F.build({ blocks = require(SS.PropKitCode.PropKitData_FenceLevelsKit) })
local tagged = F.tagTemplate(W.Surface)
local gone = F.dropExpansions(W.Surface)
return table.concat({ built, "tagged PlotFence: " .. tagged .. " parts", "expansion markers removed: " .. gone .. " instances", F.check({ allowStandIn = true }) }, "\n")
