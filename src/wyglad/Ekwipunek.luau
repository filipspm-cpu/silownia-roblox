-- Torba sportowa i telefon z kodem QR. Dokłada je klientowi, niczego nie liczy.
local Ekwipunek = {}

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

function Ekwipunek.ubierz(model: Model)
	local tors = model:FindFirstChild("UpperTorso")
	local dlon = model:FindFirstChild("RightHand")
	if not (tors and tors:IsA("BasePart") and dlon and dlon:IsA("BasePart")) then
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

	local telefon = Instance.new("Model")
	telefon.Name = "Telefon"
	telefon.Parent = model

	local obudowa = czesc("Obudowa", Vector3.new(0.38, 0.74, 0.06), Color3.fromRGB(16, 16, 18), Enum.Material.SmoothPlastic)
	obudowa.Parent = telefon
	przyspawaj(dlon, obudowa, CFrame.new(0, -0.12, -0.18) * CFrame.Angles(math.rad(-80), 0, 0))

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
	tytul.Text = "Karnet"
	tytul.Parent = tlo

	narysujQr(tlo)

	local cel = Instance.new("Part")
	cel.Name = "CelTelefonu"
	cel.Size = Vector3.new(0.2, 0.2, 0.2)
	cel.Transparency = 1
	cel.CanCollide = false
	cel.CanQuery = false
	cel.CanTouch = false
	cel.Massless = true
	cel.Parent = model
	przyspawaj(tors, cel, CFrame.new(0.45, 0.1, -0.7))

	local ik = Instance.new("IKControl")
	ik.Name = "PokazTelefon"
	ik.Type = Enum.IKControlType.Position
	ik.ChainRoot = model:FindFirstChild("RightUpperArm")
	ik.EndEffector = dlon
	ik.Target = cel
	ik.SmoothTime = 0.08
	ik.Weight = 1
	ik.Enabled = false
	ik.Parent = model:FindFirstChildOfClass("Humanoid")
end

local function przesunCel(cel: BasePart, punkt: Vector3, czas: number)
	local start = cel.Position
	local t0 = os.clock()
	while os.clock() - t0 < czas do
		local a = math.clamp((os.clock() - t0) / czas, 0, 1)
		a = a * a * (3 - 2 * a)
		cel.CFrame = CFrame.new(start:Lerp(punkt, a))
		task.wait()
	end
	cel.CFrame = CFrame.new(punkt)
end

function Ekwipunek.przyloz(model: Model, czytnik: Vector3)
	local cel = model:FindFirstChild("CelTelefonu")
	local tors = model:FindFirstChild("UpperTorso")
	local bark = model:FindFirstChild("RightUpperArm")
	if not (cel and cel:IsA("BasePart") and tors and tors:IsA("BasePart") and bark and bark:IsA("BasePart")) then
		Ekwipunek.pokazTelefon(model, true)
		task.wait(1.1)
		return
	end

	local spojenie = cel:FindFirstChildOfClass("WeldConstraint")
	if spojenie then
		spojenie:Destroy()
	end
	cel.Anchored = true

	Ekwipunek.pokazTelefon(model, true)
	local start = tors.Position + tors.CFrame.LookVector * 0.55 + Vector3.new(0.15, 0.15, 0)
	cel.CFrame = CFrame.new(start)

	local odBarku = czytnik - bark.Position
	local dystans = math.max(odBarku.Magnitude, 0.1)
	local siegniecie = math.clamp(dystans - 0.12, 1.1, 2.05)
	local przyCzytniku = bark.Position + odBarku.Unit * siegniecie

	przesunCel(cel, przyCzytniku, 0.55)
	task.wait(0.35)
	przesunCel(cel, przyCzytniku + odBarku.Unit * 0.16, 0.12)
	przesunCel(cel, przyCzytniku, 0.14)
	task.wait(0.28)
end

function Ekwipunek.pokazTelefon(model: Model, widoczny: boolean)
	local telefon = model:FindFirstChild("Telefon")
	local obudowa = telefon and telefon:FindFirstChild("Obudowa")
	local ekran = obudowa and obudowa:FindFirstChild("Ekran")
	if ekran and ekran:IsA("SurfaceGui") then
		ekran.Enabled = widoczny
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local ik = humanoid and humanoid:FindFirstChild("PokazTelefon")
	if ik and ik:IsA("IKControl") then
		ik.Enabled = widoczny
	end
end

return Ekwipunek
