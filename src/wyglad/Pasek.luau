-- Pasek na górze ekranu. Pokazuje stan z serwera i niczego nie liczy.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Typy = require(ReplicatedStorage:WaitForChild("Wspolne"):WaitForChild("Typy"))

local TLO = Color3.fromRGB(22, 23, 26)
local KAFEL = Color3.fromRGB(36, 38, 43)
local TEKST = Color3.fromRGB(240, 240, 236)
local OPIS = Color3.fromRGB(168, 170, 176)
local AKCENT = Color3.fromRGB(212, 72, 58)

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
	return znak .. table.concat(kawalki, " ") .. " zł"
end

local function godzina(minuta: number): string
	local doba = math.max(0, math.floor(minuta))
	return string.format("%d:%02d", math.floor(doba / 60), doba % 60)
end

local function ocena(wartosc: number): string
	local tekst = string.format("%.1f", wartosc)
	return string.sub(tekst, 1, -3) .. "," .. string.sub(tekst, -1)
end

local function kafel(rodzic: Instance, nazwa: string, kolejnosc: number): (Frame, TextLabel)
	local ramka = Instance.new("Frame")
	ramka.Name = nazwa
	ramka.BackgroundColor3 = KAFEL
	ramka.BorderSizePixel = 0
	ramka.AutomaticSize = Enum.AutomaticSize.XY
	ramka.LayoutOrder = kolejnosc
	ramka.Parent = rodzic

	local rog = Instance.new("UICorner")
	rog.CornerRadius = UDim.new(0, 8)
	rog.Parent = ramka

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.Parent = ramka

	local uklad = Instance.new("UIListLayout")
	uklad.FillDirection = Enum.FillDirection.Vertical
	uklad.SortOrder = Enum.SortOrder.LayoutOrder
	uklad.Padding = UDim.new(0, 1)
	uklad.Parent = ramka

	local podpis = Instance.new("TextLabel")
	podpis.Name = "Podpis"
	podpis.BackgroundTransparency = 1
	podpis.AutomaticSize = Enum.AutomaticSize.XY
	podpis.Font = Enum.Font.Gotham
	podpis.TextSize = 13
	podpis.TextColor3 = OPIS
	podpis.TextXAlignment = Enum.TextXAlignment.Left
	podpis.LayoutOrder = 1
	podpis.Parent = ramka

	local wartosc = Instance.new("TextLabel")
	wartosc.Name = "Wartosc"
	wartosc.BackgroundTransparency = 1
	wartosc.AutomaticSize = Enum.AutomaticSize.XY
	wartosc.Font = Enum.Font.GothamMedium
	wartosc.TextSize = 20
	wartosc.TextColor3 = TEKST
	wartosc.TextXAlignment = Enum.TextXAlignment.Left
	wartosc.LayoutOrder = 2
	wartosc.Parent = ramka

	return ramka, wartosc
end

function Pasek.utworz(ekran: ScreenGui)
	local ramka = Instance.new("Frame")
	ramka.Name = "Pasek"
	ramka.BackgroundColor3 = TLO
	ramka.BorderSizePixel = 0
	ramka.Size = UDim2.new(1, 0, 0, 0)
	ramka.AutomaticSize = Enum.AutomaticSize.Y
	ramka.Parent = ekran

	local tresc = Instance.new("Frame")
	tresc.Name = "Tresc"
	tresc.BackgroundTransparency = 1
	tresc.Size = UDim2.new(1, 0, 0, 0)
	tresc.AutomaticSize = Enum.AutomaticSize.Y
	tresc.Parent = ramka

	local pasekAkcent = Instance.new("Frame")
	pasekAkcent.Name = "Akcent"
	pasekAkcent.BackgroundColor3 = AKCENT
	pasekAkcent.BorderSizePixel = 0
	pasekAkcent.Size = UDim2.new(1, 0, 0, 3)
	pasekAkcent.AnchorPoint = Vector2.new(0, 1)
	pasekAkcent.Position = UDim2.new(0, 0, 1, 0)
	pasekAkcent.Parent = ramka

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 12)
	padding.PaddingRight = UDim.new(0, 12)
	padding.PaddingTop = UDim.new(0, 8)
	padding.PaddingBottom = UDim.new(0, 10)
	padding.Parent = tresc

	local uklad = Instance.new("UIListLayout")
	uklad.FillDirection = Enum.FillDirection.Horizontal
	uklad.HorizontalAlignment = Enum.HorizontalAlignment.Center
	uklad.VerticalAlignment = Enum.VerticalAlignment.Center
	uklad.SortOrder = Enum.SortOrder.LayoutOrder
	uklad.Padding = UDim.new(0, 8)
	uklad.Wraps = true
	uklad.Parent = tresc

	local ladowanie = Instance.new("TextLabel")
	ladowanie.Name = "Ladowanie"
	ladowanie.BackgroundTransparency = 1
	ladowanie.AutomaticSize = Enum.AutomaticSize.XY
	ladowanie.Font = Enum.Font.GothamMedium
	ladowanie.TextSize = 16
	ladowanie.TextColor3 = TEKST
	ladowanie.Text = "Wczytuję siłownię…"
	ladowanie.LayoutOrder = 0
	ladowanie.Parent = tresc

	local _, pieniadze = kafel(tresc, "Pieniadze", 1)
	local _, dzien = kafel(tresc, "Dzien", 2)
	local _, ocenaWartosc = kafel(tresc, "Ocena", 3)
	local _, karnety = kafel(tresc, "Karnety", 4)

	tresc.Pieniadze.Podpis.Text = "Pieniądze"
	tresc.Dzien.Podpis.Text = "Dzień i godzina"
	tresc.Ocena.Podpis.Text = "Ocena"
	tresc.Karnety.Podpis.Text = "Karnety"

	tresc.Pieniadze.Visible = false
	tresc.Dzien.Visible = false
	tresc.Ocena.Visible = false
	tresc.Karnety.Visible = false

	local self = {
		pokaz = function(stan: Typy.Stan)
			ladowanie.Visible = false
			tresc.Pieniadze.Visible = true
			tresc.Dzien.Visible = true
			tresc.Ocena.Visible = true
			tresc.Karnety.Visible = true
			pieniadze.Text = zl(stan.pieniadze)
			dzien.Text = string.format("Dzień %d, %s", stan.dzien, godzina(stan.minuta))
			ocenaWartosc.Text = ocena(stan.ocena)
			karnety.Text = tostring(stan.karnety)
		end,
	}

	return self
end

return Pasek
