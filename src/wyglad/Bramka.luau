-- Otwiera skrzydła bramki z mapy i gra krótki dźwięk udanej płatności. Niczego nie liczy.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Bramka = {}

local DZWIEK = "rbxassetid://135165335432475"

type Skrzydlo = {
	kat: number,
	alpha: number,
	zawias: CFrame,
	czesci: { { part: BasePart, zamkniete: CFrame } },
}

local skrzydla: { [string]: Skrzydlo } = {}
local zajete: { [number]: boolean } = {}
local powody: { [number]: { [string]: boolean } } = { [1] = {}, [2] = {} }
local generacja: { [number]: number } = {}
local odtwarzacz: AudioPlayer? = nil
local sledzenie = false

local function bramka(): Model?
	local model = workspace:FindFirstChild("MyGym_EntryGate")
	if model and model:IsA("Model") then
		return model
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

local function przygotujDzwiek(root: BasePart)
	if odtwarzacz then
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

	odtwarzacz = player
end

local function przygotuj()
	local model = bramka()
	if not model then
		return nil
	end

	local zawiasy = model:FindFirstChild("Hinges")
	local wyglad = model:FindFirstChild("EntryGate")
	if not (zawiasy and wyglad) then
		return model
	end

	if next(skrzydla) == nil then
		for _, zawias in zawiasy:GetChildren() do
			if zawias:IsA("BasePart") then
				local nazwa = string.gsub(zawias.Name, "Hinge_", "")
				local kat = zawias:GetAttribute("OpenAngle")
				local czesci = {}
				for _, part in wyglad:GetChildren() do
					if part:IsA("BasePart") and string.find(part.Name, "EntryGate_" .. nazwa .. "_", 1, true) == 1 then
						part.Anchored = true
						table.insert(czesci, { part = part, zamkniete = part.CFrame })
					end
				end
				skrzydla[nazwa] = {
					kat = if type(kat) == "number" then kat else 90,
					alpha = 0,
					zawias = zawias.CFrame,
					czesci = czesci,
				}
			end
		end
	end

	local root = model:FindFirstChild("Root")
	if root and root:IsA("BasePart") then
		przygotujDzwiek(root)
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

	return model
end

local function ustaw(nazwa: string, alpha: number)
	local skrzydlo = skrzydla[nazwa]
	if not skrzydlo then
		return
	end
	local obrot = skrzydlo.zawias * CFrame.Angles(0, math.rad(skrzydlo.kat * alpha), 0) * skrzydlo.zawias:Inverse()
	for _, item in skrzydlo.czesci do
		item.part.CFrame = obrot * item.zamkniete
	end
	skrzydlo.alpha = alpha
end

local function nazwy(numer: number): (string, string)
	if numer == 1 then
		return "Gate1_A", "Gate1_B"
	end
	return "Gate2_A", "Gate2_B"
end

local function animuj(numer: number, cel: number)
	generacja[numer] = (generacja[numer] or 0) + 1
	local id = generacja[numer]
	local a, b = nazwy(numer)
	task.spawn(function()
		local lewe = skrzydla[a]
		local prawe = skrzydla[b]
		if not (lewe and prawe) then
			return
		end
		local startA = lewe.alpha
		local startB = prawe.alpha
		for i = 1, 12 do
			if generacja[numer] ~= id then
				return
			end
			local t = i / 12
			ustaw(a, startA + (cel - startA) * t)
			ustaw(b, startB + (cel - startB) * t)
			task.wait(0.03)
		end
		if generacja[numer] ~= id then
			return
		end
		ustaw(a, cel)
		ustaw(b, cel)
	end)
end

local function chceOtwarte(numer: number): boolean
	for _, tak in powody[numer] do
		if tak then
			return true
		end
	end
	return false
end

local function zagraj()
	local player = odtwarzacz
	if not player then
		return
	end
	player.TimePosition = 0
	player:Play()
end

local function ustawPowod(numer: number, powod: string, tak: boolean)
	przygotuj()
	local bylo = chceOtwarte(numer)
	powody[numer][powod] = if tak then true else nil
	local jest = chceOtwarte(numer)
	if jest and not bylo then
		zagraj()
		animuj(numer, 1)
	elseif bylo and not jest then
		animuj(numer, 0)
	end
end

local function czekaj(numer: number, cel: number)
	local a = nazwy(numer)
	local start = os.clock()
	while os.clock() - start < 1.2 do
		local skrzydlo = skrzydla[a]
		if skrzydlo and math.abs(skrzydlo.alpha - cel) < 0.02 then
			return
		end
		task.wait(0.03)
	end
end

local function pasDla(pozycja: Vector3): number?
	local najlepszy = nil
	local najblizej = math.huge
	for numer = 1, 2 do
		local scan = Bramka.marker("Lane" .. numer .. "_Scan")
		local wyjscie = Bramka.marker("Lane" .. numer .. "_Exit")
		if scan and wyjscie then
			local srodekZ = (scan.Position.Z + wyjscie.Position.Z) / 2
			local odlegloscZ = math.abs(pozycja.Z - srodekZ)
			local minX = math.min(scan.Position.X, wyjscie.Position.X) - 4
			local maxX = math.max(scan.Position.X, wyjscie.Position.X) + 3
			if odlegloscZ < 2.5 and pozycja.X >= minX and pozycja.X <= maxX then
				if odlegloscZ < najblizej then
					najblizej = odlegloscZ
					najlepszy = numer
				end
			end
		end
	end
	return najlepszy
end

function Bramka.marker(nazwa: string): BasePart?
	local model = przygotuj()
	local markery = model and model:FindFirstChild("NPC_Markers")
	local marker = markery and markery:FindFirstChild(nazwa)
	if marker and marker:IsA("BasePart") then
		return marker
	end
	return nil
end

function Bramka.zajmij(): number?
	przygotuj()
	for numer = 1, 2 do
		if not zajete[numer] then
			zajete[numer] = true
			return numer
		end
	end
	return nil
end

function Bramka.zwolnij(numer: number)
	zajete[numer] = nil
end

function Bramka.otworz(numer: number)
	ustawPowod(numer, "klient", true)
	czekaj(numer, 1)
end

function Bramka.zamknij(numer: number)
	ustawPowod(numer, "klient", false)
	if not chceOtwarte(numer) then
		czekaj(numer, 0)
	end
end

function Bramka.sledzGracza()
	if sledzenie then
		return
	end
	sledzenie = true
	task.spawn(function()
		workspace:WaitForChild("MyGym_EntryGate", 8)
		przygotuj()
		local gracz = Players.LocalPlayer
		local aktualny: number? = nil
		local puszczony = 0
		RunService.Heartbeat:Connect(function()
			local postac = gracz.Character
			local root = postac and postac:FindFirstChild("HumanoidRootPart")
			local pas = nil
			if root and root:IsA("BasePart") then
				pas = pasDla(root.Position)
			end
			if pas == aktualny then
				return
			end
			if aktualny and not pas then
				local stary = aktualny
				aktualny = nil
				puszczony += 1
				local token = puszczony
				task.delay(0.4, function()
					if token == puszczony and aktualny == nil then
						ustawPowod(stary, "gracz", false)
					end
				end)
				return
			end
			if aktualny and pas and aktualny ~= pas then
				ustawPowod(aktualny, "gracz", false)
			end
			aktualny = pas
			puszczony += 1
			if pas then
				ustawPowod(pas, "gracz", true)
			end
		end)
	end)
end

return Bramka
