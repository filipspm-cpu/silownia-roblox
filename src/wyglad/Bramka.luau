-- Otwiera skrzydła bramek z mapy i gra krótki dźwięk udanej płatności. Niczego nie liczy.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Bramka = {}

local DZWIEK = "rbxassetid://135165335432475"
local BRAMKI = {
	"MyGym_EntryGate",
	"MyGym_ExitGate_L3",
	"MyGym_EntryGate_L1",
	"MyGym_ExitGate_L1",
	"MyGym_EntryGate_L2",
	"MyGym_ExitGate_L2",
}

type Skrzydlo = {
	kat: number,
	alpha: number,
	zawias: CFrame,
	os: Vector3?,
	czesci: { { part: BasePart, zamkniete: CFrame } },
}

type Brama = {
	nazwa: string,
	skrzydla: { [string]: Skrzydlo },
	pasy: { [number]: { string } },
	zajete: { [number]: boolean },
	powody: { [number]: { [string]: boolean } },
	generacja: { [number]: number },
	odtwarzacz: AudioPlayer?,
	gotowa: boolean,
}

local bramy: { [string]: Brama } = {}
local sledzenie = false

local function nowa(nazwa: string): Brama
	local brama = bramy[nazwa]
	if brama then
		return brama
	end
	brama = {
		nazwa = nazwa,
		skrzydla = {},
		pasy = {},
		zajete = {},
		powody = { [1] = {}, [2] = {} },
		generacja = {},
		odtwarzacz = nil,
		gotowa = false,
	}
	bramy[nazwa] = brama
	return brama
end

local function modelBramki(nazwa: string): Model?
	local model = workspace:FindFirstChild(nazwa)
	if model and model:IsA("Model") then
		return model
	end
	return nil
end

local function wygladBramki(model: Model): Instance?
	for _, dziecko in model:GetChildren() do
		if dziecko:IsA("Model") then
			return dziecko
		end
	end
	return nil
end

local function zapewnijSluchacza()
	local kamera = workspace.CurrentCamera
	if not kamera then
		return
	end
	if kamera:FindFirstChildWhichIsA("AudioListener") or SoundService:FindFirstChildWhichIsA("AudioListener", true) then
		return
	end

	local sluchacz = Instance.new("AudioListener")
	sluchacz.Name = "SluchaczBramki"
	sluchacz.Parent = kamera

	local wyjscie = SoundService:FindFirstChildWhichIsA("AudioDeviceOutput")
	if not wyjscie then
		wyjscie = Instance.new("AudioDeviceOutput")
		wyjscie.Name = "WyjscieBramki"
		wyjscie.Parent = SoundService
	end

	local przewod = Instance.new("Wire")
	przewod.SourceInstance = sluchacz
	przewod.TargetInstance = wyjscie
	przewod.TargetName = "Input"
	przewod.Parent = sluchacz
end

local function przygotujDzwiek(brama: Brama, root: BasePart)
	if brama.odtwarzacz then
		return
	end

	local stary = root:FindFirstChild("Pikniecie")
	if stary then
		stary:Destroy()
	end

	zapewnijSluchacza()

	local player = Instance.new("AudioPlayer")
	player.Name = "Pikniecie"
	player.Asset = DZWIEK
	player.Volume = 0.42
	player.PlaybackSpeed = 1
	player.Parent = root

	local korektor = Instance.new("AudioEqualizer")
	korektor.Name = "Lagodny"
	korektor.HighGain = -4
	korektor.MidGain = 0
	korektor.Parent = root

	local glosnik = Instance.new("AudioEmitter")
	glosnik.Name = "Glosnik"
	glosnik.DistanceAttenuationMode = Enum.DistanceAttenuationMode.InverseTapered
	glosnik.DistanceAttenuationBounds = NumberRange.new(10, 42)
	glosnik.Parent = root

	local doKorektora = Instance.new("Wire")
	doKorektora.SourceInstance = player
	doKorektora.TargetInstance = korektor
	doKorektora.TargetName = "Input"
	doKorektora.Parent = root

	local doGlosnika = Instance.new("Wire")
	doGlosnika.SourceInstance = korektor
	doGlosnika.TargetInstance = glosnik
	doGlosnika.Parent = root

	brama.odtwarzacz = player
end

local function przygotuj(nazwa: string): Model?
	local model = modelBramki(nazwa)
	if not model then
		return nil
	end
	local brama = nowa(nazwa)
	if brama.gotowa then
		return model
	end

	local zawiasy = model:FindFirstChild("Hinges")
	local wyglad = wygladBramki(model)
	if not (zawiasy and wyglad) then
		return model
	end

	for _, zawias in zawiasy:GetChildren() do
		if zawias:IsA("BasePart") then
			local nazwaSkrzydla = string.gsub(zawias.Name, "Hinge_", "")
			local kat = zawias:GetAttribute("OpenAngle")
			local os = zawias:GetAttribute("Axis")
			local czesci = {}
			for _, part in wyglad:GetChildren() do
				if part:IsA("BasePart") and string.find(part.Name, "_" .. nazwaSkrzydla .. "_", 1, true) then
					part.Anchored = true
					table.insert(czesci, { part = part, zamkniete = part.CFrame })
				end
			end
			brama.skrzydla[nazwaSkrzydla] = {
				kat = if type(kat) == "number" then kat else 90,
				alpha = 0,
				zawias = zawias.CFrame,
				os = if typeof(os) == "Vector3" and os.Magnitude > 0.1 then os.Unit else nil,
				czesci = czesci,
			}
		end
	end

	local root = model:FindFirstChild("Root")
	if root and root:IsA("BasePart") then
		przygotujDzwiek(brama, root)
	end

	local markery = model:FindFirstChild("NPC_Markers")
	if markery then
		for _, marker in markery:GetChildren() do
			if marker:IsA("BasePart") then
				marker.Transparency = 1
				marker.CanCollide = false
			end
		end
	end

	if brama.skrzydla.Gate1_A then
		brama.pasy[1] = { "Gate1_A", "Gate1_B" }
		brama.pasy[2] = { "Gate2_A", "Gate2_B" }
	elseif brama.skrzydla.Arm1 then
		brama.pasy[1] = { "Arm1" }
		if brama.skrzydla.Arm2 then
			brama.pasy[2] = { "Arm2" }
		end
	elseif brama.skrzydla.Tripod then
		brama.pasy[1] = { "Tripod" }
	end

	brama.gotowa = next(brama.pasy) ~= nil
	return model
end

local function ustaw(brama: Brama, nazwa: string, alpha: number)
	local skrzydlo = brama.skrzydla[nazwa]
	if not skrzydlo then
		return
	end
	local obrot
	if skrzydlo.os then
		local punkt = skrzydlo.zawias.Position
		obrot = CFrame.new(punkt) * CFrame.fromAxisAngle(skrzydlo.os, math.rad(skrzydlo.kat * alpha)) * CFrame.new(punkt):Inverse()
	else
		obrot = skrzydlo.zawias * CFrame.Angles(0, math.rad(skrzydlo.kat * alpha), 0) * skrzydlo.zawias:Inverse()
	end
	for _, item in skrzydlo.czesci do
		item.part.CFrame = obrot * item.zamkniete
	end
	skrzydlo.alpha = alpha
end

local function animuj(brama: Brama, numer: number, cel: number)
	local nazwy = brama.pasy[numer]
	if not nazwy then
		return
	end
	brama.generacja[numer] = (brama.generacja[numer] or 0) + 1
	local id = brama.generacja[numer]
	task.spawn(function()
		local starty = {}
		for _, nazwa in nazwy do
			local skrzydlo = brama.skrzydla[nazwa]
			if not skrzydlo then
				return
			end
			starty[nazwa] = skrzydlo.alpha
		end
		for i = 1, 12 do
			if brama.generacja[numer] ~= id then
				return
			end
			local t = i / 12
			for _, nazwa in nazwy do
				ustaw(brama, nazwa, starty[nazwa] + (cel - starty[nazwa]) * t)
			end
			task.wait(0.03)
		end
		if brama.generacja[numer] ~= id then
			return
		end
		for _, nazwa in nazwy do
			ustaw(brama, nazwa, cel)
		end
	end)
end

local function chceOtwarte(brama: Brama, numer: number): boolean
	for _, tak in brama.powody[numer] do
		if tak then
			return true
		end
	end
	return false
end

local function zagraj(brama: Brama)
	local player = brama.odtwarzacz
	if not player then
		return
	end
	player.TimePosition = 0
	player:Play()
end

local function ustawPowod(nazwaBramki: string, numer: number, powod: string, tak: boolean)
	przygotuj(nazwaBramki)
	local brama = bramy[nazwaBramki]
	if not brama then
		return
	end
	local bylo = chceOtwarte(brama, numer)
	brama.powody[numer][powod] = if tak then true else nil
	local jest = chceOtwarte(brama, numer)
	if jest and not bylo then
		zagraj(brama)
		animuj(brama, numer, 1)
	elseif bylo and not jest then
		animuj(brama, numer, 0)
	end
end

local function czekaj(nazwaBramki: string, numer: number, cel: number)
	local brama = bramy[nazwaBramki]
	if not brama then
		return
	end
	local nazwy = brama.pasy[numer]
	local a = nazwy and nazwy[1]
	local start = os.clock()
	while os.clock() - start < 1.2 do
		local skrzydlo = a and brama.skrzydla[a]
		if skrzydlo and math.abs(skrzydlo.alpha - cel) < 0.02 then
			return
		end
		task.wait(0.03)
	end
end

function Bramka.marker(nazwa: string, nazwaBramki: string?): BasePart?
	local wybrana = nazwaBramki or BRAMKI[1]
	local model = przygotuj(wybrana)
	local markery = model and model:FindFirstChild("NPC_Markers")
	local marker = markery and markery:FindFirstChild(nazwa)
	if marker and marker:IsA("BasePart") then
		return marker
	end
	return nil
end

local function pasDla(nazwaBramki: string, pozycja: Vector3): number?
	local najlepszy = nil
	local najblizej = math.huge
	for numer = 1, 2 do
		local scan = Bramka.marker("Lane" .. numer .. "_Scan", nazwaBramki)
		local wyjscie = Bramka.marker("Lane" .. numer .. "_Exit", nazwaBramki)
		if scan and wyjscie then
			local wzdluz = wyjscie.Position - scan.Position
			wzdluz = Vector3.new(wzdluz.X, 0, wzdluz.Z)
			local dlugosc = wzdluz.Magnitude
			if dlugosc > 0.1 then
				local kierunek = wzdluz.Unit
				local odScan = Vector3.new(pozycja.X - scan.Position.X, 0, pozycja.Z - scan.Position.Z)
				local poOsi = odScan:Dot(kierunek)
				local bok = (odScan - kierunek * poOsi).Magnitude
				if bok < 2.3 and poOsi >= -4 and poOsi <= dlugosc + 3 then
					if bok < najblizej then
						najblizej = bok
						najlepszy = numer
					end
				end
			end
		end
	end
	return najlepszy
end

function Bramka.zajmij(nazwaBramki: string?): number?
	local wybrana = nazwaBramki or BRAMKI[1]
	przygotuj(wybrana)
	local brama = bramy[wybrana]
	if not brama then
		return nil
	end
	for numer = 1, 2 do
		if brama.pasy[numer] and not brama.zajete[numer] then
			brama.zajete[numer] = true
			return numer
		end
	end
	return nil
end

function Bramka.zwolnij(numer: number, nazwaBramki: string?)
	local brama = bramy[nazwaBramki or BRAMKI[1]]
	if brama then
		brama.zajete[numer] = nil
	end
end

function Bramka.otworz(numer: number, nazwaBramki: string?)
	local wybrana = nazwaBramki or BRAMKI[1]
	ustawPowod(wybrana, numer, "klient", true)
	czekaj(wybrana, numer, 1)
end

function Bramka.zamknij(numer: number, nazwaBramki: string?)
	local wybrana = nazwaBramki or BRAMKI[1]
	ustawPowod(wybrana, numer, "klient", false)
	local brama = bramy[wybrana]
	if brama and not chceOtwarte(brama, numer) then
		czekaj(wybrana, numer, 0)
	end
end

function Bramka.sledzGracza()
	if sledzenie then
		return
	end
	sledzenie = true
	task.spawn(function()
		for _, nazwaBramki in BRAMKI do
			workspace:WaitForChild(nazwaBramki, 8)
			przygotuj(nazwaBramki)
		end
		local gracz = Players.LocalPlayer
		local stan: { [string]: { aktualny: number?, puszczony: number } } = {}
		for _, nazwaBramki in BRAMKI do
			stan[nazwaBramki] = { aktualny = nil, puszczony = 0 }
		end
		RunService.Heartbeat:Connect(function()
			local postac = gracz.Character
			local root = postac and postac:FindFirstChild("HumanoidRootPart")
			for _, nazwaBramki in BRAMKI do
				local wpis = stan[nazwaBramki]
				local pas = nil
				if root and root:IsA("BasePart") then
					pas = pasDla(nazwaBramki, root.Position)
				end
				if pas ~= wpis.aktualny then
					if wpis.aktualny and not pas then
						local stary = wpis.aktualny
						wpis.aktualny = nil
						wpis.puszczony += 1
						local token = wpis.puszczony
						task.delay(0.4, function()
							if token == wpis.puszczony and wpis.aktualny == nil then
								ustawPowod(nazwaBramki, stary, "gracz", false)
							end
						end)
					else
						if wpis.aktualny and pas and wpis.aktualny ~= pas then
							ustawPowod(nazwaBramki, wpis.aktualny, "gracz", false)
						end
						wpis.aktualny = pas
						wpis.puszczony += 1
						if pas then
							ustawPowod(nazwaBramki, pas, "gracz", true)
						end
					end
				end
			end
		end)
	end)
end

return Bramka
