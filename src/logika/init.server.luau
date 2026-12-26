-- Serwer gry. Tylko tu zmieniają się pieniądze i stan siłowni.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wspolne = ReplicatedStorage:WaitForChild("Wspolne")
local Siec = require(Wspolne.Siec)
local Stale = require(Wspolne.Stale)
local Typy = require(Wspolne.Typy)

local stany: { [Player]: Typy.Stan } = {}

local function nowyStan(): Typy.Stan
	return {
		pieniadze = Stale.PIENIADZE_START,
		dzien = 1,
		minuta = 480,
		otwarta = false,
		ocena = 3.5,
		karnety = 0,
		bloki = { { kolumna = 2, rzad = 1, typ = "hala" }, { kolumna = 3, rzad = 1, typ = "hala" } },
		sprzet = {},
		opinie = {},
		pracownicy = {},
	}
end

-- Każda akcja z docs/UMOWA.md dostaje tu swoją funkcję: (gracz, stan, dane) -> Wynik
local akcje = {}

function akcje.stan(gracz: Player, stan: Typy.Stan): Typy.Wynik
	Siec.Zdarzenie:FireClient(gracz, "stan", stan)
	return { ok = true }
end

Siec.Akcja.OnServerInvoke = function(gracz: Player, nazwa: unknown, dane: unknown): Typy.Wynik
	local stan = stany[gracz]
	local akcja = type(nazwa) == "string" and akcje[nazwa]
	if not stan or not akcja then
		return { ok = false, powod = "Ta akcja jeszcze nie działa." }
	end
	return akcja(gracz, stan, if type(dane) == "table" then dane else {})
end

local function dodaj(gracz: Player)
	stany[gracz] = stany[gracz] or nowyStan()
end

Players.PlayerAdded:Connect(dodaj)
Players.PlayerRemoving:Connect(function(gracz)
	stany[gracz] = nil
end)
for _, gracz in Players:GetPlayers() do
	dodaj(gracz)
end
