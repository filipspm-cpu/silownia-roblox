-- Statystyki na środku i zegar w rogu. Pokazuje stan z serwera i niczego nie liczy.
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
	local reka = Instance.new("Frame")
	reka.Name = nazwa
	reka.BackgroundColor3 = kolor
	reka.BorderSizePixel = 0
	reka.AnchorPoint = Vector2.new(0.5, 1)
	reka.Position = UDim2.fromScale(0.5, 0.5)
	reka.Size = UDim2.fromOffset(grubosc, dlugosc)
	reka.Parent = rodzic
	rog(reka, 1)
	return reka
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
	local czas = zegar.Parent and zegar.Parent:FindFirstChild("Czas")
	if czas and czas:IsA("TextLabel") then
		czas.Text = godzina(minuta)
	end
	local dzienEtykieta = zegar.Parent and zegar.Parent:FindFirstChild("Dzien")
	if dzienEtykieta and dzienEtykieta:IsA("TextLabel") then
		dzienEtykieta.Text = "Day " .. tostring(dzien)
	end
end

local function ukladTarczy(tarcza: Frame, rozmiar: number)
	tarcza.Size = UDim2.fromOffset(rozmiar, rozmiar)
	local promien = rozmiar * 0.39
	for i = 0, 11 do
		local znaczek = tarcza:FindFirstChild("Znaczek" .. i)
		if znaczek and znaczek:IsA("Frame") then
			local kat = math.rad(i * 30)
			local grubosc = if i % 3 == 0 then math.max(3, math.floor(rozmiar * 0.034)) else math.max(2, math.floor(rozmiar * 0.026))
			local dlugosc = if i % 3 == 0 then math.max(8, math.floor(rozmiar * 0.09)) else math.max(6, math.floor(rozmiar * 0.06))
			znaczek.Size = UDim2.fromOffset(grubosc, dlugosc)
			znaczek.Position = UDim2.new(0.5, math.sin(kat) * promien, 0.5, -math.cos(kat) * promien)
		end
	end
	for _, para in { { "12", 0 }, { "3", 90 }, { "6", 180 }, { "9", 270 } } do
		local numer = tarcza:FindFirstChild("Numer" .. para[1])
		if numer and numer:IsA("TextLabel") then
			local kat = math.rad(para[2])
			local odsun = rozmiar * 0.28
			numer.TextSize = math.max(11, math.floor(rozmiar * 0.13))
			numer.Size = UDim2.fromOffset(math.floor(rozmiar * 0.28), math.floor(rozmiar * 0.22))
			numer.Position = UDim2.new(0.5, math.sin(kat) * odsun, 0.5, -math.cos(kat) * odsun)
		end
	end
	local mala = tarcza:FindFirstChild("Mala")
	if mala and mala:IsA("Frame") then
		mala.Size = UDim2.fromOffset(math.max(4, math.floor(rozmiar * 0.042)), math.floor(rozmiar * 0.24))
	end
	local duza = tarcza:FindFirstChild("Duza")
	if duza and duza:IsA("Frame") then
		duza.Size = UDim2.fromOffset(math.max(3, math.floor(rozmiar * 0.028)), math.floor(rozmiar * 0.34))
	end
	local srodek = tarcza:FindFirstChild("Srodek")
	if srodek and srodek:IsA("Frame") then
		local pin = math.max(8, math.floor(rozmiar * 0.085))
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
	tarcza.BackgroundColor3 = Color3.fromRGB(255, 244, 214)
	tarcza.BorderSizePixel = 0
	tarcza.AnchorPoint = Vector2.new(0.5, 0)
	tarcza.Position = UDim2.new(0.5, 0, 0, 0)
	tarcza.Size = UDim2.fromOffset(118, 118)
	tarcza.Parent = pudelko
	rog(tarcza, 1)
	obrys(tarcza, 4, Color3.fromRGB(255, 196, 72))
	cien(tarcza, CIEMNY, 5)
	polysk(tarcza, Color3.fromRGB(255, 236, 196))

	for i = 0, 11 do
		local znaczek = Instance.new("Frame")
		znaczek.Name = "Znaczek" .. i
		znaczek.BackgroundColor3 = if i % 3 == 0 then Color3.fromRGB(88, 52, 18) else Color3.fromRGB(168, 124, 64)
		znaczek.BorderSizePixel = 0
		znaczek.AnchorPoint = Vector2.new(0.5, 0.5)
		znaczek.Rotation = i * 30
		znaczek.Parent = tarcza
		rog(znaczek, 1)
	end

	for _, liczba in { "12", "3", "6", "9" } do
		local numer = Instance.new("TextLabel")
		numer.Name = "Numer" .. liczba
		numer.BackgroundTransparency = 1
		numer.AnchorPoint = Vector2.new(0.5, 0.5)
		numer.Font = Enum.Font.FredokaOne
		numer.TextColor3 = Color3.fromRGB(88, 52, 18)
		numer.Text = liczba
		numer.Parent = tarcza
	end

	wskazowka(tarcza, "Mala", 28, 5, Color3.fromRGB(72, 42, 16))
	wskazowka(tarcza, "Duza", 40, 3, Color3.fromRGB(196, 92, 28))
	local srodek = kolo(tarcza, 10, Color3.fromRGB(255, 196, 72), 54, 54)
	srodek.Name = "Srodek"
	obrys(srodek, 2, CIEMNY)
	ukladTarczy(tarcza, 118)

	local czas = Instance.new("TextLabel")
	czas.Name = "Czas"
	czas.BackgroundTransparency = 1
	czas.AnchorPoint = Vector2.new(0.5, 0)
	czas.Position = UDim2.new(0.5, 0, 0, 120)
	czas.Size = UDim2.fromOffset(120, 26)
	czas.Font = Enum.Font.FredokaOne
	czas.TextSize = 24
	czas.TextColor3 = BIALY
	czas.Text = "—"
	czas.Parent = pudelko
	obrys(czas, 2.2, CIEMNY)

	local dzien = Instance.new("TextLabel")
	dzien.Name = "Dzien"
	dzien.BackgroundTransparency = 1
	dzien.AnchorPoint = Vector2.new(0.5, 0)
	dzien.Position = UDim2.new(0.5, 0, 0, 144)
	dzien.Size = UDim2.fromOffset(120, 20)
	dzien.Font = Enum.Font.GothamBold
	dzien.TextSize = 16
	dzien.TextColor3 = BIALY
	dzien.Text = "Day —"
	dzien.Parent = pudelko
	obrys(dzien, 1.6, CIEMNY)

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
	srodek.Position = UDim2.new(0.5, 0, 0, 14)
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
	ladowanie.Position = UDim2.new(0.5, 0, 0, 16)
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

	srodek.Pieniadze.Visible = false
	srodek.Ocena.Visible = false
	srodek.Karnety.Visible = false
	zegar.Visible = false

	local function ustawZegarRozmiar(rozmiar: number)
		ukladTarczy(zegar.Tarcza, rozmiar)
		zegar.Size = UDim2.fromOffset(rozmiar + 10, rozmiar + 50)
		zegar.Czas.Position = UDim2.new(0.5, 0, 0, rozmiar + 2)
		zegar.Czas.Size = UDim2.fromOffset(rozmiar + 10, 26)
		zegar.Czas.TextSize = if rozmiar < 110 then 20 else 24
		zegar.Dzien.Position = UDim2.new(0.5, 0, 0, rozmiar + 26)
		zegar.Dzien.Size = UDim2.fromOffset(rozmiar + 10, 20)
	end

	local function dopasuj()
		local kamera = workspace.CurrentCamera
		local szerokosc = if kamera then kamera.ViewportSize.X else 1280
		if szerokosc < 640 then
			uklad.FillDirection = Enum.FillDirection.Vertical
			uklad.HorizontalAlignment = Enum.HorizontalAlignment.Left
			srodek.AnchorPoint = Vector2.new(0, 0)
			srodek.Position = UDim2.new(0, 12, 0, 10)
			ustawZegarRozmiar(92)
			zegar.Position = UDim2.new(1, -12, 0, 10)
		elseif szerokosc < 980 then
			uklad.FillDirection = Enum.FillDirection.Horizontal
			uklad.HorizontalAlignment = Enum.HorizontalAlignment.Center
			srodek.AnchorPoint = Vector2.new(0.5, 0)
			srodek.Position = UDim2.new(0.5, -48, 0, 10)
			ustawZegarRozmiar(100)
			zegar.Position = UDim2.new(1, -14, 0, 12)
		else
			uklad.FillDirection = Enum.FillDirection.Horizontal
			uklad.HorizontalAlignment = Enum.HorizontalAlignment.Center
			srodek.AnchorPoint = Vector2.new(0.5, 0)
			srodek.Position = UDim2.new(0.5, 0, 0, 14)
			ustawZegarRozmiar(140)
			zegar.Position = UDim2.new(1, -18, 0, 14)
		end
	end

	dopasuj()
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
			pieniadze.Text = kasa(stan.pieniadze)
			ocenaWartosc.Text = ocena(stan.ocena)
			karnety.Text = tostring(stan.karnety)
			ustawZegar(zegar.Tarcza, stan.minuta, stan.dzien)
		end,
	}
end

return Pasek
