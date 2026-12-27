-- Pokaz klientów przy bramce. Wygląd i ruch na ekranie, bez wpływu na pieniądze.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bramka = require(script.Parent:WaitForChild("Bramka"))
local Ekwipunek = require(script.Parent:WaitForChild("Ekwipunek"))

local Klienci = {}

local CHOD = "rbxassetid://507777826"
local STOJ = "rbxassetid://507766388"
local PARY = {
	{ "MyGym_EntryGate", "MyGym_ExitGate_L3" },
	{ "MyGym_EntryGate_L1", "MyGym_ExitGate_L1" },
	{ "MyGym_EntryGate_L2", "MyGym_ExitGate_L2" },
}

local function graj(humanoid: Humanoid, id: string, petla: boolean): AnimationTrack?
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	for _, track in animator:GetPlayingAnimationTracks() do
		track:Stop(0.15)
	end
	local animacja = Instance.new("Animation")
	animacja.AnimationId = id
	local ok, track = pcall(function()
		return animator:LoadAnimation(animacja)
	end)
	if ok and track then
		track.Looped = petla
		track:Play()
		return track
	end
	return nil
end

local function dojdz(humanoid: Humanoid, punkt: Vector3): boolean
	humanoid:MoveTo(punkt)
	local doszedl = false
	local polaczenie = humanoid.MoveToFinished:Connect(function(ok)
		doszedl = ok
	end)
	local start = os.clock()
	while humanoid.Parent and os.clock() - start < 12 do
		if doszedl then
			break
		end
		local root = humanoid.Parent:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and (root.Position - punkt).Magnitude < 2.2 then
			doszedl = true
			break
		end
		task.wait(0.1)
	end
	polaczenie:Disconnect()
	return doszedl
end

local function wzory(): { Model }
	local folder = ReplicatedStorage:FindFirstChild("Ludzie")
	local lista = {}
	if folder then
		for _, dziecko in folder:GetChildren() do
			if dziecko:IsA("Model") and dziecko:FindFirstChildOfClass("Humanoid") then
				table.insert(lista, dziecko)
			end
		end
	end
	return lista
end

local function przeprowadz(numerKolejny: number, bramaWejscia: string, bramaWyjscia: string)
	local lista = wzory()
	if #lista == 0 then
		return
	end
	local pas = Bramka.zajmij(bramaWejscia)
	if not pas then
		return
	end

	local scan = Bramka.marker("Lane" .. pas .. "_Scan", bramaWejscia)
	local przez = Bramka.marker("Lane" .. pas .. "_Through", bramaWejscia)
	local wyjscie = Bramka.marker("Lane" .. pas .. "_Exit", bramaWejscia)
	if not (scan and przez and wyjscie) then
		Bramka.zwolnij(pas, bramaWejscia)
		return
	end

	local wzor = lista[(numerKolejny - 1) % #lista + 1]
	local model = wzor:Clone()
	model.Name = "Klient_" .. numerKolejny
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not (humanoid and root and root:IsA("BasePart")) then
		model:Destroy()
		Bramka.zwolnij(pas, bramaWejscia)
		return
	end

	humanoid.WalkSpeed = 8
	humanoid.JumpPower = 0
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
		end
	end
	root.Anchored = false

	local folder = workspace:FindFirstChild("KlienciWyglad")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "KlienciWyglad"
		folder.Parent = workspace
	end
	model.Parent = folder

	local kierunek = (scan.Position - wyjscie.Position)
	kierunek = Vector3.new(kierunek.X, 0, kierunek.Z)
	if kierunek.Magnitude < 0.1 then
		kierunek = Vector3.new(-1, 0, 0)
	else
		kierunek = kierunek.Unit
	end
	local start = scan.Position + kierunek * 12 + Vector3.new(0, 3, 0)
	model:PivotTo(CFrame.lookAt(start, start - kierunek))
	Ekwipunek.ubierz(model)

	graj(humanoid, CHOD, true)
	dojdz(humanoid, scan.Position + Vector3.new(0, 3, 0))

	graj(humanoid, STOJ, true)
	local czytnik = Bramka.marker("Reader_" .. pas, bramaWejscia)
	if czytnik then
		local odCzytnika = scan.Position - czytnik.Position
		odCzytnika = Vector3.new(odCzytnika.X, 0, odCzytnika.Z)
		if odCzytnika.Magnitude < 0.1 then
			odCzytnika = Vector3.new(-1, 0, 0)
		end
		local podejscie = czytnik.Position + odCzytnika.Unit * 1.65
		graj(humanoid, CHOD, true)
		dojdz(humanoid, podejscie + Vector3.new(0, 3, 0))
		graj(humanoid, STOJ, true)
		local patrzy = Vector3.new(czytnik.Position.X, root.Position.Y, czytnik.Position.Z)
		model:PivotTo(CFrame.lookAt(root.Position, patrzy))
		Ekwipunek.przyloz(model, czytnik.Position)
	else
		model:PivotTo(CFrame.lookAt(root.Position, root.Position - kierunek))
		Ekwipunek.pokazTelefon(model, true)
		task.wait(1.1)
	end

	Bramka.otworz(pas, bramaWejscia)
	Ekwipunek.pokazTelefon(model, false)
	graj(humanoid, CHOD, true)
	dojdz(humanoid, przez.Position + Vector3.new(0, 3, 0))
	dojdz(humanoid, wyjscie.Position + Vector3.new(0, 3, 0))
	dojdz(humanoid, wyjscie.Position - kierunek * 8 + Vector3.new(0, 3, 0))

	Bramka.zamknij(pas, bramaWejscia)
	Bramka.zwolnij(pas, bramaWejscia)

	local pasWyjscia = nil
	local czekanie = os.clock()
	while model.Parent and os.clock() - czekanie < 8 do
		pasWyjscia = Bramka.zajmij(bramaWyjscia)
		if pasWyjscia then
			break
		end
		task.wait(0.3)
	end
	if not pasWyjscia then
		model:Destroy()
		return
	end

	local scanW = Bramka.marker("Lane" .. pasWyjscia .. "_Scan", bramaWyjscia)
	local przezW = Bramka.marker("Lane" .. pasWyjscia .. "_Through", bramaWyjscia)
	local wyjscieW = Bramka.marker("Lane" .. pasWyjscia .. "_Exit", bramaWyjscia)
	if not (scanW and przezW and wyjscieW) then
		Bramka.zwolnij(pasWyjscia, bramaWyjscia)
		model:Destroy()
		return
	end

	local kierunekW = scanW.Position - wyjscieW.Position
	kierunekW = Vector3.new(kierunekW.X, 0, kierunekW.Z)
	if kierunekW.Magnitude < 0.1 then
		kierunekW = Vector3.new(1, 0, 0)
	else
		kierunekW = kierunekW.Unit
	end

	graj(humanoid, CHOD, true)
	dojdz(humanoid, scanW.Position + Vector3.new(0, 3, 0))
	graj(humanoid, STOJ, true)

	local czytnikW = Bramka.marker("Reader_" .. pasWyjscia, bramaWyjscia)
	if czytnikW then
		local odCzytnika = scanW.Position - czytnikW.Position
		odCzytnika = Vector3.new(odCzytnika.X, 0, odCzytnika.Z)
		if odCzytnika.Magnitude < 0.1 then
			odCzytnika = kierunekW
		end
		local podejscie = czytnikW.Position + odCzytnika.Unit * 1.65
		graj(humanoid, CHOD, true)
		dojdz(humanoid, podejscie + Vector3.new(0, 3, 0))
		graj(humanoid, STOJ, true)
		local patrzy = Vector3.new(czytnikW.Position.X, root.Position.Y, czytnikW.Position.Z)
		model:PivotTo(CFrame.lookAt(root.Position, patrzy))
		Ekwipunek.przyloz(model, czytnikW.Position)
	else
		Ekwipunek.pokazTelefon(model, true)
		task.wait(1.1)
	end

	Bramka.otworz(pasWyjscia, bramaWyjscia)
	Ekwipunek.pokazTelefon(model, false)
	graj(humanoid, CHOD, true)
	dojdz(humanoid, przezW.Position + Vector3.new(0, 3, 0))
	dojdz(humanoid, wyjscieW.Position + Vector3.new(0, 3, 0))
	dojdz(humanoid, wyjscieW.Position - kierunekW * 8 + Vector3.new(0, 3, 0))

	Bramka.zamknij(pasWyjscia, bramaWyjscia)
	Bramka.zwolnij(pasWyjscia, bramaWyjscia)
	model:Destroy()
end

function Klienci.start()
	task.spawn(function()
		local folder = ReplicatedStorage:WaitForChild("Ludzie", 8)
		local wszystkie = folder ~= nil
		for _, para in PARY do
			if not (workspace:WaitForChild(para[1], 8) and workspace:WaitForChild(para[2], 8)) then
				wszystkie = false
			end
		end
		if not wszystkie then
			warn("Brak modeli ludzi albo bramki, klienci się nie pojawią.")
			return
		end
		local numer = 0
		while true do
			numer += 1
			local para = PARY[(numer - 1) % #PARY + 1]
			task.spawn(przeprowadz, numer, para[1], para[2])
			task.wait(7)
		end
	end)
end

return Klienci
