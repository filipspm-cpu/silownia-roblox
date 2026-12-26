-- Układ działki i sprawdzanie, czy sprzęt może gdzieś stanąć.
-- Używa tego serwer przy zakupie i ekran gracza przy podglądzie, więc obie strony dają ten sam wynik.
local Stale = require(script.Parent.Stale)

local KRATKA, BLOK, KOLUMNY, RZEDY = Stale.KRATKA, Stale.BLOK, Stale.KOLUMNY, Stale.RZEDY
local LEWO = -KOLUMNY * BLOK / 2 -- x lewego brzegu działki
local NX = KOLUMNY * BLOK / KRATKA
local NZ = RZEDY * BLOK / KRATKA
local E = 0.01

type Miejsce = { id: string, x: number, z: number, obrot: number }

local Siatka = {}

-- Punkt względem środka sprzętu -> punkt na działce
local function naDzialce(m: Miejsce, x: number, z: number): (number, number)
	local kat = m.obrot * math.pi / 2
	local s, c = math.sin(kat), math.cos(kat)
	return m.x + x * c + z * s, m.z - x * s + z * c
end
Siatka.naDzialce = naDzialce

local function wymiary(pozycja, obrot: number): (number, number)
	if obrot % 2 == 1 then
		return pozycja.gleb, pozycja.szer
	end
	return pozycja.szer, pozycja.gleb
end

-- x0, z0, x1, z1
local function prostokat(pozycja, m: Miejsce): (number, number, number, number)
	local w, g = wymiary(pozycja, m.obrot)
	return m.x - w / 2, m.z - g / 2, m.x + w / 2, m.z + g / 2
end
Siatka.prostokat = prostokat

-- Najbliższe miejsce zgodne z kratką 0,5 m
function Siatka.przyciagnij(pozycja, x: number, z: number, obrot: number): (number, number)
	local w, g = wymiary(pozycja, obrot)
	local function rowno(v: number, bok: number)
		return math.round((v - bok / 2) / KRATKA) * KRATKA + bok / 2
	end
	if pozycja.wSciance then
		return rowno(x, w), 0
	end
	return rowno(x, w), rowno(z, g)
end

-- Miejsce na działce -> CFrame w świecie gry
function Siatka.wSwiecie(dzialka: number, x: number, z: number, obrot: number): CFrame
	local S = Stale.SKALA
	return CFrame.new(((dzialka - 1) * Stale.ODSTEP_DZIALEK + x) * S, 0, z * S) * CFrame.Angles(0, obrot * math.pi / 2, 0)
end

-- Punkt w świecie gry -> x, z na działce
function Siatka.zeSwiata(dzialka: number, punkt: Vector3): (number, number)
	return punkt.X / Stale.SKALA - (dzialka - 1) * Stale.ODSTEP_DZIALEK, punkt.Z / Stale.SKALA
end

-- Kolumna i rząd bloku pod punktem działki
function Siatka.blokPod(x: number, z: number): (number, number)
	return math.floor((x - LEWO) / BLOK) + 1, math.floor(-z / BLOK) + 1
end

local function mapaHali(bloki): { [number]: boolean }
	local hala = {}
	for _, blok in bloki do
		if blok.typ == "hala" then
			hala[blok.kolumna + (blok.rzad - 1) * KOLUMNY] = true
		end
	end
	return hala
end

local function wHali(hala, x: number, z: number): boolean
	local kolumna, rzad = Siatka.blokPod(x, z)
	return kolumna >= 1 and kolumna <= KOLUMNY and rzad >= 1 and rzad <= RZEDY and hala[kolumna + (rzad - 1) * KOLUMNY] == true
end

-- Numer kratki albo nil poza działką
local function kratka(x: number, z: number): number?
	local i, j = math.floor((x - LEWO) / KRATKA), math.floor(-z / KRATKA)
	if i < 0 or j < 0 or i >= NX or j >= NZ then
		return nil
	end
	return i + j * NX
end

local function srodek(k: number): (number, number)
	return LEWO + (k % NX + 0.5) * KRATKA, -(math.floor(k / NX) + 0.5) * KRATKA
end

local function zajmij(wolne: { [number]: boolean }, pozycja, m: Miejsce)
	if pozycja.wSciance then
		return
	end
	local x0, z0, x1, z1 = prostokat(pozycja, m)
	for x = x0 + KRATKA / 2, x1, KRATKA do
		for z = z0 + KRATKA / 2, z1, KRATKA do
			local k = kratka(x, z)
			if k then
				wolne[k] = nil
			end
		end
	end
	for _, p in pozycja.przejscia or {} do
		for px = p.x - p.szer / 2 + KRATKA / 2, p.x + p.szer / 2, KRATKA do
			for pz = p.z - p.gleb / 2 + KRATKA / 2, p.z + p.gleb / 2, KRATKA do
				local k = kratka(naDzialce(m, px, pz))
				if k then
					wolne[k] = true
				end
			end
		end
	end
end

-- Kratki, po których da się chodzić wewnątrz hali
function Siatka.wolneKratki(bloki, sprzet: { Miejsce }, znajdz): { [number]: boolean }
	local hala, wolne = mapaHali(bloki), {}
	for k = 0, NX * NZ - 1 do
		local x, z = srodek(k)
		if wHali(hala, x, z) then
			wolne[k] = true
		end
	end
	for _, s in sprzet do
		zajmij(wolne, znajdz(s.id), s)
	end
	return wolne
end

local function zasieg(wolne: { [number]: boolean }, start: number): { [number]: boolean }
	local widziane, stos = { [start] = true }, { start }
	while #stos > 0 do
		local k = table.remove(stos) :: number
		local i = k % NX
		for _, n in { if i > 0 then k - 1 else -1, if i < NX - 1 then k + 1 else -1, k - NX, k + NX } do
			if wolne[n] and not widziane[n] then
				widziane[n] = true
				table.insert(stos, n)
			end
		end
	end
	return widziane
end

-- Punkt może leżeć na granicy kratek, wystarczy jedna dostępna obok
local function dostepny(kratki: { [number]: boolean }, x: number, z: number): boolean
	for _, dx in { -E, E } do
		for _, dz in { -E, E } do
			local k = kratka(x + dx, z + dz)
			if k and kratki[k] then
				return true
			end
		end
	end
	return false
end

--[[
	Zwraca nil, gdy sprzęt może tu stanąć, albo gotowy tekst dla gracza, dlaczego nie.
	znajdz: Maszyny.znajdz.  pomin: uid przesuwanego sprzętu.
]]
function Siatka.sprawdz(bloki, sprzet, znajdz, nowy: Miejsce, pomin: number?): string?
	local pozycja = znajdz(nowy.id)
	local x, z = Siatka.przyciagnij(pozycja, nowy.x, nowy.z, nowy.obrot)
	if math.abs(x - nowy.x) > E or math.abs(z - nowy.z) > E then
		return "Sprzęt musi stać równo na kratce."
	end

	local inne, wejscie = {}, nil
	for _, s in sprzet do
		if s.uid ~= pomin then
			table.insert(inne, s)
			if s.id == "wejscie" then
				wejscie = s
			end
			if pozycja.jeden and s.id == nowy.id then
				return "Możesz mieć tylko jedno: " .. pozycja.nazwa .. "."
			end
		end
	end

	local hala = mapaHali(bloki)
	local x0, z0, x1, z1 = prostokat(pozycja, nowy)
	if pozycja.wSciance then
		if nowy.obrot ~= 0 then
			return "Wejście musi być przodem do ulicy."
		end
		-- pół metra ściany po obu stronach
		for px = x0 - KRATKA / 2, x1 + KRATKA, KRATKA do
			if not wHali(hala, px, -KRATKA / 2) then
				return "Za blisko rogu budynku."
			end
		end
	else
		for px = x0 + KRATKA / 2, x1, KRATKA do
			for pz = z0 + KRATKA / 2, z1, KRATKA do
				if not wHali(hala, px, pz) then
					return "Poza halą."
				end
			end
		end
		for _, s in inne do
			local p = znajdz(s.id)
			if not p.wSciance then
				local a0, b0, a1, b1 = prostokat(p, s)
				if x0 < a1 - E and x1 > a0 + E and z0 < b1 - E and z1 > b0 + E then
					return "To miejsce jest zajęte."
				end
			end
		end
	end

	table.insert(inne, nowy)
	if pozycja.id == "wejscie" then
		wejscie = nowy
	end
	local wolne = Siatka.wolneKratki(bloki, inne, znajdz)
	local dojscie = wolne
	if wejscie then
		local polowa = znajdz("wejscie").szer / 2
		for px = wejscie.x - polowa + KRATKA / 2, wejscie.x + polowa, KRATKA do
			for _, pz in { -0.25, -0.75 } do
				local k = kratka(px, pz)
				if not k or not wolne[k] then
					return "Coś zasłania wejście."
				end
			end
		end
		dojscie = zasieg(wolne, kratka(wejscie.x + E, -0.25) :: number)
	end
	for _, s in inne do
		local p = znajdz(s.id)
		if p.uzycie and not dostepny(dojscie, naDzialce(s, p.uzycie.podejscie.x, p.uzycie.podejscie.z)) then
			return if s == nowy then "Klient nie będzie mógł tu podejść." else "Zablokuje dojście do: " .. p.nazwa .. "."
		end
	end
	return nil
end

return Siatka
