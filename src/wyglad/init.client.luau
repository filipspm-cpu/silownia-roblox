-- Ekran gracza. Pokazuje stan z serwera i wysyła akcje, sam niczego nie liczy.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wspolne = ReplicatedStorage:WaitForChild("Wspolne")
local Siec = require(Wspolne:WaitForChild("Siec"))
local Typy = require(Wspolne:WaitForChild("Typy"))

local ekran = Instance.new("ScreenGui")
ekran.Name = "Silownia"
ekran.ResetOnSpawn = false
ekran.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local pasek = Instance.new("TextLabel")
pasek.AnchorPoint = Vector2.new(0.5, 0)
pasek.Position = UDim2.new(0.5, 0, 0, 12)
pasek.Size = UDim2.fromOffset(360, 40)
pasek.BackgroundColor3 = Color3.fromRGB(24, 25, 28)
pasek.TextColor3 = Color3.fromRGB(240, 240, 236)
pasek.TextSize = 18
pasek.Text = "Wczytuję siłownię…"
pasek.Parent = ekran

Siec.Zdarzenie.OnClientEvent:Connect(function(nazwa: string, dane: any)
	if nazwa == "stan" then
		local stan: Typy.Stan = dane
		pasek.Text = string.format("Dzień %d   |   %d zł   |   ocena %.1f", stan.dzien, stan.pieniadze, stan.ocena)
	end
end)

-- Serwer może jeszcze nie znać gracza, dlatego prosimy o stan do skutku.
while not Siec.Akcja:InvokeServer("stan", {}).ok do
	task.wait(0.5)
end
