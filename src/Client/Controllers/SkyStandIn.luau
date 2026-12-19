--!strict
-- Dig for Animals: SkyStandIn (client)
-- Install: StarterPlayerScripts/Client/Controllers/SkyStandIn (ModuleScript)
--
-- D2's plain stand-ins until the other chats' pieces land (the master chat, 2026-12-02: "A greybox banner with the
-- event's name and seconds left is enough for the checkpoint"):
--   * the event banner, top left: "GOLDEN HOUR  Golden x4  2:31" in the mutation's colour while an event runs, else a
--     grey line with the next event (no day phase: Max's day-only lighting, 2026-12-05). Its gui is not hidden
--     during the shovel drop, so it also stands in for the luck card's event line (the drop's luck already
--     includes the boost: the server rolled under it).
--   * the day and night: AmbienceController turns the surface's Lighting.ClockTime with the clock (GameConfig.Sky.
--     standInLight), the biomes keep their own light; until the world chat's sky presets take over. Replaced
--     2026-12-05 by day-only lighting with an event look per event (SkyLight, AmbienceController).
--   * Lucky Hour's timer (2026-12-02), under the banner while one runs: "LUCKY HOUR x2  12:34" (FREE for earned time),
--     from the server's LuckyHourKind and LuckyHourLeft attributes (the GUI chat will put it on the HUD and luck card).
-- Round 27 (G31, 2026-12-05): with GameConfig.SkyEvents.styled (on) the GUI chat's sky pill (SkyController) replaces
-- the event line, which hides; the Lucky Hour line stays, under the pill. styled = false brings the line back.
-- Reads Shared/Sky and the player's attributes; decides nothing.
-- Status: run in Studio 2026-12-05 (dev place, play solo): the event line shows for all 11 events, and with no event
-- it reads "Next event: Toxic Fog in 0:20".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local GameShared = ReplicatedStorage:WaitForChild("Game")
local GameConfig = require(GameShared:WaitForChild("GameConfig")) :: any
local Sky = require(GameShared:WaitForChild("Sky"))
local Ui = require(script.Parent.Ui)
local SkyController = require(script.Parent.SkyController)

local SkyStandIn = {}

local function mmss(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

local function mutationColour(id: string): Color3
	for _, m in GameConfig.Mutations do
		if m.id == id and m.color then
			return Ui.rgb(m.color)
		end
	end
	return Color3.new(1, 1, 1)
end

function SkyStandIn.Start()
	Sky.Start()
	local gui = Ui.screen("SkyStandIn", 7)
	local frame = Ui.make("Frame", {
		Name = "Banner",
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.fromOffset(360, 40),
		BackgroundColor3 = Color3.fromRGB(25, 20, 35),
		BackgroundTransparency = 0.25,
	}, gui)
	Ui.corner(frame, 0.25)
	local label = Ui.label({ Name = "Text", Position = UDim2.fromOffset(10, 4), Size = UDim2.new(1, -20, 1, -8), Text = "", TextXAlignment = Enum.TextXAlignment.Left }, frame)
	local player = game:GetService("Players").LocalPlayer
	local lucky = Ui.label({
		Name = "LuckyHour",
		Position = UDim2.fromOffset(16, 52),
		Size = UDim2.fromOffset(300, 30),
		Text = "",
		TextColor3 = Color3.fromRGB(150, 255, 120),
		TextXAlignment = Enum.TextXAlignment.Left,
		Visible = false,
	}, gui)
	local acc = 1
	RunService.Heartbeat:Connect(function(dt: number)
		acc += dt
		if acc < 0.25 then
			return
		end
		acc = 0
		local kind = player:GetAttribute("LuckyHourKind")
		local left = player:GetAttribute("LuckyHourLeft")
		-- S3: the styled HUD's luck chip shows Lucky Hour ("x2 12:34"), so this line stays off with it
		lucky.Visible = type(kind) == "string" and kind ~= "" and type(left) == "number" and left > 0 and not (GameConfig.Gui and GameConfig.Gui.styledHud == true)
		if lucky.Visible then
			lucky.Text = `LUCKY BOOST x{GameConfig.LuckyHour.multiplier}  {mmss(left :: number)}{if kind == "free" then "  FREE" else ""}`
		end
		-- round 27 (G31): with the styled sky screens the GUI chat's pill (SkyController) shows the events; this line
		-- steps aside and the Lucky Hour line sits under the pill
		if SkyController.Styled() then
			frame.Visible = false
			lucky.Position = UDim2.fromOffset(16, (SkyController.Bottom() or 0) + 6)
			return
		end
		frame.Visible = true
		lucky.Position = UDim2.fromOffset(16, 52)
		local state = Sky.state()
		local ev = state.event
		if ev then
			label.Text = `{string.upper(ev.name)}  {ev.mutation} x{ev.boost}  {mmss(ev.secondsLeft)}`
			label.TextColor3 = mutationColour(ev.mutation)
			frame.BackgroundTransparency = 0.1
		else
			local nx = state.nextEvent
			label.Text = `Next event: {nx.name} in {mmss(nx.secondsUntil)}`
			label.TextColor3 = Color3.fromRGB(200, 200, 210)
			frame.BackgroundTransparency = 0.45
		end
	end)
end

return SkyStandIn
