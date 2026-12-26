-- Ekran gracza. Pokazuje stan z serwera i wysyła akcje, sam niczego nie liczy.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wspolne = ReplicatedStorage:WaitForChild("Wspolne")
local Siec = require(Wspolne:WaitForChild("Siec"))
local Typy = require(Wspolne:WaitForChild("Typy"))
local Pasek = require(script:WaitForChild("Pasek"))

local ekran = Instance.new("ScreenGui")
ekran.Name = "Silownia"
ekran.ResetOnSpawn = false
ekran.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ekran.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
ekran.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local pasek = Pasek.utworz(ekran)

Siec.Zdarzenie.OnClientEvent:Connect(function(nazwa: string, dane: any)
	if nazwa == "stan" then
		local stan: Typy.Stan = dane
		pasek.pokaz(stan)
	end
end)

-- Serwer może jeszcze nie znać gracza, dlatego prosimy o stan do skutku.
while not Siec.Akcja:InvokeServer("stan", {}).ok do
	task.wait(0.5)
end
