-- Dziewczyny w stylu anime: Natalka (ruch i menu rozmowy) i Yuki (na razie sam ruch). Ich modele stoją w grze w Studio.
-- Wszystko jest tylko na niby u gracza: nie rusza pieniędzy ani stanu gry.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local MODEL = "Natalka"
local BEZ_MENU = { "Yuki" } -- modele, które tylko stoją i machają
local IMIE = "Natalka"
local CO_ILE_MACHA = NumberRange.new(8, 15) -- sekundy
local ZASIEG = 16 -- dalej menu samo się zamyka
local TLO, KARTA = Color3.fromRGB(14, 20, 36), Color3.fromRGB(30, 40, 64)
local ROZ, BIALY = Color3.fromRGB(240, 120, 170), Color3.fromRGB(242, 244, 247)

local RUCHY = {
	stanie = "rbxassetid://941003647",
	chod = "rbxassetid://507767714",
	machanie = "rbxassetid://507770239",
	smiech = "rbxassetid://507770818",
	doping = "rbxassetid://507770677",
	taniec1 = "rbxassetid://507771019",
	taniec2 = "rbxassetid://507776043",
	taniec3 = "rbxassetid://507777268",
}
-- Dźwięki ze sklepu Robloxa. Żeby zmienić dźwięk, podmień numer.
local DZWIEKI = {
	czesc = "rbxassetid://126659847005704",
	chichot = "rbxassetid://122153687786981",
	jej = "rbxassetid://73662226443282",
	nya = "rbxassetid://137965684634919",
	uwu = "rbxassetid://139219844119994",
	ojej = "rbxassetid://85115672249239",
	kajdanki = "rbxassetid://9114764435",
}
local GLOSNOSC = { czesc = 0.4, chichot = 2.5, jej = 0.6, nya = 0.9, uwu = 0.7, ojej = 0.6, kajdanki = 2 }
local ZARTY = {
	"Why did the dumbbell go to school? It wanted to be a smartbell!",
	"I told my muscles a joke. They cracked up!",
	"My favorite exercise? Running... out of snacks!",
	"Why are gyms so cool? They're full of fans!",
}
local PORADY = {
	"Warm up for five minutes before you lift!",
	"Don't forget to drink water between sets!",
	"Good form first, heavy weights later!",
	"Rest days make you stronger too!",
}
local DOPING = { "You can do it! One more rep!", "Go go go! You're amazing!", "Best gym owner ever!" }
local ZNAKI = { "Rock", "Paper", "Scissors" }

local los = Random.new()
local NpcAnime = {}

local function losowy(lista: { string }): string
	return lista[los:NextInteger(1, #lista)]
end

local function rog(rodzic: Instance, px: number)
	local r = Instance.new("UICorner")
	r.CornerRadius = UDim.new(0, px)
	r.Parent = rodzic
end

local function guzik(rodzic: Instance, tekst: string, klik: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Name = tekst
	b.Text = tekst
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.TextColor3 = BIALY
	b.BackgroundColor3 = KARTA
	b.AutoButtonColor = false
	b.Parent = rodzic
	rog(b, 10)
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = ROZ }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = KARTA }):Play()
	end)
	b.Activated:Connect(klik)
	return b
end

local function konfetti(glowa: BasePart)
	local punkt = Instance.new("Attachment")
	punkt.Position = Vector3.new(0, 1.5, 0)
	punkt.Parent = glowa
	for _, kolor in { ROZ, Color3.fromRGB(255, 214, 90), Color3.fromRGB(100, 200, 255) } do
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(kolor)
		e.Size = NumberSequence.new(0.18)
		e.Lifetime = NumberRange.new(1.5, 2.5)
		e.Speed = NumberRange.new(8, 14)
		e.SpreadAngle = Vector2.new(50, 50)
		e.Acceleration = Vector3.new(0, -14, 0)
		e.RotSpeed = NumberRange.new(-300, 300)
		e.Rate = 0
		e.Parent = punkt
		e:Emit(30)
	end
	Debris:AddItem(punkt, 3)
end

-- Serduszka z radości: lecą w górę, kołyszą się i znikają.
local function serduszka(glowa: BasePart)
	for i = 1, 12 do
		task.delay((i - 1) * 0.12, function()
			local b = Instance.new("BillboardGui")
			b.Name = "Serduszko"
			b.Size = UDim2.fromScale(0.1, 0.1)
			b.LightInfluence = 0
			b.Adornee = glowa
			local x, z = los:NextNumber(-1.3, 1.3), los:NextNumber(-0.6, 0.6)
			b.StudsOffsetWorldSpace = Vector3.new(x, 0.2, z)
			local t = Instance.new("TextLabel")
			t.BackgroundTransparency = 1
			t.Size = UDim2.fromScale(1, 1)
			t.Text = "♥"
			t.TextScaled = true
			t.TextColor3 = if i % 2 == 0 then ROZ else Color3.fromRGB(255, 84, 112)
			t.Rotation = los:NextInteger(-20, 20)
			t.Parent = b
			b.Parent = glowa

			local czas = los:NextNumber(1.6, 2.3)
			local r = los:NextNumber(0.5, 0.85)
			TweenService:Create(b, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.fromScale(r, r) }):Play()
			TweenService:Create(b, TweenInfo.new(czas, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
				StudsOffsetWorldSpace = Vector3.new(x + los:NextNumber(-0.5, 0.5), los:NextNumber(3, 4.2), z),
			}):Play()
			TweenService:Create(t, TweenInfo.new(0.5), { Rotation = -t.Rotation }):Play()
			TweenService:Create(t, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, czas - 0.6), { TextTransparency = 1 }):Play()
			Debris:AddItem(b, czas + 0.1)
		end)
	end
end

local function koktajl(model: Instance)
	local reka = model:FindFirstChild("RightHand")
	if not reka or not reka:IsA("BasePart") or model:FindFirstChild("Koktajl") then
		return
	end
	local zbior = Instance.new("Model")
	zbior.Name = "Koktajl"
	local function czesc(rozmiar: Vector3, gdzie: CFrame, kolor: Color3)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Size = rozmiar
		p.Color = kolor
		p.Material = Enum.Material.SmoothPlastic
		p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
		p.CFrame = reka.CFrame * CFrame.new(0, -0.1, -0.35) * CFrame.Angles(math.rad(-90), 0, 0) * gdzie * CFrame.Angles(0, 0, math.rad(90))
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = reka, p
		w.Parent = p
		p.Parent = zbior
	end
	czesc(Vector3.new(0.7, 0.42, 0.42), CFrame.identity, Color3.fromRGB(255, 150, 190))
	czesc(Vector3.new(0.1, 0.48, 0.48), CFrame.new(0, 0.38, 0), BIALY)
	czesc(Vector3.new(0.5, 0.07, 0.07), CFrame.new(0.06, 0.62, 0), Color3.fromRGB(90, 200, 160))
	zbior.Parent = model
	Debris:AddItem(zbior, 10)
end

local STAL, JASNA_STAL = Color3.fromRGB(168, 174, 184), Color3.fromRGB(214, 219, 227)
local CIEMNY, CZARNY = Color3.fromRGB(96, 101, 112), Color3.fromRGB(18, 18, 22)

local function staw(model: Instance, nazwa: string, zlacze: string): any
	local c = model:FindFirstChild(nazwa)
	local j = c and c:FindFirstChild(zlacze)
	return if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then j else nil
end

-- Ręce z przodu, nadgarstki obok siebie. Prawa strona to lustrzane odbicie lewej.
local BARK, LOKIEC = Vector3.new(23.3, -24.2, 23.8), 36.9 -- stopnie

local function katy(v: Vector3): CFrame
	return CFrame.Angles(math.rad(v.X), math.rad(v.Y), math.rad(v.Z))
end

local POZA_KAJDANKI = {
	{ "LeftUpperArm", "LeftShoulder", katy(BARK) },
	{ "RightUpperArm", "RightShoulder", katy(Vector3.new(BARK.X, -BARK.Y, -BARK.Z)) },
	{ "LeftLowerArm", "LeftElbow", CFrame.Angles(math.rad(LOKIEC), 0, 0) },
	{ "RightLowerArm", "RightElbow", CFrame.Angles(math.rad(LOKIEC), 0, 0) },
	{ "LeftHand", "LeftWrist", CFrame.identity },
	{ "RightHand", "RightWrist", CFrame.identity },
}

local function metal(rodzic: Instance, doCzego: BasePart, rozmiar: Vector3, cf: CFrame, kolor: Color3, ksztalt: Enum.PartType?)
	local p = Instance.new("Part")
	p.Shape = ksztalt or Enum.PartType.Block
	p.Size = rozmiar
	p.CFrame = cf
	p.Color = kolor
	p.Material = Enum.Material.Metal
	p.Reflectance = 0.15
	p.CastShadow = false
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = doCzego, p
	w.Parent = p
	p.Parent = rodzic
end

-- Owal z krótkich odcinków w płaszczyźnie XZ. Służy do obręczy i do ogniw łańcucha.
local function owal(rodzic: Instance, doCzego: BasePart, cf: CFrame, rx: number, rz: number, wys: number, grub: number, ile: number, kolor: Color3)
	for i = 1, ile do
		local a, b = (i - 1) / ile * math.pi * 2, i / ile * math.pi * 2
		local p = Vector3.new(math.cos(a) * rx, 0, math.sin(a) * rz)
		local q = Vector3.new(math.cos(b) * rx, 0, math.sin(b) * rz)
		metal(rodzic, doCzego, Vector3.new(grub, wys, (q - p).Magnitude + grub * 0.5), cf * CFrame.lookAt((p + q) / 2, q), kolor)
	end
end

local PROMIEN = 0.31

-- Jedna obręcz. cf to środek nadgarstka: Y wzdłuż ręki, X w stronę drugiej ręki.
local function obracz(rodzic: Instance, reka: BasePart, cf: CFrame, strona: number)
	owal(rodzic, reka, cf, PROMIEN, PROMIEN, 0.1, 0.045, 24, STAL)
	for _, s in { -1, 1 } do
		owal(rodzic, reka, cf * CFrame.new(0, s * 0.055, 0), PROMIEN + 0.012, PROMIEN + 0.012, 0.025, 0.06, 24, JASNA_STAL)
	end
	-- zawias po zewnętrznej stronie
	metal(rodzic, reka, Vector3.new(0.17, 0.08, 0.08), cf * CFrame.new(-PROMIEN - 0.03, 0, 0) * CFrame.Angles(0, 0, math.rad(90)), CIEMNY, Enum.PartType.Cylinder)
	-- zamek z dziurką na klucz, od strony łańcucha i widoczny z przodu
	local zamek = cf * CFrame.Angles(0, math.rad(50) * strona, 0) * CFrame.new(PROMIEN + 0.03, 0, 0)
	metal(rodzic, reka, Vector3.new(0.1, 0.18, 0.2), zamek, STAL)
	metal(rodzic, reka, Vector3.new(0.012, 0.055, 0.055), zamek * CFrame.new(0.051, 0.02, 0), CZARNY, Enum.PartType.Cylinder)
	metal(rodzic, reka, Vector3.new(0.012, 0.06, 0.022), zamek * CFrame.new(0.051, -0.02, 0), CZARNY)
end

local function zalozKajdanki(model: Instance): (Model, RBXScriptConnection)
	local stawy = {}
	for _, e in POZA_KAJDANKI do
		local j = staw(model, e[1], e[2])
		if j then
			table.insert(stawy, { m = j, cf = e[3] })
		end
	end
	local poza = RunService.PreSimulation:Connect(function()
		for _, s in stawy do
			s.m.Transform = s.cf
		end
	end)
	local zbior = Instance.new("Model")
	zbior.Name = "Kajdanki"
	zbior.Parent = model

	task.spawn(function()
		-- najpierw ręce muszą się ułożyć, dopiero wtedy wiadomo, gdzie dać łańcuch
		for _ = 1, 3 do
			RunService.PostSimulation:Wait()
		end
		local lewa, prawa = model:FindFirstChild("LeftHand"), model:FindFirstChild("RightHand")
		if not zbior.Parent or not lewa or not prawa then
			return
		end
		local function nadgarstek(reka: BasePart, druga: BasePart): CFrame
			local os = reka.CFrame.UpVector
			local srodek = reka.Position + os * reka.Size.Y * 0.42
			local bok = druga.Position + druga.CFrame.UpVector * druga.Size.Y * 0.42 - srodek
			bok = (bok - os * bok:Dot(os)).Unit
			return CFrame.fromMatrix(srodek, bok, os)
		end
		local cl, cp = nadgarstek(lewa, prawa), nadgarstek(prawa, lewa)
		obracz(zbior, lewa, cl, 1)
		obracz(zbior, prawa, cp, -1)

		-- ogniwa na zmianę płasko i na sztorc
		local a = (cl * CFrame.new(PROMIEN + 0.02, 0, 0)).Position
		local b = (cp * CFrame.new(PROMIEN + 0.02, 0, 0)).Position
		local dl = (b - a).Magnitude
		local ile = math.max(3, math.round(dl / 0.1))
		local krok = dl / ile
		local tor = CFrame.lookAt(a, b, model:GetPivot().UpVector)
		for i = 1, ile do
			local cf = tor * CFrame.new(0, 0, -(i - 0.5) * krok) * CFrame.Angles(0, 0, if i % 2 == 0 then math.rad(90) else 0)
			owal(zbior, lewa, cf, 0.042, krok * 0.5 + 0.03, 0.024, 0.024, 10, JASNA_STAL)
		end
	end)
	return zbior, poza
end

-- Chodzenie za graczem. Idzie po jego śladach, więc nie wchodzi w ściany i trafia w drzwi i na schody.
-- Rusza się tylko u tego gracza, który ją zawołał.
local ODSTEP_STOP, ODSTEP_START, ZA_DALEKO = 5, 7, 80

type Chodzenie = { ustaw: (boolean) -> (), idzie: () -> boolean }

local function chodzenie(model: Instance, humanoid: Humanoid, root: BasePart, chod: AnimationTrack): Chodzenie
	local wzrost = Vector3.new(0, root.Size.Y / 2 + humanoid.HipHeight, 0)
	local slad: { Vector3 } = {}
	local wRuchu = false
	local polaczenie: RBXScriptConnection? = nil

	local function stoj()
		if wRuchu then
			wRuchu = false
			chod:Stop(0.2)
		end
	end

	local function krok(dt: number)
		local postac = Players.LocalPlayer.Character
		local h = postac and postac:FindFirstChildOfClass("Humanoid")
		local r = postac and postac:FindFirstChild("HumanoidRootPart")
		if not h or not r or not r:IsA("BasePart") or h.Health <= 0 then
			stoj()
			return
		end
		local cel = r.Position - Vector3.new(0, r.Size.Y / 2 + h.HipHeight, 0)
		local naZiemi = h.FloorMaterial ~= Enum.Material.Air and not h.Sit
		local moje = root.Position - wzrost

		-- gracz się przeniósł, na przykład po odrodzeniu
		if (cel - moje).Magnitude > ZA_DALEKO then
			if naZiemi then
				table.clear(slad)
				stoj()
				root.CFrame = CFrame.new(cel + wzrost) * r.CFrame.Rotation * CFrame.new(0, 0, 3)
			end
			return
		end

		if naZiemi and (cel - (slad[#slad] or moje)).Magnitude > 1 then
			table.insert(slad, cel)
		end

		local odleglosc = (cel - moje).Magnitude
		if odleglosc < ODSTEP_STOP or #slad == 0 then
			stoj()
			if #slad > 10 then
				table.clear(slad) -- gracz kręci się obok, nie ma po co powtarzać kółek
			end
		elseif not wRuchu and odleglosc > ODSTEP_START then
			wRuchu = true
			chod:Play(0.2)
		end

		local patrz = cel - moje
		if wRuchu then
			local v = math.clamp(odleglosc * 1.8, 8, math.max(h.WalkSpeed * 1.25, 18))
			chod:AdjustSpeed(v / 16)
			local ile = v * dt
			while ile > 0 and slad[1] do
				local d = slad[1] - moje
				if d.Magnitude > 0.05 then
					patrz = d
				end
				if d.Magnitude <= ile then
					ile -= d.Magnitude
					moje = slad[1]
					table.remove(slad, 1)
				else
					moje += d.Unit * ile
					ile = 0
				end
			end
		end
		patrz = Vector3.new(patrz.X, 0, patrz.Z)
		local obrot = root.CFrame.Rotation
		if patrz.Magnitude > 0.05 then
			obrot = obrot:Lerp(CFrame.lookAt(Vector3.zero, patrz), 1 - math.exp(-10 * dt))
		end
		root.CFrame = CFrame.new(moje + wzrost) * obrot
	end

	return {
		idzie = function()
			return polaczenie ~= nil
		end,
		ustaw = function(tak: boolean)
			if polaczenie then
				polaczenie:Disconnect()
				polaczenie = nil
			end
			table.clear(slad)
			stoj()
			if tak then
				polaczenie = RunService.Heartbeat:Connect(krok)
			end
		end,
	}
end

local function menu(model: Instance, root: BasePart, graj: (string, number?) -> (), stopRuch: () -> (), spacer: Chodzenie)
	local gracz = Players.LocalPlayer
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = IMIE
	prompt.ActionText = "Talk"
	prompt.MaxActivationDistance = 9
	prompt.RequiresLineOfSight = false
	prompt.Parent = root

	local ekran = Instance.new("ScreenGui")
	ekran.Name = "MenuMimi"
	ekran.ResetOnSpawn = false
	ekran.DisplayOrder = 15
	ekran.Enabled = false
	ekran.Parent = gracz:WaitForChild("PlayerGui")

	local okno = Instance.new("Frame")
	okno.Name = "Okno"
	okno.AnchorPoint = Vector2.new(0.5, 1)
	okno.Position = UDim2.new(0.5, 0, 1, -24)
	okno.Size = UDim2.fromOffset(600, 274)
	okno.BackgroundColor3 = TLO
	okno.BackgroundTransparency = 0.05
	okno.Active = true
	okno.Parent = ekran
	rog(okno, 18)
	local ramka = Instance.new("UIStroke")
	ramka.Color = ROZ
	ramka.Thickness = 2
	ramka.Parent = okno
	local skala = Instance.new("UIScale")
	skala.Parent = okno

	local function napis(tekst: string, px: number, kolor: Color3, y: number, wys: number): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Text = tekst
		t.Font = if px > 17 then Enum.Font.GothamBold else Enum.Font.GothamMedium
		t.TextSize = px
		t.TextColor3 = kolor
		t.TextWrapped = true
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Position = UDim2.fromOffset(20, y)
		t.Size = UDim2.new(1, -80, 0, wys)
		t.Parent = okno
		return t
	end
	napis(IMIE, 20, ROZ, 12, 24)
	local mowa = napis("", 17, BIALY, 40, 44)

	local pole = Instance.new("Frame")
	pole.Name = "Guziki"
	pole.BackgroundTransparency = 1
	pole.Position = UDim2.fromOffset(20, 96)
	pole.Size = UDim2.new(1, -40, 0, 160)
	pole.Parent = okno

	local dzwieki: { [string]: Sound } = {}
	for nazwa, id in DZWIEKI do
		local d = Instance.new("Sound")
		d.Name = "Glos_" .. nazwa
		d.SoundId = id
		d.Volume = GLOSNOSC[nazwa] or 0.6
		d.RollOffMinDistance, d.RollOffMaxDistance = 10, 60
		d.Parent = root
		dzwieki[nazwa] = d
	end
	-- Nowy głos ucisza poprzedni. Brzęk kajdanek gra osobno.
	local function glos(nazwa: string)
		for n, d in dzwieki do
			if n ~= "kajdanki" then
				d:Stop()
			end
		end
		dzwieki[nazwa]:Play()
	end

	local numerMowy = 0
	local function powiedz(tekst: string, dzwiek: string?)
		if dzwiek then
			glos(dzwiek)
		end
		numerMowy += 1
		local moj = numerMowy
		mowa.Text = tekst
		mowa.MaxVisibleGraphemes = 0
		task.spawn(function()
			for i = 1, #tekst do
				if numerMowy ~= moj then
					return
				end
				mowa.MaxVisibleGraphemes = i
				task.wait(0.02)
			end
			mowa.MaxVisibleGraphemes = -1
		end)
	end

	local function ustawGuziki(lista: { { any } })
		pole:ClearAllChildren()
		local siatka = Instance.new("UIGridLayout")
		siatka.CellSize = UDim2.new(0.25, -8, 0, 46)
		siatka.CellPadding = UDim2.fromOffset(10, 10)
		siatka.SortOrder = Enum.SortOrder.LayoutOrder
		siatka.Parent = pole
		for i, w in lista do
			guzik(pole, w[1], w[2]).LayoutOrder = i
		end
	end

	local zakuta = false
	local kajdanki: Model? = nil
	local pozaKajdanek: RBXScriptConnection? = nil
	local glowneGuziki: () -> { { any } }
	local gra: { { any } } = {}

	local function odkuj()
		if pozaKajdanek then
			pozaKajdanek:Disconnect()
			pozaKajdanek = nil
		end
		if kajdanki then
			kajdanki:Destroy()
			kajdanki = nil
		end
		zakuta = false
	end

	local function zakuj()
		if zakuta then
			return
		end
		local kok = model:FindFirstChild("Koktajl")
		if kok then
			kok:Destroy()
		end
		stopRuch()
		kajdanki, pozaKajdanek = zalozKajdanki(model)
		zakuta = true
	end

	for i, znak in ZNAKI do
		table.insert(gra, { znak, function()
			if zakuta then
				powiedz("I can't play like this! Uncuff me first!")
				return
			end
			local jej = los:NextInteger(1, 3)
			local wynik = (i - jej) % 3
			if wynik == 0 then
				powiedz("I picked " .. ZNAKI[jej] .. " too! It's a tie!", "chichot")
				graj("smiech")
			elseif wynik == 1 then
				powiedz("I picked " .. ZNAKI[jej] .. ". You win! So good!", "jej")
				graj("doping")
			else
				powiedz("I picked " .. ZNAKI[jej] .. ". I win! Hehe!", "chichot")
				graj("taniec3", 4)
			end
		end })
	end
	table.insert(gra, { "Back", function()
		ustawGuziki(glowneGuziki())
		powiedz("What should we do next?")
	end })

	glowneGuziki = function()
		return {
			{ "Say hi", function()
				powiedz("Hi hi, " .. gracz.DisplayName .. "! Welcome to the gym!", "czesc")
				if not zakuta then
					graj("machanie")
				end
			end },
			{ "Dance", function()
				if zakuta then
					powiedz("I can't dance in cuffs! Uncuff me first!")
					return
				end
				powiedz("Watch my moves!", "jej")
				graj("taniec" .. los:NextInteger(1, 3), 8)
			end },
			{ "Tell a joke", function()
				powiedz(losowy(ZARTY), "chichot")
				if not zakuta then
					graj("smiech")
				end
			end },
			{ "Mini game", function()
				ustawGuziki(gra)
				powiedz(if zakuta then "I can try... but my hands are cuffed!" else "Rock, paper, scissors! Pick one!", "nya")
			end },
			{ "Smoothie", function()
				if zakuta then
					powiedz("I can't hold a cup like this!")
					return
				end
				powiedz("Strawberry! My favorite! Thank you!", "uwu")
				graj("doping")
				koktajl(model)
			end },
			{ "Confetti", function()
				local glowa = model:FindFirstChild("Head")
				if glowa and glowa:IsA("BasePart") then
					konfetti(glowa)
				end
				powiedz("Yaaay! Party time!", "jej")
				if not zakuta then
					graj("doping")
				end
			end },
			{ "Cheer me on", function()
				powiedz(losowy(DOPING), "jej")
				if not zakuta then
					graj("doping")
				end
			end },
			{ "Gym tip", function()
				powiedz(losowy(PORADY), "nya")
				if not zakuta then
					graj("machanie")
				end
			end },
			{ if spacer.idzie() then "Stay here" else "Follow me", function()
				if spacer.idzie() then
					spacer.ustaw(false)
					powiedz("Okay! I'll wait right here!", "nya")
				else
					stopRuch()
					spacer.ustaw(true)
					powiedz(if zakuta then "Okay, okay, I'm coming..." else "Yay! I'm right behind you!", if zakuta then "nya" else "jej")
				end
				ustawGuziki(glowneGuziki())
			end },
			{ if zakuta then "Uncuff" else "Cuff", function()
				if zakuta then
					odkuj()
					local glowa = model:FindFirstChild("Head")
					if glowa and glowa:IsA("BasePart") then
						serduszka(glowa)
					end
					powiedz("Phew! Thanks. I'll wait for the officer next time!", "uwu")
					dzwieki.kajdanki:Play()
					graj("machanie")
				else
					zakuj()
					powiedz("Ohhhhhh nooo! I'm not a criminal! I'll wait for the officer...", "ojej")
					dzwieki.kajdanki:Play()
				end
				ustawGuziki(glowneGuziki())
			end },
		}
	end

	local function docelowaSkala(): number
		local v = (Workspace.CurrentCamera :: Camera).ViewportSize
		return math.clamp(math.min((v.X - 24) / 600, v.Y / 480), 0.5, 1)
	end
	local function zamknij()
		numerMowy += 1
		ekran.Enabled = false
		prompt.Enabled = true
	end
	local x = guzik(okno, "X", zamknij)
	x.AnchorPoint = Vector2.new(1, 0)
	x.Position = UDim2.new(1, -14, 0, 12)
	x.Size = UDim2.fromOffset(36, 36)

	prompt.Triggered:Connect(function()
		if ekran.Enabled then
			return
		end
		prompt.Enabled = false
		ustawGuziki(glowneGuziki())
		local cel = docelowaSkala()
		skala.Scale = cel * 0.8
		ekran.Enabled = true
		TweenService:Create(skala, TweenInfo.new(0.22, Enum.EasingStyle.Back), { Scale = cel }):Play()
		powiedz(if zakuta then "I'm still cuffed... waiting for the officer!" else "Hiii! I'm " .. IMIE .. "! What do you want to do?", if zakuta then "ojej" else "czesc")
		if not zakuta then
			graj("machanie")
		end
		while ekran.Enabled do
			local postac = gracz.Character
			local r = postac and postac:FindFirstChild("HumanoidRootPart")
			if not r or not r:IsA("BasePart") or (r.Position - root.Position).Magnitude > ZASIEG then
				zamknij()
			end
			task.wait(0.3)
		end
	end)
end

local function ozyw(nazwaModelu: string, zMenu: boolean)
	task.spawn(function()
		local model = Workspace:WaitForChild(nazwaModelu, 30)
		local humanoid = model and model:WaitForChild("Humanoid", 30)
		local animator = humanoid and humanoid:WaitForChild("Animator", 30)
		local root = model and model:WaitForChild("HumanoidRootPart", 30)
		if not animator or not root then
			return
		end
		local sciezki: { [string]: AnimationTrack } = {}
		for nazwa, id in RUCHY do
			local a = Instance.new("Animation")
			a.AnimationId = id
			local t = animator:LoadAnimation(a)
			t.Looped = nazwa == "stanie" or nazwa == "chod" or string.sub(nazwa, 1, 6) == "taniec"
			t.Priority = if nazwa == "stanie" then Enum.AnimationPriority.Idle elseif nazwa == "chod" then Enum.AnimationPriority.Movement else Enum.AnimationPriority.Action
			sciezki[nazwa] = t
		end
		sciezki.stanie:Play()

		local teraz: AnimationTrack? = nil
		local numer = 0
		local function stopRuch()
			numer += 1
			if teraz then
				teraz:Stop(0.2)
			end
			teraz = nil
		end
		local function graj(nazwa: string, czas: number?)
			stopRuch()
			local moj = numer
			local t = sciezki[nazwa]
			teraz = t
			t:Play(0.25)
			if czas then
				task.delay(czas, function()
					if numer == moj then
						t:Stop(0.3)
					end
				end)
			end
		end
		local spacer: Chodzenie? = nil
		if zMenu then
			spacer = chodzenie(model, humanoid, root, sciezki.chod)
			menu(model, root, graj, stopRuch, spacer)
		end

		while model.Parent do
			task.wait(los:NextNumber(CO_ILE_MACHA.Min, CO_ILE_MACHA.Max))
			if not (spacer and spacer.idzie()) and not model:FindFirstChild("Kajdanki") and not (teraz and teraz.IsPlaying) then
				graj("machanie")
			end
		end
	end)
end

function NpcAnime.start()
	ozyw(MODEL, true)
	for _, nazwa in BEZ_MENU do
		ozyw(nazwa, false)
	end
end

return NpcAnime
