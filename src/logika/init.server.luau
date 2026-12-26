-- Serwer gry. Tylko tu zmieniają się pieniądze i stan siłowni.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wspolne = ReplicatedStorage:WaitForChild("Wspolne")
local Siec = require(Wspolne.Siec)
local Stale = require(Wspolne.Stale)
local Typy = require(Wspolne.Typy)
local Sprzet = require(script.Sprzet)
local Swiat = require(script.Swiat)

local ODSTEP_STANU = 0.2 -- stan wysyłamy najwyżej 5 razy na sekundę
local LIMIT_AKCJI = 20 -- na sekundę, więcej wysyła tylko oszust

type Sesja = {
	gracz: Player,
	stan: Typy.Stan,
	nastepnyUid: number,
	folder: Folder,
	zmiana: () -> (),
	okno: number,
	ile: number,
}

local sesje: { [Player]: Sesja } = {}

local function nowyStan(dzialka: number): Typy.Stan
	return {
		dzialka = dzialka,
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

local function wolnaDzialka(): number
	local zajete = {}
	for _, sesja in sesje do
		zajete[sesja.stan.dzialka] = true
	end
	local nr = 1
	while zajete[nr] do
		nr += 1
	end
	return nr
end

-- Każda akcja z docs/UMOWA.md: (sesja, dane) -> Wynik
local akcje = {
	kup = Sprzet.kup,
	przesun = Sprzet.przesun,
	sprzedaj = Sprzet.sprzedaj,
	stan = function(sesja: Sesja)
		Siec.Zdarzenie:FireClient(sesja.gracz, "stan", sesja.stan)
		return { ok = true }
	end,
}

Siec.Akcja.OnServerInvoke = function(gracz: Player, nazwa: unknown, dane: unknown): Typy.Wynik
	local sesja = sesje[gracz]
	local akcja = type(nazwa) == "string" and akcje[nazwa]
	if not sesja or not akcja then
		return { ok = false, powod = "Ta akcja jeszcze nie działa." }
	end
	local teraz = os.clock()
	if teraz - sesja.okno >= 1 then
		sesja.okno, sesja.ile = teraz, 0
	end
	sesja.ile += 1
	if sesja.ile > LIMIT_AKCJI then
		return { ok = false, powod = "Za szybko, spróbuj za chwilę." }
	end
	return akcja(sesja, if type(dane) == "table" then dane else {})
end

local function dodaj(gracz: Player)
	if sesje[gracz] then
		return
	end
	local czeka = false
	local sesja: Sesja
	sesja = {
		gracz = gracz,
		stan = nowyStan(wolnaDzialka()),
		nastepnyUid = 1,
		folder = Swiat.nowaDzialka(gracz),
		okno = 0,
		ile = 0,
		zmiana = function()
			if czeka then
				return
			end
			czeka = true
			task.delay(ODSTEP_STANU, function()
				czeka = false
				if sesje[gracz] == sesja then
					Siec.Zdarzenie:FireClient(gracz, "stan", sesja.stan)
				end
			end)
		end,
	}
	sesje[gracz] = sesja
end

Players.PlayerAdded:Connect(dodaj)
Players.PlayerRemoving:Connect(function(gracz)
	local sesja = sesje[gracz]
	if sesja then
		sesje[gracz] = nil
		sesja.folder:Destroy()
	end
end)
for _, gracz in Players:GetPlayers() do
	dodaj(gracz)
end
