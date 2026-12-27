-- Torba sportowa, telefon z kodem QR i ruch prawej ręki. Tylko wygląd, niczego nie liczy.
local Ekwipunek = {}

-- Ułożenie telefonu w dłoni: palce w górę telefonu, ekran od strony wnętrza dłoni.
local CHWYT_TELEFONU = CFrame.fromMatrix(Vector3.new(-0.17, -0.14, 0), Vector3.zAxis, -Vector3.yAxis, Vector3.xAxis)

local function czesc(nazwa: string, rozmiar: Vector3, kolor: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = nazwa
	p.Size = rozmiar
	p.Color = kolor
	p.Material = material
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	return p
end

local function przyspawaj(czesc0: BasePart, czesc1: BasePart, offset: CFrame)
	czesc1.CFrame = czesc0.CFrame * offset
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = czesc0
	weld.Part1 = czesc1
	weld.Parent = czesc1
end

local function kratka(rodzic: Instance, x: number, y: number, rozmiar: number, kolor: Color3)
	local pole = Instance.new("Frame")
	pole.BackgroundColor3 = kolor
	pole.BorderSizePixel = 0
	pole.Position = UDim2.fromOffset(x, y)
	pole.Size = UDim2.fromOffset(rozmiar, rozmiar)
	pole.Parent = rodzic
end

local function narysujQr(ekran: Frame)
	local komorka = 6
	local start = 8
	for y = 0, 14 do
		for x = 0, 14 do
			local znacznik = (x < 5 and y < 5) or (x > 9 and y < 5) or (x < 5 and y > 9)
			local czarny = false
			if znacznik then
				local lx = if x > 9 then x - 10 else x
				local ly = if y > 9 then y - 10 else y
				local d = math.max(math.abs(lx - 2), math.abs(ly - 2))
				czarny = d ~= 2
			else
				czarny = (x * 7 + y * 13 + x * y * 3) % 5 < 2
			end
			if czarny then
				kratka(ekran, start + x * komorka, start + 16 + y * komorka, komorka - 1, Color3.fromRGB(18, 18, 22))
			end
		end
	end
end

function Ekwipunek.dajTelefon(model: Model)
	local dlon = model:FindFirstChild("RightHand")
	if not (dlon and dlon:IsA("BasePart")) or model:FindFirstChild("Telefon") then
		return
	end

	local telefon = Instance.new("Model")
	telefon.Name = "Telefon"
	telefon.Parent = model

	local obudowa = czesc("Obudowa", Vector3.new(0.38, 0.74, 0.06), Color3.fromRGB(16, 16, 18), Enum.Material.SmoothPlastic)
	obudowa.Parent = telefon
	local weld = Instance.new("Weld")
	weld.Part0 = dlon
	weld.Part1 = obudowa
	weld.C0 = CHWYT_TELEFONU
	weld.Parent = obudowa

	local ekran = Instance.new("SurfaceGui")
	ekran.Name = "Ekran"
	ekran.Face = Enum.NormalId.Front
	ekran.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	ekran.PixelsPerStud = 140
	ekran.LightInfluence = 0
	ekran.Enabled = false
	ekran.Parent = obudowa

	local tlo = Instance.new("Frame")
	tlo.BackgroundColor3 = Color3.fromRGB(245, 246, 248)
	tlo.BorderSizePixel = 0
	tlo.Size = UDim2.fromScale(1, 1)
	tlo.Parent = ekran

	local tytul = Instance.new("TextLabel")
	tytul.BackgroundTransparency = 1
	tytul.Position = UDim2.fromOffset(4, 2)
	tytul.Size = UDim2.new(1, -8, 0, 14)
	tytul.Font = Enum.Font.GothamBold
	tytul.TextSize = 11
	tytul.TextColor3 = Color3.fromRGB(24, 24, 28)
	tytul.Text = "GYM PASS"
	tytul.Parent = tlo

	narysujQr(tlo)
end

function Ekwipunek.ubierz(model: Model)
	local tors = model:FindFirstChild("UpperTorso")
	if not (tors and tors:IsA("BasePart")) then
		return
	end

	local torba = Instance.new("Model")
	torba.Name = "TorbaSportowa"
	torba.Parent = model

	local korpus = czesc("Korpus", Vector3.new(1.15, 0.72, 0.48), Color3.fromRGB(28, 32, 40), Enum.Material.Fabric)
	korpus.Parent = torba
	przyspawaj(tors, korpus, CFrame.new(0.15, -0.15, 0.72) * CFrame.Angles(0, math.rad(8), math.rad(-12)))

	local kieszen = czesc("Kieszen", Vector3.new(0.7, 0.38, 0.08), Color3.fromRGB(46, 52, 64), Enum.Material.Fabric)
	kieszen.Parent = torba
	przyspawaj(korpus, kieszen, CFrame.new(0, -0.04, -0.26))

	local pasek = czesc("Pasek", Vector3.new(0.12, 1.15, 0.08), Color3.fromRGB(22, 24, 28), Enum.Material.SmoothPlastic)
	pasek.Parent = torba
	przyspawaj(tors, pasek, CFrame.new(-0.42, 0.15, 0.28) * CFrame.Angles(math.rad(18), 0, math.rad(18)))

	Ekwipunek.dajTelefon(model)
end

function Ekwipunek.zabierzTelefon(model: Model)
	local telefon = model:FindFirstChild("Telefon")
	if telefon then
		telefon:Destroy()
	end
end

-- Zapala albo gasi ekran telefonu. Schowany telefon jest niewidoczny.
function Ekwipunek.pokazTelefon(model: Model, swieci: boolean, schowany: boolean?)
	local telefon = model:FindFirstChild("Telefon")
	local obudowa = telefon and telefon:FindFirstChild("Obudowa")
	if obudowa and obudowa:IsA("BasePart") then
		obudowa.Transparency = if schowany then 1 else 0
		local ekran = obudowa:FindFirstChild("Ekran")
		if ekran and ekran:IsA("SurfaceGui") then
			ekran.Enabled = swieci and not schowany
		end
	end
end

local function sterowanie(model: Model): (IKControl?, BasePart?)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local dlon = model:FindFirstChild("RightHand")
	local ramie = model:FindFirstChild("RightUpperArm")
	if not (humanoid and dlon and ramie) then
		return nil, nil
	end
	local ik = humanoid:FindFirstChild("RamieIK")
	local cel = model:FindFirstChild("CelDloni")
	if ik and ik:IsA("IKControl") and cel and cel:IsA("BasePart") then
		return ik, cel
	end
	local nowyCel = czesc("CelDloni", Vector3.new(0.1, 0.1, 0.1), Color3.new(), Enum.Material.SmoothPlastic)
	nowyCel.Transparency = 1
	nowyCel.CastShadow = false
	nowyCel.Anchored = true
	nowyCel.Parent = model
	local nowe = Instance.new("IKControl")
	nowe.Name = "RamieIK"
	nowe.Type = Enum.IKControlType.Transform
	nowe.ChainRoot = ramie
	nowe.EndEffector = dlon
	nowe.Target = nowyCel
	nowe.SmoothTime = 0
	nowe.Weight = 0
	nowe.Enabled = false
	nowe.Parent = humanoid
	return nowe, nowyCel
end

local function zasieg(model: Model): (Vector3, number)
	local ramie = model:FindFirstChild("RightUpperArm") :: BasePart
	local przedramie = model:FindFirstChild("RightLowerArm") :: BasePart
	local dlon = model:FindFirstChild("RightHand") :: BasePart
	local tors = model:FindFirstChild("UpperTorso") :: BasePart
	local bark = tors:FindFirstChild("RightShoulderRigAttachment")
	local b1 = ramie:FindFirstChild("RightShoulderRigAttachment")
	local l1 = ramie:FindFirstChild("RightElbowRigAttachment")
	local l2 = przedramie:FindFirstChild("RightElbowRigAttachment")
	local n1 = przedramie:FindFirstChild("RightWristRigAttachment")
	local n2 = dlon:FindFirstChild("RightWristRigAttachment")
	if
		bark and bark:IsA("Attachment") and b1 and b1:IsA("Attachment") and l1 and l1:IsA("Attachment")
		and l2 and l2:IsA("Attachment") and n1 and n1:IsA("Attachment") and n2 and n2:IsA("Attachment")
	then
		return bark.WorldPosition, (b1.Position - l1.Position).Magnitude + (l2.Position - n1.Position).Magnitude + n2.Position.Magnitude
	end
	return ramie.Position, 1.9
end

-- Płynnie prowadzi prawą dłoń do podanego ułożenia. Nie sięga dalej, niż pozwala ręka.
function Ekwipunek.ruch(model: Model, dokad: CFrame, czas: number)
	local ik, cel = sterowanie(model)
	local dlon = model:FindFirstChild("RightHand")
	if not (ik and cel and dlon and dlon:IsA("BasePart")) then
		task.wait(czas)
		return
	end
	local bark, dlugosc = zasieg(model)
	local wektor = dokad.Position - bark
	if wektor.Magnitude > dlugosc * 0.97 then
		dokad = dokad.Rotation + bark + wektor.Unit * dlugosc * 0.97
	end
	if not ik.Enabled then
		cel.CFrame = dlon.CFrame
		ik.Weight = 1
		ik.Enabled = true
	end
	local start = cel.CFrame
	local t0 = os.clock()
	while model.Parent do
		local a = math.clamp((os.clock() - t0) / czas, 0, 1)
		cel.CFrame = start:Lerp(dokad, a * a * (3 - 2 * a))
		if a >= 1 then
			break
		end
		task.wait()
	end
end

-- Oddaje rękę zwykłej animacji.
function Ekwipunek.pusc(model: Model, czas: number)
	local ik = sterowanie(model)
	if not (ik and ik.Enabled) then
		return
	end
	local t0 = os.clock()
	while model.Parent do
		local a = math.clamp((os.clock() - t0) / czas, 0, 1)
		ik.Weight = 1 - a * a * (3 - 2 * a)
		if a >= 1 then
			break
		end
		task.wait()
	end
	ik.Enabled = false
end

function Ekwipunek.sprzatnij(model: Model)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local ik = humanoid and humanoid:FindFirstChild("RamieIK")
	if ik then
		ik:Destroy()
	end
	local cel = model:FindFirstChild("CelDloni")
	if cel then
		cel:Destroy()
	end
end

-- Wyjmuje telefon, patrzy na kod QR i przykłada go do tabletu. naSkan odpala się w chwili piknięcia.
function Ekwipunek.skanuj(model: Model, ekranTabletu: BasePart, naSkan: () -> ())
	local tors = model:FindFirstChild("UpperTorso")
	local glowa = model:FindFirstChild("Head")
	if not (tors and tors:IsA("BasePart") and glowa and glowa:IsA("BasePart") and model:FindFirstChild("RightLowerArm")) then
		naSkan()
		return
	end
	local doDloni = CHWYT_TELEFONU:Inverse()

	Ekwipunek.pokazTelefon(model, true)
	local przed = (tors.CFrame * CFrame.new(0.3, 0.3, -1.15)).Position
	Ekwipunek.ruch(model, CFrame.lookAt(przed, glowa.Position) * doDloni, 0.5)
	task.wait(0.45)

	local przod = ekranTabletu.CFrame.LookVector
	local blisko = ekranTabletu.Position + przod * 0.5
	Ekwipunek.ruch(model, CFrame.lookAt(blisko, blisko - przod) * doDloni, 0.5)
	task.wait(0.2)
	local styk = ekranTabletu.Position + przod * 0.28
	Ekwipunek.ruch(model, CFrame.lookAt(styk, styk - przod) * doDloni, 0.15)
	naSkan()
	task.wait(0.45)
	Ekwipunek.pusc(model, 0.35)
	Ekwipunek.pokazTelefon(model, false)
end

return Ekwipunek

