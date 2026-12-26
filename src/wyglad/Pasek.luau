-- Statystyki na środku i zegar w rogu. Pokazuje stan z serwera i niczego nie liczy.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Typy = require(ReplicatedStorage:WaitForChild("Wspolne"):WaitForChild("Typy"))

local CIEMNY = Color3.fromRGB(16, 14, 26)
local BIALY = Color3.fromRGB(255, 255, 255)

local Pasek = {}

local function kasa(kwota: number): string
	local zaokraglone = math.round(kwota)
	local znak = if zaokraglone < 0 then "-" else ""
	local cyfry = tostring(math.abs(zaokraglone))
	local kawalki = {}
	while #cyfry > 3 do
		table.insert(kawalki, 1, string.sub(cyfry, -3))
		cyfry = string.sub(cyfry, 1, -4)
	end
	table.insert(kawalki, 1, cyfry)
	return znak .. "$" .. table.concat(kawalki, ",")
end

local function godzina(minuta: number): string
	local doba = math.max(0, math.floor(minuta))
	return string.format("%d:%02d", math.floor(doba / 60), doba % 60)
end

local function ocena(wartosc: number): string
	return string.format("%.1f", wartosc)
end

local function rog(rodzic: Instance, skala: number)
	local r = Instance.new("UICorner")
	r.CornerRadius = UDim.new(skala, 0)
	r.Parent = rodzic
end

local function obrys(rodzic: Instance, grubosc: number, kolor: Color3)
	local linia = Instance.new("UIStroke")
	linia.Color = kolor
	linia.Thickness = grubosc
	if not rodzic:IsA("TextLabel") then
		linia.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end
	linia.LineJoinMode = Enum.LineJoinMode.Round
	linia.Parent = rodzic
end

local function cien(rodzic: Instance, kolor: Color3, y: number)
	local c = Instance.new("UIShadow")
	c.Color = kolor
	c.Transparency = 0.28
	c.Offset = UDim2.fromOffset(0, y)
	c.BlurRadius = UDim.new(0, 14)
	c.Parent = rodzic
end

local function polysk(rodzic: Instance, kolor: Color3)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, kolor:Lerp(BIALY, 0.38)),
		ColorSequenceKeypoint.new(0.5, kolor),
		ColorSequenceKeypoint.new(1, kolor:Lerp(CIEMNY, 0.22)),
	})
	g.Parent = rodzic
end

local function kolo(rodzic: Instance, rozmiar: number, kolor: Color3, x: number, y: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = kolor
	f.BorderSizePixel = 0
	f.Size = UDim2.fromOffset(rozmiar, rozmiar)
	f.Position = UDim2.fromOffset(x, y)
	f.Parent = rodzic
	rog(f, 1)
	return f
end

local function rysujIkone(rodzic: Frame, rodzaj: string, kolor: Color3)
	if rodzaj == "moneta" then
		local moneta = kolo(rodzic, 22, Color3.fromRGB(255, 196, 48), 11, 11)
		obrys(moneta, 2, Color3.fromRGB(196, 132, 16))
		local znak = Instance.new("TextLabel")
		znak.BackgroundTransparency = 1
		znak.Size = UDim2.fromScale(1, 1)
		znak.Font = Enum.Font.FredokaOne
		znak.TextSize = 13
		znak.TextColor3 = Color3.fromRGB(140, 84, 8)
		znak.Text = "$"
		znak.Parent = moneta
	elseif rodzaj == "dzien" then
		local kartka = Instance.new("Frame")
		kartka.BackgroundColor3 = BIALY
		kartka.BorderSizePixel = 0
		kartka.Size = UDim2.fromOffset(22, 22)
		kartka.Position = UDim2.fromOffset(11, 12)
		kartka.Parent = rodzic
		rog(kartka, 0.2)
		obrys(kartka, 2, kolor:Lerp(CIEMNY, 0.2))
		local pasek = Instance.new("Frame")
		pasek.BackgroundColor3 = kolor
		pasek.BorderSizePixel = 0
		pasek.Size = UDim2.new(1, 0, 0, 7)
		pasek.Parent = kartka
		local numer = Instance.new("TextLabel")
		numer.BackgroundTransparency = 1
		numer.Size = UDim2.new(1, 0, 1, -6)
		numer.Position = UDim2.fromOffset(0, 6)
		numer.Font = Enum.Font.FredokaOne
		numer.TextSize = 12
		numer.TextColor3 = kolor:Lerp(CIEMNY, 0.25)
		numer.Text = "1"
		numer.Name = "Numer"
		numer.Parent = kartka
	elseif rodzaj == "zegar" then
		local tarcza = kolo(rodzic, 24, BIALY, 10, 10)
		obrys(tarcza, 2, kolor:Lerp(CIEMNY, 0.15))
		local wskazowka = Instance.new("Frame")
		wskazowka.BackgroundColor3 = kolor:Lerp(CIEMNY, 0.2)
		wskazowka.BorderSizePixel = 0
		wskazowka.AnchorPoint = Vector2.new(0.5, 1)
		wskazowka.Position = UDim2.fromScale(0.5, 0.5)
		wskazowka.Size = UDim2.fromOffset(2, 8)
		wskazowka.Parent = tarcza
		local wskazowka2 = Instance.new("Frame")
		wskazowka2.BackgroundColor3 = kolor
		wskazowka2.BorderSizePixel = 0
		wskazowka2.AnchorPoint = Vector2.new(0, 0.5)
		wskazowka2.Position = UDim2.fromScale(0.5, 0.5)
		wskazowka2.Size = UDim2.fromOffset(7, 2)
		wskazowka2.Parent = tarcza
	elseif rodzaj == "gwiazda" then
		local znak = Instance.new("TextLabel")
		znak.BackgroundTransparency = 1
		znak.Size = UDim2.fromScale(1, 1)
		znak.Font = Enum.Font.FredokaOne
		znak.TextSize = 24
		znak.TextColor3 = Color3.fromRGB(255, 176, 24)
		znak.Text = "★"
		znak.Parent = rodzic
	else
		local bilet = Instance.new("Frame")
		bilet.BackgroundColor3 = Color3.fromRGB(255, 236, 240)
		bilet.BorderSizePixel = 0
		bilet.Size = UDim2.fromOffset(24, 16)
		bilet.Position = UDim2.fromOffset(10, 14)
		bilet.Rotation = -12
		bilet.Parent = rodzic
		rog(bilet, 0.25)
		obrys(bilet, 2, kolor:Lerp(CIEMNY, 0.15))
		local dziura = kolo(bilet, 6, BIALY, -3, 5)
		obrys(dziura, 1, kolor)
	end
end

local function kafel(rodzic: Instance, nazwa: string, kolejnosc: number, kolor: Color3, rodzaj: string, podpis: string): TextLabel
	local ramka = Instance.new("Frame")
	ramka.Name = nazwa
	ramka.BackgroundColor3 = kolor
	ramka.BorderSizePixel = 0
	ramka.AutomaticSize = Enum.AutomaticSize.XY
	ramka.LayoutOrder = kolejnosc
	ramka.Parent = rodzic
	rog(ramka, 0.45)
	obrys(ramka, 3, CIEMNY)
	cien(ramka, CIEMNY, 5)
	polysk(ramka, kolor)

	local odstep = Instance.new("UIPadding")
	odstep.PaddingLeft = UDim.new(0, 8)
	odstep.PaddingRight = UDim.new(0, 16)
	odstep.PaddingTop = UDim.new(0, 8)
	odstep.PaddingBottom = UDim.new(0, 8)
	odstep.Parent = ramka

	local uklad = Instance.new("UIListLayout")
	uklad.FillDirection = Enum.FillDirection.Horizontal
	uklad.VerticalAlignment = Enum.VerticalAlignment.Center
	uklad.Padding = UDim.new(0, 10)
	uklad.SortOrder = Enum.SortOrder.LayoutOrder
	uklad.Parent = ramka

	local ikona = Instance.new("Frame")
	ikona.Name = "Ikona"
	ikona.Size = UDim2.fromOffset(44, 44)
	ikona.BackgroundColor3 = BIALY
	ikona.BorderSizePixel = 0
	ikona.LayoutOrder = 1
	ikona.ClipsDescendants = true
	ikona.Parent = ramka
	rog(ikona, 1)
	obrys(ikona, 2, CIEMNY)
	rysujIkone(ikona, rodzaj, kolor)

	local teksty = Instance.new("Frame")
	teksty.Name = "Teksty"
	teksty.BackgroundTransparency = 1
	teksty.AutomaticSize = Enum.AutomaticSize.XY
	teksty.LayoutOrder = 2
	teksty.Parent = ramka

	local pion = Instance.new("UIListLayout")
	pion.FillDirection = Enum.FillDirection.Vertical
	pion.SortOrder = Enum.SortOrder.LayoutOrder
	pion.Parent = teksty

	local nazwaEtykieta = Instance.new("TextLabel")
	nazwaEtykieta.Name = "Podpis"
	nazwaEtykieta.BackgroundTransparency = 1
	nazwaEtykieta.AutomaticSize = Enum.AutomaticSize.XY
	nazwaEtykieta.Font = Enum.Font.GothamBold
	nazwaEtykieta.TextSize = 13
	nazwaEtykieta.TextColor3 = BIALY
	nazwaEtykieta.TextXAlignment = Enum.TextXAlignment.Left
	nazwaEtykieta.Text = podpis
	nazwaEtykieta.LayoutOrder = 1
	nazwaEtykieta.Parent = teksty
	obrys(nazwaEtykieta, 1.4, CIEMNY)

	local wartosc = Instance.new("TextLabel")
	wartosc.Name = "Wartosc"
	wartosc.BackgroundTransparency = 1
	wartosc.AutomaticSize = Enum.AutomaticSize.XY
	wartosc.Font = Enum.Font.FredokaOne
	wartosc.TextSize = 26
	wartosc.TextColor3 = BIALY
	wartosc.TextXAlignment = Enum.TextXAlignment.Left
	wartosc.Text = "—"
	wartosc.LayoutOrder = 2
	wartosc.Parent = teksty
	obrys(wartosc, 2.2, CIEMNY)

	return wartosc
end

local function wskazowka(rodzic: Instance, nazwa: string, dlugosc: number, grubosc: number, kolor: Color3): Frame
	local os = Instance.new("Frame")
	os.Name = nazwa
	os.BackgroundTransparency = 1
	os.BorderSizePixel = 0
	os.AnchorPoint = Vector2.new(0.5, 0.5)
	os.Position = UDim2.fromScale(0.5, 0.5)
	os.Size = UDim2.fromScale(1, 1)
	os.ZIndex = 3
	os.Parent = rodzic

	local reka = Instance.new("Frame")
	reka.Name = "Reka"
	reka.BackgroundColor3 = kolor
	reka.BorderSizePixel = 0
	reka.AnchorPoint = Vector2.new(0.5, 1)
	reka.Position = UDim2.fromScale(0.5, 0.5)
	reka.Size = UDim2.fromOffset(grubosc, dlugosc)
	reka.ZIndex = 3
	reka.Parent = os
	rog(reka, 1)
	return os
end

local function ustawZegar(zegar: Frame, minuta: number, dzien: number)
	local doba = math.max(0, math.floor(minuta))
	local minuty = doba % 60
	local godziny = math.floor(doba / 60) % 12
	local mala = zegar:FindFirstChild("Mala")
	local duza = zegar:FindFirstChild("Duza")
	if mala and mala:IsA("GuiObject") then
		mala.Rotation = (godziny + minuty / 60) * 30
	end
	if duza and duza:IsA("GuiObject") then
		duza.Rotation = minuty * 6
	end
	local tabliczka = zegar.Parent and zegar.Parent:FindFirstChild("Tabliczka")
	local czas = tabliczka and tabliczka:FindFirstChild("Czas")
	if czas and czas:IsA("TextLabel") then
		czas.Text = godzina(minuta)
	end
	local dzienEtykieta = tabliczka and tabliczka:FindFirstChild("Dzien")
	if dzienEtykieta and dzienEtykieta:IsA("TextLabel") then
		dzienEtykieta.Text = "Day " .. tostring(dzien)
	end
end

local function ukladTarczy(tarcza: Frame, rozmiar: number)
	tarcza.Size = UDim2.fromOffset(rozmiar, rozmiar)
	local pierscien = tarcza:FindFirstChild("Pierscien")
	if pierscien and pierscien:IsA("Frame") then
		local wciecie = math.max(8, math.floor(rozmiar * 0.08))
		pierscien.Size = UDim2.fromOffset(rozmiar - wciecie * 2, rozmiar - wciecie * 2)
		pierscien.Position = UDim2.fromOffset(wciecie, wciecie)
	end
	for i = 0, 59 do
		local znaczek = tarcza:FindFirstChild("Znaczek" .. i)
		if znaczek and znaczek:IsA("Frame") then
			local godzina = i % 5 == 0
			local kat = math.rad(i * 6)
			local promien = rozmiar * (if godzina then 0.42 else 0.435)
			local grubosc = if godzina then math.max(2, math.floor(rozmiar * 0.028)) else math.max(1, math.floor(rozmiar * 0.014))
			local dlugosc = if godzina then math.max(7, math.floor(rozmiar * 0.08)) else math.max(4, math.floor(rozmiar * 0.04))
			znaczek.Size = UDim2.fromOffset(grubosc, dlugosc)
			znaczek.Position = UDim2.new(0.5, math.sin(kat) * promien, 0.5, -math.cos(kat) * promien)
			znaczek.Rotation = i * 6
		end
	end
	for n = 1, 12 do
		local numer = tarcza:FindFirstChild("Numer" .. n)
		if numer and numer:IsA("TextLabel") then
			local kat = math.rad((n % 12) * 30)
			local odsun = rozmiar * 0.30
			numer.TextSize = math.max(10, math.floor(rozmiar * 0.115))
			numer.Size = UDim2.fromOffset(math.floor(rozmiar * 0.26), math.floor(rozmiar * 0.2))
			numer.Position = UDim2.new(0.5, math.sin(kat) * odsun, 0.5, -math.cos(kat) * odsun)
		end
	end
	local mala = tarcza:FindFirstChild("Mala")
	local malaReka = mala and mala:FindFirstChild("Reka")
	if malaReka and malaReka:IsA("Frame") then
		malaReka.Size = UDim2.fromOffset(math.max(4, math.floor(rozmiar * 0.04)), math.floor(rozmiar * 0.24))
	end
	local duza = tarcza:FindFirstChild("Duza")
	local duzaReka = duza and duza:FindFirstChild("Reka")
	if duzaReka and duzaReka:IsA("Frame") then
		duzaReka.Size = UDim2.fromOffset(math.max(2, math.floor(rozmiar * 0.022)), math.floor(rozmiar * 0.32))
	end
	local srodek = tarcza:FindFirstChild("Srodek")
	if srodek and srodek:IsA("Frame") then
		local pin = math.max(8, math.floor(rozmiar * 0.09))
		srodek.Size = UDim2.fromOffset(pin, pin)
		srodek.Position = UDim2.fromOffset(math.floor((rozmiar - pin) / 2), math.floor((rozmiar - pin) / 2))
	end
end

local function zrobZegar(rodzic: Instance): Frame
	local pudelko = Instance.new("Frame")
	pudelko.Name = "Zegar"
	pudelko.BackgroundTransparency = 1
	pudelko.AnchorPoint = Vector2.new(1, 0)
	pudelko.Position = UDim2.new(1, -18, 0, 14)
	pudelko.Size = UDim2.fromOffset(128, 168)
	pudelko.Parent = rodzic

	local tarcza = Instance.new("Frame")
	tarcza.Name = "Tarcza"
	tarcza.BackgroundColor3 = Color3.fromRGB(214, 216, 220)
	tarcza.BorderSizePixel = 0
	tarcza.AnchorPoint = Vector2.new(0.5, 0)
	tarcza.Position = UDim2.new(0.5, 0, 0, 0)
	tarcza.Size = UDim2.fromOffset(118, 118)
	tarcza.Parent = pudelko
	rog(tarcza, 1)
	obrys(tarcza, 4, Color3.fromRGB(88, 92, 98))
	cien(tarcza, CIEMNY, 3)

	local pierscien = Instance.new("Frame")
	pierscien.Name = "Pierscien"
	pierscien.BackgroundTransparency = 1
	pierscien.BorderSizePixel = 0
	pierscien.Parent = tarcza
	rog(pierscien, 1)
	obrys(pierscien, 1, Color3.fromRGB(168, 172, 178))

	for i = 0, 59 do
		local znaczek = Instance.new("Frame")
		znaczek.Name = "Znaczek" .. i
		znaczek.BackgroundColor3 = if i % 5 == 0 then Color3.fromRGB(52, 54, 58) else Color3.fromRGB(132, 136, 142)
		znaczek.BorderSizePixel = 0
		znaczek.AnchorPoint = Vector2.new(0.5, 0.5)
		znaczek.ZIndex = 2
		znaczek.Parent = tarcza
		rog(znaczek, 1)
	end

	for n = 1, 12 do
		local numer = Instance.new("TextLabel")
		numer.Name = "Numer" .. n
		numer.BackgroundTransparency = 1
		numer.AnchorPoint = Vector2.new(0.5, 0.5)
		numer.Font = Enum.Font.FredokaOne
		numer.TextColor3 = Color3.fromRGB(42, 44, 48)
		numer.Text = tostring(n)
		numer.ZIndex = 2
		numer.Parent = tarcza
	end

	wskazowka(tarcza, "Mala", 28, 5, Color3.fromRGB(36, 38, 42))
	wskazowka(tarcza, "Duza", 40, 3, Color3.fromRGB(78, 82, 88))
	local srodek = kolo(tarcza, 10, Color3.fromRGB(58, 62, 68), 54, 54)
	srodek.Name = "Srodek"
	srodek.ZIndex = 4
	obrys(srodek, 1, Color3.fromRGB(28, 30, 34))
	ukladTarczy(tarcza, 118)

	local tabliczka = Instance.new("Frame")
	tabliczka.Name = "Tabliczka"
	tabliczka.BackgroundColor3 = Color3.fromRGB(58, 60, 64)
	tabliczka.BorderSizePixel = 0
	tabliczka.AnchorPoint = Vector2.new(0.5, 0)
	tabliczka.Position = UDim2.new(0.5, 0, 0, 124)
	tabliczka.Size = UDim2.fromOffset(118, 46)
	tabliczka.Parent = pudelko
	rog(tabliczka, 0.28)
	obrys(tabliczka, 2, Color3.fromRGB(88, 92, 98))
	cien(tabliczka, CIEMNY, 3)

	local czas = Instance.new("TextLabel")
	czas.Name = "Czas"
	czas.BackgroundTransparency = 1
	czas.AnchorPoint = Vector2.new(0.5, 0)
	czas.Position = UDim2.new(0.5, 0, 0, 2)
	czas.Size = UDim2.new(1, -8, 0, 24)
	czas.Font = Enum.Font.FredokaOne
	czas.TextSize = 22
	czas.TextColor3 = Color3.fromRGB(236, 238, 240)
	czas.Text = "—"
	czas.Parent = tabliczka

	local dzien = Instance.new("TextLabel")
	dzien.Name = "Dzien"
	dzien.BackgroundTransparency = 1
	dzien.AnchorPoint = Vector2.new(0.5, 0)
	dzien.Position = UDim2.new(0.5, 0, 0, 24)
	dzien.Size = UDim2.new(1, -8, 0, 18)
	dzien.Font = Enum.Font.GothamBold
	dzien.TextSize = 14
	dzien.TextColor3 = Color3.fromRGB(188, 192, 198)
	dzien.Text = "Day —"
	dzien.Parent = tabliczka

	return pudelko
end

function Pasek.utworz(ekran: ScreenGui)
	local ramka = Instance.new("Frame")
	ramka.Name = "Pasek"
	ramka.BackgroundTransparency = 1
	ramka.Size = UDim2.fromScale(1, 1)
	ramka.Parent = ekran

	local srodek = Instance.new("Frame")
	srodek.Name = "Srodek"
	srodek.BackgroundTransparency = 1
	srodek.AutomaticSize = Enum.AutomaticSize.XY
	srodek.AnchorPoint = Vector2.new(0.5, 0)
	srodek.Position = UDim2.new(0.5, 0, 0, 8)
	srodek.Parent = ramka

	local uklad = Instance.new("UIListLayout")
	uklad.FillDirection = Enum.FillDirection.Horizontal
	uklad.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uklad.VerticalAlignment = Enum.VerticalAlignment.Center
	uklad.SortOrder = Enum.SortOrder.LayoutOrder
	uklad.Padding = UDim.new(0, 10)
	uklad.Parent = srodek

	local ladowanie = Instance.new("TextLabel")
	ladowanie.Name = "Ladowanie"
	ladowanie.BackgroundColor3 = Color3.fromRGB(88, 92, 255)
	ladowanie.AutomaticSize = Enum.AutomaticSize.XY
	ladowanie.AnchorPoint = Vector2.new(0.5, 0)
	ladowanie.Position = UDim2.new(0.5, 0, 0, 8)
	ladowanie.Font = Enum.Font.FredokaOne
	ladowanie.TextSize = 22
	ladowanie.TextColor3 = BIALY
	ladowanie.Text = "  Loading gym…  "
	ladowanie.Parent = ramka
	rog(ladowanie, 0.5)
	obrys(ladowanie, 3, CIEMNY)
	polysk(ladowanie, Color3.fromRGB(88, 92, 255))

	local pieniadze = kafel(srodek, "Pieniadze", 1, Color3.fromRGB(46, 196, 92), "moneta", "Cash")
	local ocenaWartosc = kafel(srodek, "Ocena", 2, Color3.fromRGB(255, 186, 46), "gwiazda", "Rating")
	local karnety = kafel(srodek, "Karnety", 3, Color3.fromRGB(255, 92, 122), "karnet", "Memberships")
	local zegar = zrobZegar(ramka)

	local skalaSrodka = Instance.new("UIScale")
	skalaSrodka.Name = "Skala"
	skalaSrodka.Scale = 1
	skalaSrodka.Parent = srodek

	srodek.Pieniadze.Visible = false
	srodek.Ocena.Visible = false
	srodek.Karnety.Visible = false
	zegar.Visible = false

	local function ustawZegarRozmiar(rozmiar: number)
		ukladTarczy(zegar.Tarcza, rozmiar)
		local tabliczka = zegar.Tabliczka
		local wysokoscTabliczki = if rozmiar < 110 then 40 else 46
		zegar.Size = UDim2.fromOffset(rozmiar + 10, rozmiar + wysokoscTabliczki + 8)
		tabliczka.Position = UDim2.new(0.5, 0, 0, rozmiar + 6)
		tabliczka.Size = UDim2.fromOffset(rozmiar, wysokoscTabliczki)
		tabliczka.Czas.TextSize = if rozmiar < 110 then 18 else 22
		tabliczka.Dzien.TextSize = if rozmiar < 110 then 12 else 14
		tabliczka.Czas.Size = UDim2.new(1, -8, 0, if rozmiar < 110 then 20 else 24)
		tabliczka.Dzien.Position = UDim2.new(0.5, 0, 0, if rozmiar < 110 then 20 else 24)
	end

	local function wysokoscGory(podPaskiem: boolean): number
		if podPaskiem then
			return 8
		end
		local inset = GuiService:GetGuiInset()
		return 8 - inset.Y
	end

	local function lewaMenu(): number
		local top = GuiService.TopbarInset
		if top.Width <= 0 then
			return 0
		end
		return top.Min.X + 14
	end

	local dopasowuje = false
	local naturalnaSzer = 458
	local naturalnaWys = 60
	local naturalneAktualne = false

	local function zmierzNaturalny()
		local poprzednia = skalaSrodka.Scale
		skalaSrodka.Scale = 1
		local szer = srodek.AbsoluteSize.X
		local wys = srodek.AbsoluteSize.Y
		skalaSrodka.Scale = poprzednia
		if szer >= 20 and wys >= 10 then
			naturalnaSzer = szer
			naturalnaWys = wys
			naturalneAktualne = true
		end
	end

	local function dopasuj()
		if dopasowuje then
			return
		end
		dopasowuje = true

		local kamera = workspace.CurrentCamera
		local szerokosc = if kamera then kamera.ViewportSize.X else 1280
		local szeroki = szerokosc >= 980
		local margines = if szeroki then 14 else 12
		local rozmiarZegara = if szeroki then 140 elseif szerokosc < 520 then 96 else 104

		uklad.FillDirection = Enum.FillDirection.Horizontal
		uklad.HorizontalAlignment = Enum.HorizontalAlignment.Center
		ustawZegarRozmiar(rozmiarZegara)

		if not naturalneAktualne then
			zmierzNaturalny()
		end
		local zegarSzer = rozmiarZegara + 10
		local lewaZegara = szerokosc - margines - zegarSzer
		local skala = 1
		local zegarPodSpodem = false
		local podPaskiem = false
		local lewaMin = margines
		local prawaMax = szerokosc - margines
		local przesunWPrawo = false

		if szeroki then
			skala = 1
		elseif szerokosc < 520 then
			podPaskiem = true
			zegarPodSpodem = true
			skala = math.clamp((szerokosc - margines * 2) / naturalnaSzer, 0.72, 1)
		else
			local wolnaLewa = math.max(margines, lewaMenu())
			local wolnaPrawa = lewaZegara - 20
			local skalaMiedzy = (wolnaPrawa - wolnaLewa) / naturalnaSzer
			if skalaMiedzy >= 0.78 then
				skala = math.min(1, skalaMiedzy)
				lewaMin = wolnaLewa
				prawaMax = wolnaPrawa
				przesunWPrawo = true
			else
				podPaskiem = true
				local maxPolowa = lewaZegara - 20 - szerokosc / 2
				local skalaObok = if maxPolowa > 0 then (maxPolowa * 2) / naturalnaSzer else 0
				if skalaObok >= 0.78 then
					skala = math.min(1, skalaObok)
				else
					zegarPodSpodem = true
					skala = math.clamp((szerokosc - margines * 2) / naturalnaSzer, 0.72, 1)
				end
			end
		end

		local gora = wysokoscGory(podPaskiem)
		skalaSrodka.Scale = skala
		if przesunWPrawo then
			local szerPaska = naturalnaSzer * skala
			local lewa = szerokosc / 2 - szerPaska / 2
			if lewa < lewaMin then
				lewa = lewaMin
			end
			if lewa + szerPaska > prawaMax then
				lewa = prawaMax - szerPaska
			end
			srodek.AnchorPoint = Vector2.new(0, 0)
			srodek.Position = UDim2.fromOffset(lewa, gora)
		else
			srodek.AnchorPoint = Vector2.new(0.5, 0)
			srodek.Position = UDim2.new(0.5, 0, 0, gora)
		end
		if zegarPodSpodem then
			zegar.AnchorPoint = Vector2.new(0.5, 0)
			zegar.Position = UDim2.new(0.5, 0, 0, gora + naturalnaWys * skala + 16)
		else
			zegar.AnchorPoint = Vector2.new(1, 0)
			zegar.Position = UDim2.new(1, -margines, 0, gora)
		end
		ladowanie.Position = UDim2.new(0.5, 0, 0, gora)

		dopasowuje = false
	end

	dopasuj()
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(dopasuj)
	local kamera = workspace.CurrentCamera
	if kamera then
		kamera:GetPropertyChangedSignal("ViewportSize"):Connect(dopasuj)
	end

	return {
		pokaz = function(stan: Typy.Stan)
			ladowanie.Visible = false
			srodek.Pieniadze.Visible = true
			srodek.Ocena.Visible = true
			srodek.Karnety.Visible = true
			zegar.Visible = true
			local tekstKasy = kasa(stan.pieniadze)
			local tekstOceny = ocena(stan.ocena)
			local tekstKarnetow = tostring(stan.karnety)
			local zmieniony = pieniadze.Text ~= tekstKasy or ocenaWartosc.Text ~= tekstOceny or karnety.Text ~= tekstKarnetow
			pieniadze.Text = tekstKasy
			ocenaWartosc.Text = tekstOceny
			karnety.Text = tekstKarnetow
			if zmieniony or not naturalneAktualne then
				naturalneAktualne = false
				dopasuj()
			end
			ustawZegar(zegar.Tarcza, stan.minuta, stan.dzien)
		end,
	}
end

return Pasek
