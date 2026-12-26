-- Pasek na górze ekranu. Pokazuje stan z serwera i niczego nie liczy.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Typy = require(ReplicatedStorage:WaitForChild("Wspolne"):WaitForChild("Typy"))

local CIEMNY = Color3.fromRGB(16, 14, 26)
local BIALY = Color3.fromRGB(255, 255, 255)
local ZLOTO = Color3.fromRGB(255, 206, 84)

local Pasek = {}

local function zl(kwota: number): string
	local zaokraglone = math.round(kwota)
	local znak = if zaokraglone < 0 then "-" else ""
	local cyfry = tostring(math.abs(zaokraglone))
	local kawalki = {}
	while #cyfry > 3 do
		table.insert(kawalki, 1, string.sub(cyfry, -3))
		cyfry = string.sub(cyfry, 1, -4)
	end
	table.insert(kawalki, 1, cyfry)
	return znak .. table.concat(kawalki, " ")
end

local function godzina(minuta: number): string
	local doba = math.max(0, math.floor(minuta))
	return string.format("%d:%02d", math.floor(doba / 60), doba % 60)
end

local function ocena(wartosc: number): string
	local tekst = string.format("%.1f", wartosc)
	return string.sub(tekst, 1, -3) .. "," .. string.sub(tekst, -1)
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
		znak.Text = "zł"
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

function Pasek.utworz(ekran: ScreenGui)
	local ramka = Instance.new("Frame")
	ramka.Name = "Pasek"
	ramka.BackgroundTransparency = 1
	ramka.Size = UDim2.new(1, 0, 0, 0)
	ramka.AutomaticSize = Enum.AutomaticSize.Y
	ramka.Parent = ekran

	local odstep = Instance.new("UIPadding")
	odstep.PaddingTop = UDim.new(0, 12)
	odstep.PaddingLeft = UDim.new(0, 12)
	odstep.PaddingRight = UDim.new(0, 12)
	odstep.Parent = ramka

	local taca = Instance.new("Frame")
	taca.Name = "Taca"
	taca.BackgroundColor3 = Color3.fromRGB(22, 20, 34)
	taca.BackgroundTransparency = 0.12
	taca.BorderSizePixel = 0
	taca.AutomaticSize = Enum.AutomaticSize.XY
	taca.AnchorPoint = Vector2.new(0.5, 0)
	taca.Position = UDim2.new(0.5, 0, 0, 12)
	taca.Parent = ramka
	local limit = Instance.new("UISizeConstraint")
	limit.Name = "Limit"
	limit.Parent = taca
	local tacaRog = Instance.new("UICorner")
	tacaRog.CornerRadius = UDim.new(0, 22)
	tacaRog.Parent = taca
	obrys(taca, 3, ZLOTO)
	cien(taca, CIEMNY, 8)

	local tacaOdstep = Instance.new("UIPadding")
	tacaOdstep.PaddingLeft = UDim.new(0, 10)
	tacaOdstep.PaddingRight = UDim.new(0, 10)
	tacaOdstep.PaddingTop = UDim.new(0, 8)
	tacaOdstep.PaddingBottom = UDim.new(0, 8)
	tacaOdstep.Parent = taca

	local uklad = Instance.new("UIListLayout")
	uklad.FillDirection = Enum.FillDirection.Horizontal
	uklad.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uklad.VerticalAlignment = Enum.VerticalAlignment.Center
	uklad.SortOrder = Enum.SortOrder.LayoutOrder
	uklad.Padding = UDim.new(0, 10)
	uklad.Wraps = true
	uklad.Parent = taca

	local ladowanie = Instance.new("TextLabel")
	ladowanie.Name = "Ladowanie"
	ladowanie.BackgroundColor3 = Color3.fromRGB(88, 92, 255)
	ladowanie.AutomaticSize = Enum.AutomaticSize.XY
	ladowanie.Font = Enum.Font.FredokaOne
	ladowanie.TextSize = 22
	ladowanie.TextColor3 = BIALY
	ladowanie.Text = "  Wczytuję siłownię…  "
	ladowanie.LayoutOrder = 0
	ladowanie.Parent = taca
	rog(ladowanie, 0.5)
	obrys(ladowanie, 3, CIEMNY)
	polysk(ladowanie, Color3.fromRGB(88, 92, 255))

	local pieniadze = kafel(taca, "Pieniadze", 1, Color3.fromRGB(46, 196, 92), "moneta", "Pieniądze")
	local dzien = kafel(taca, "Dzien", 2, Color3.fromRGB(64, 148, 255), "dzien", "Dzień")
	local czas = kafel(taca, "Godzina", 3, Color3.fromRGB(146, 92, 255), "zegar", "Godzina")
	local ocenaWartosc = kafel(taca, "Ocena", 4, Color3.fromRGB(255, 186, 46), "gwiazda", "Ocena")
	local karnety = kafel(taca, "Karnety", 5, Color3.fromRGB(255, 92, 122), "karnet", "Karnety")

	taca.Pieniadze.Visible = false
	taca.Dzien.Visible = false
	taca.Godzina.Visible = false
	taca.Ocena.Visible = false
	taca.Karnety.Visible = false

	local function dopasuj()
		local kamera = workspace.CurrentCamera
		local szerokosc = if kamera then kamera.ViewportSize.X else 1280
		limit.MaxSize = Vector2.new(math.max(220, szerokosc - 24), 10000)
		if szerokosc < 780 then
			taca.AutomaticSize = Enum.AutomaticSize.Y
			taca.Size = UDim2.new(1, -24, 0, 0)
		else
			taca.Size = UDim2.fromOffset(0, 0)
			taca.AutomaticSize = Enum.AutomaticSize.XY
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
			taca.Pieniadze.Visible = true
			taca.Dzien.Visible = true
			taca.Godzina.Visible = true
			taca.Ocena.Visible = true
			taca.Karnety.Visible = true
			pieniadze.Text = zl(stan.pieniadze) .. " zł"
			dzien.Text = tostring(stan.dzien)
			local numer = taca.Dzien.Ikona:FindFirstChild("Numer", true)
			if numer and numer:IsA("TextLabel") then
				numer.Text = tostring(stan.dzien)
			end
			czas.Text = godzina(stan.minuta)
			ocenaWartosc.Text = ocena(stan.ocena)
			karnety.Text = tostring(stan.karnety)
		end,
	}
end

return Pasek
