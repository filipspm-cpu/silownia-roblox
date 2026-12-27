-- Gym Hydrant: skan kodu QR, nalewanie do bidonu i picie bez limitu. Tylko wygląd, bez pieniędzy.
local Players = game:GetService("Players")

local Ekwipunek = require(script.Parent:WaitForChild("Ekwipunek"))

local Hydrant = {}

local NAZWA = "MyGym_GymHydrant"
local PIK = "rbxasset://sounds/electronicpingshort.wav"
local NALEWANIE = "rbxassetid://9113555949"
local LYKI = "rbxassetid://9114687054"
local WYSOKOSC = 0.66 -- wysokość bidonu
local ODEJSCIE = 25 -- dalej niż tyle studów trzeba zeskanować kod jeszcze raz

-- Bidon trzymany pionowo, kciuk w górę.
local CHWYT = CFrame.fromMatrix(Vector3.new(-0.22, -0.16, 0), Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis)
local POZIOMO = CFrame.Angles(0, 0, math.rad(90)) -- walec w Robloxie leży na boku

local zajety = false
local glosnik: AudioEmitter? = nil

local function czescHydrantu(nazwa: string): BasePart?
	local calosc = workspace:FindFirstChild(NAZWA)
	local model = calosc and calosc:FindFirstChild("GymHydrant")
	local czesc = model and model:FindFirstChild(nazwa)
	if czesc and czesc:IsA("BasePart") then
		return czesc
	end
	return nil
end

local function prompt(): ProximityPrompt?
	local kran = czescHydrantu("Kran")
	local znaleziony = kran and kran:FindFirstChild("Prompt")
	if znaleziony and znaleziony:IsA("ProximityPrompt") then
		return znaleziony
	end
	return nil
end

local function zagraj(asset: string, glosnosc: number, tempo: number?): AudioPlayer?
	local kran = czescHydrantu("Kran")
	if not kran then
		return nil
	end
	local emiter = glosnik
	if not (emiter and emiter.Parent == kran) then
		emiter = Instance.new("AudioEmitter")
		emiter.DistanceAttenuationMode = Enum.DistanceAttenuationMode.InverseTapered
		emiter.DistanceAttenuationBounds = NumberRange.new(8, 38)
		emiter.Parent = kran
		glosnik = emiter
	end
	local player = Instance.new("AudioPlayer")
	player.Asset = asset
	player.Volume = glosnosc
	player.PlaybackSpeed = tempo or 1
	local przewod = Instance.new("Wire")
	przewod.SourceInstance = player
	przewod.TargetInstance = emiter
	przewod.Parent = player
	player.Parent = kran
	player:Play()
	task.delay(8, function()
		player:Destroy()
	end)
	return player
end

local function ekranZielony(tak: boolean)
	local ekran = czescHydrantu("Ekran")
	local gui = ekran and ekran:FindFirstChild("Gui")
	local ok = gui and gui:FindFirstChild("Ok")
	if ok and ok:IsA("Frame") then
		ok.Visible = tak
	end
end

function Hydrant.zajmij(klient: boolean?): boolean
	local kran = czescHydrantu("Kran")
	if zajety or not kran then
		return false
	end
	-- Klient nie wpycha się przed gracza, który stoi przy hydrancie.
	local postac = Players.LocalPlayer.Character
	local root = postac and postac:FindFirstChild("HumanoidRootPart")
	if klient and root and root:IsA("BasePart") and (root.Position - kran.Position).Magnitude < 14 then
		return false
	end
	zajety = true
	local p = prompt()
	if p then
		p.Enabled = false
	end
	return true
end

function Hydrant.zwolnij()
	zajety = false
	ekranZielony(false)
	local woda = czescHydrantu("Woda")
	if woda then
		woda.Transparency = 1
	end
	local p = prompt()
	if p then
		p.Enabled = true
	end
end

-- Miejsce, w którym staje klient, i kierunek patrzenia na urządzenie.
function Hydrant.miejsce(): (Vector3?, Vector3?)
	local calosc = workspace:FindFirstChild(NAZWA)
	local markery = calosc and calosc:FindFirstChild("NPC_Markers")
	local stand = markery and markery:FindFirstChild("Stand")
	local kran = czescHydrantu("Kran")
	if stand and stand:IsA("BasePart") and kran then
		local d = kran.Position - stand.Position
		return stand.Position, Vector3.new(d.X, 0, d.Z).Unit
	end
	return nil, nil
end

function Hydrant.skanuj(model: Model)
	local ekran = czescHydrantu("Ekran")
	if not ekran then
		return
	end
	Ekwipunek.skanuj(model, ekran, function()
		zagraj(PIK, 0.45, 1.1)
		task.delay(0.13, zagraj, PIK, 0.45, 1.65)
		ekranZielony(true)
	end)
end

function Hydrant.napij(model: Model)
	local dlon = model:FindFirstChild("RightHand")
	local glowa = model:FindFirstChild("Head")
	local tors = model:FindFirstChild("UpperTorso")
	local kran = czescHydrantu("Kran")
	local woda = czescHydrantu("Woda")
	if not (dlon and dlon:IsA("BasePart") and glowa and glowa:IsA("BasePart") and tors and tors:IsA("BasePart") and kran and woda) then
		return
	end

	Ekwipunek.pokazTelefon(model, false, true)
	local bidon = Instance.new("Model")
	bidon.Name = "Bidon"

	local function walec(nazwa: string, srednica: number, kolor: Color3, material: Enum.Material, przezroczystosc: number): (Part, Weld)
		local p = Instance.new("Part")
		p.Name = nazwa
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(0.05, srednica, srednica)
		p.Color = kolor
		p.Material = material
		p.Transparency = przezroczystosc
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CFrame = dlon.CFrame
		p.Parent = bidon
		local weld = Instance.new("Weld")
		weld.Part0 = dlon
		weld.Part1 = p
		weld.Parent = p
		return p, weld
	end

	local scianka, w1 = walec("Scianka", 0.3, Color3.fromRGB(206, 224, 232), Enum.Material.SmoothPlastic, 0.6)
	scianka.Size = Vector3.new(WYSOKOSC, 0.3, 0.3)
	w1.C0 = CHWYT * POZIOMO
	local dno, w2 = walec("Dno", 0.31, Color3.fromRGB(28, 31, 36), Enum.Material.SmoothPlastic, 0)
	dno.Size = Vector3.new(0.1, 0.31, 0.31)
	w2.C0 = CHWYT * CFrame.new(0, -WYSOKOSC / 2, 0) * POZIOMO
	local pasek, w3 = walec("Pasek", 0.31, Color3.fromRGB(150, 196, 48), Enum.Material.SmoothPlastic, 0)
	pasek.Size = Vector3.new(0.05, 0.31, 0.31)
	w3.C0 = CHWYT * CFrame.new(0, WYSOKOSC / 2, 0) * POZIOMO
	local plyn, w4 = walec("Woda", 0.25, Color3.fromRGB(96, 170, 216), Enum.Material.SmoothPlastic, 1)

	local function poziom(ile: number)
		local wys = math.max(ile * (WYSOKOSC - 0.14), 0.02)
		plyn.Size = Vector3.new(wys, 0.25, 0.25)
		plyn.Transparency = if ile <= 0.01 then 1 else 0.25
		w4.C0 = CHWYT * CFrame.new(0, -WYSOKOSC / 2 + 0.06 + wys / 2, 0) * POZIOMO
	end
	local function zmieniaj(od: number, doIlu: number, czas: number)
		local t0 = os.clock()
		while bidon.Parent do
			local a = math.clamp((os.clock() - t0) / czas, 0, 1)
			poziom(od + (doIlu - od) * a)
			if a >= 1 then
				break
			end
			task.wait()
		end
	end
	poziom(0)
	bidon.Parent = model

	local doDloni = CHWYT:Inverse()
	local d = kran.Position - tors.Position
	local patrzy = Vector3.new(d.X, 0, d.Z).Unit
	local obrot = CFrame.lookAt(Vector3.zero, patrzy)

	-- Podstawia bidon pod kran.
	local podKranem = kran.Position - Vector3.new(0, 0.24 + WYSOKOSC / 2, 0)
	Ekwipunek.ruch(model, (obrot + podKranem) * doDloni, 0.6)
	woda.Transparency = 0.3
	local szum = zagraj(NALEWANIE, 0.5)
	zmieniaj(0, 1, 2)
	woda.Transparency = 1
	if szum then
		szum:Stop()
	end
	task.wait(0.2)

	-- Pije, przechylając bidon do ust.
	local twarz = glowa:FindFirstChild("FaceFrontAttachment")
	local usta = if twarz and twarz:IsA("Attachment")
		then twarz.WorldPosition - Vector3.new(0, 0.22, 0)
		else glowa.Position + patrzy * 0.6 - Vector3.new(0, 0.2, 0)
	local przechyl = obrot * CFrame.Angles(math.rad(102), 0, 0)
	local srodek = usta + patrzy * 0.06 - przechyl.UpVector * (WYSOKOSC / 2)
	Ekwipunek.ruch(model, (przechyl + srodek) * doDloni, 0.7)
	zagraj(LYKI, 0.5)
	zmieniaj(1, 0, 1.9)
	Ekwipunek.ruch(model, (obrot + tors.Position + patrzy * 1.1) * doDloni, 0.45)
	bidon:Destroy()
	Ekwipunek.pusc(model, 0.3)
	Ekwipunek.pokazTelefon(model, false)
end

local function uzyjJakoGracz(poSkanie: boolean): boolean
	local postac = Players.LocalPlayer.Character
	local root = postac and postac:FindFirstChild("HumanoidRootPart")
	local miejsce, patrzy = Hydrant.miejsce()
	if not (postac and root and root:IsA("BasePart") and miejsce and patrzy) then
		return false
	end
	if not Hydrant.zajmij() then
		return false
	end
	local ok, err = pcall(function()
		root.Anchored = true
		local start = root.CFrame
		local cel = CFrame.lookAt(Vector3.zero, patrzy) + Vector3.new(miejsce.X, start.Y, miejsce.Z)
		local t0 = os.clock()
		while postac.Parent do
			local a = math.clamp((os.clock() - t0) / 0.35, 0, 1)
			root.CFrame = start:Lerp(cel, a)
			if a >= 1 then
				break
			end
			task.wait()
		end
		if not poSkanie then
			Ekwipunek.dajTelefon(postac)
			Hydrant.skanuj(postac)
			Ekwipunek.zabierzTelefon(postac)
		end
		ekranZielony(true)
		Hydrant.napij(postac)
	end)
	root.Anchored = false
	local bidon = postac:FindFirstChild("Bidon")
	if bidon then
		bidon:Destroy()
	end
	Ekwipunek.zabierzTelefon(postac)
	Ekwipunek.sprzatnij(postac)
	Hydrant.zwolnij()
	if not ok then
		warn(err)
	end
	return ok
end

-- Gracz: jeden skan, potem pije ile chce, dopóki nie odejdzie od hydrantu.
function Hydrant.start()
	task.spawn(function()
		local zeskanowany = false
		local podpiety: ProximityPrompt? = nil
		while true do
			local p = prompt()
			if p and p ~= podpiety then
				podpiety = p
				p.Triggered:Connect(function()
					if uzyjJakoGracz(zeskanowany) then
						zeskanowany = true
						p.ActionText = "Drink water"
					end
				end)
			end
			local postac = Players.LocalPlayer.Character
			local root = postac and postac:FindFirstChild("HumanoidRootPart")
			local kran = czescHydrantu("Kran")
			if zeskanowany and root and root:IsA("BasePart") and kran and (root.Position - kran.Position).Magnitude > ODEJSCIE then
				zeskanowany = false
				if p then
					p.ActionText = "Scan QR"
				end
			end
			task.wait(0.5)
		end
	end)
end

return Hydrant

