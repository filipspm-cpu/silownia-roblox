-- Kupowanie, przesuwanie i sprzedawanie sprzętu.
-- Każda funkcja dostaje sesję gracza i dane z jego ekranu. Danym nie wolno ufać.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Wspolne = ReplicatedStorage:WaitForChild("Wspolne")
local Maszyny = require(ReplicatedStorage:WaitForChild("Maszyny"))
local Siatka = require(Wspolne.Siatka)
local Swiat = require(script.Parent.Swiat)

local ZWROT, ZWROT_ZEPSUTY = 0.6, 0.3

local Sprzet = {}

local function nie(powod: string)
	return { ok = false, powod = powod }
end

local function liczba(v: unknown): boolean
	return type(v) == "number" and v == v and math.abs(v) < 1000
end

local function miejsce(id: string, dane)
	if not (liczba(dane.x) and liczba(dane.z)) then
		return nil
	end
	local obrot = dane.obrot
	if obrot ~= 0 and obrot ~= 1 and obrot ~= 2 and obrot ~= 3 then
		return nil
	end
	return { id = id, x = dane.x, z = dane.z, obrot = obrot }
end

local function odszukaj(sesja, uid: unknown): (any, number?)
	for i, s in sesja.stan.sprzet do
		if s.uid == uid then
			return s, i
		end
	end
	return nil, nil
end

function Sprzet.kup(sesja, dane)
	local stan = sesja.stan
	local pozycja = type(dane.id) == "string" and Maszyny.znajdz(dane.id)
	if not pozycja then
		return nie("Nie ma takiego sprzętu.")
	end
	local m = miejsce(pozycja.id, dane)
	if not m then
		return nie("Wybierz miejsce w hali.")
	end
	if stan.pieniadze < pozycja.cena then
		return nie(string.format("Brakuje Ci %d zł.", pozycja.cena - stan.pieniadze))
	end
	local powod = Siatka.sprawdz(stan.bloki, stan.sprzet, Maszyny.znajdz, m)
	if powod then
		return nie(powod)
	end

	local s = { uid = sesja.nastepnyUid, id = m.id, x = m.x, z = m.z, obrot = m.obrot, zuzycie = 0, zepsuty = false }
	-- Najpierw model, potem pieniądze: gdyby modelu brakowało, gracz nic nie traci.
	local udane, blad = pcall(Swiat.postaw, sesja, s)
	if not udane then
		warn("Nie udało się postawić " .. pozycja.id .. ": " .. tostring(blad))
		return nie("Tego sprzętu jeszcze nie można kupić.")
	end
	sesja.nastepnyUid += 1
	stan.pieniadze -= pozycja.cena
	table.insert(stan.sprzet, s)
	sesja.zmiana()
	return { ok = true, uid = s.uid }
end

function Sprzet.przesun(sesja, dane)
	local s = odszukaj(sesja, dane.uid)
	if not s then
		return nie("Tego sprzętu już nie ma.")
	end
	local m = miejsce(s.id, dane)
	if not m then
		return nie("Wybierz miejsce w hali.")
	end
	local powod = Siatka.sprawdz(sesja.stan.bloki, sesja.stan.sprzet, Maszyny.znajdz, m, s.uid)
	if powod then
		return nie(powod)
	end
	s.x, s.z, s.obrot = m.x, m.z, m.obrot
	Swiat.przestaw(sesja, s)
	sesja.zmiana()
	return { ok = true }
end

function Sprzet.sprzedaj(sesja, dane)
	local s, i = odszukaj(sesja, dane.uid)
	if not s or not i then
		return nie("Tego sprzętu już nie ma.")
	end
	local cena = Maszyny.znajdz(s.id).cena
	local zwrot = math.round(cena * (if s.zepsuty then ZWROT_ZEPSUTY else ZWROT))
	table.remove(sesja.stan.sprzet, i)
	Swiat.usun(sesja, s.uid)
	sesja.stan.pieniadze += zwrot
	if s.id == "wejscie" then
		sesja.stan.otwarta = false
	end
	sesja.zmiana()
	return { ok = true, zwrot = zwrot }
end

return Sprzet
