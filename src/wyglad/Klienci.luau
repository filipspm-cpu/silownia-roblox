-- Pokaz klientów przy bramkach i hydrancie. Wygląd i ruch na ekranie, bez wpływu na pieniądze.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Bramka = require(script.Parent:WaitForChild("Bramka"))
local Ekwipunek = require(script.Parent:WaitForChild("Ekwipunek"))
local Hydrant = require(script.Parent:WaitForChild("Hydrant"))

local Klienci = {}

local CHOD = "rbxassetid://507777826"
local STOJ = "rbxassetid://507766388"
local ILU_ZNAJOMYCH = 12
local PARY = {
	{ "MyGym_EntryGate", "MyGym_ExitGate_L3" },
	{ "MyGym_EntryGate_L1", "MyGym_ExitGate_L1" },
	{ "MyGym_EntryGate_L2", "MyGym_ExitGate_L2" },
}

local znajomi: { Model } = {}

local function graj(humanoid: Humanoid, id: string)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	for _, track in animator:GetPlayingAnimationTracks() do
		track:Stop(0.2)
	end
	local animacja = Instance.new("Animation")
	animacja.AnimationId = id
	local ok, track = pcall(function()
		return animator:LoadAnimation(animacja)
	end)
	if ok and track then
		track.Looped = true
		track:Play(0.2)
	end
end

local function plasko(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Idzie prosto do punktu. Kończy, gdy jest blisko albo gdy go minie, więc nigdy nie stoi i nie czeka.
local function dojdz(humanoid: Humanoid, root: BasePart, punkt: Vector3, blisko: number)
	humanoid.AutoRotate = true
	local poczatek = plasko(punkt - root.Position)
	if poczatek.Magnitude < blisko then
		return
	end
	local kierunek = poczatek.Unit
	local najblizej = poczatek.Magnitude
	local postep = os.clock()
	while root.Parent do
		local reszta = plasko(punkt - root.Position)
		if reszta.Magnitude < blisko or (reszta:Dot(kierunek) <= 0 and reszta.Magnitude < 1.5) then
			return
		end
		if reszta.Magnitude < najblizej - 0.1 then
			najblizej = reszta.Magnitude
			postep = os.clock()
		elseif os.clock() - postep > 1.5 then
			-- Coś go zatrzymało: przestaw go do celu zamiast blokować kolejkę.
			root.CFrame = CFrame.lookAt(Vector3.zero, kierunek) + Vector3.new(punkt.X, root.Position.Y, punkt.Z)
			return
		end
		humanoid:Move(reszta.Unit)
		task.wait()
	end
end

local function stan(humanoid: Humanoid, root: BasePart, kierunek: Vector3)
	humanoid:Move(Vector3.zero)
	graj(humanoid, STOJ)
	humanoid.AutoRotate = false
	local start = root.CFrame.Rotation
	local cel = CFrame.lookAt(Vector3.zero, plasko(kierunek))
	local t0 = os.clock()
	while root.Parent do
		local a = math.clamp((os.clock() - t0) / 0.3, 0, 1)
		root.CFrame = start:Lerp(cel, a) + root.Position
		root.AssemblyAngularVelocity = Vector3.zero
		if a >= 1 then
			break
		end
		task.wait()
	end
end

-- Podejście do tabletu, skan kodu QR i przejście przez otwartą bramkę.
local function przejdz(model: Model, humanoid: Humanoid, root: BasePart, brama: string, pas: number): boolean
	local scan = Bramka.marker("Lane" .. pas .. "_Scan", brama)
	local przez = Bramka.marker("Lane" .. pas .. "_Through", brama)
	local wyjscie = Bramka.marker("Lane" .. pas .. "_Exit", brama)
	if not (scan and przez and wyjscie) then
		return false
	end
	local wPrzod = plasko(wyjscie.Position - scan.Position).Unit

	graj(humanoid, CHOD)
	if string.find(brama, "ExitGate", 1, true) then
		local odScan = plasko(root.Position - scan.Position)
		if odScan:Dot(wPrzod) > 1 then
			local bok = Vector3.new(-wPrzod.Z, 0, wPrzod.X)
			dojdz(humanoid, root, scan.Position - wPrzod * 4 + bok * 8, 1)
		end
	end
	local tablet = Bramka.tablet(pas, brama)
	if tablet then
		local przod = plasko(tablet.CFrame.LookVector).Unit
		local prawo = (-przod):Cross(Vector3.yAxis)
		dojdz(humanoid, root, scan.Position - wPrzod * 5, 1)
		dojdz(humanoid, root, scan.Position - wPrzod * 1.5, 0.8)
		dojdz(humanoid, root, tablet.Position + przod * 1.85 - prawo * 0.7, 0.3)
		stan(humanoid, root, -przod)
		Ekwipunek.skanuj(model, tablet, function()
			task.spawn(Bramka.otworz, pas, brama)
		end)
	else
		dojdz(humanoid, root, scan.Position, 1)
		stan(humanoid, root, wPrzod)
		Bramka.otworz(pas, brama)
	end

	graj(humanoid, CHOD)
	-- Najpierw na środek przejścia, potem prosto przez bramkę.
	dojdz(humanoid, root, przez.Position - wPrzod * 2, 0.35)
	dojdz(humanoid, root, przez.Position - wPrzod, 0.35)
	Bramka.obroc(pas, brama)
	dojdz(humanoid, root, przez.Position + wPrzod * 1.5, 0.35)
	dojdz(humanoid, root, wyjscie.Position, 1)
	task.spawn(function()
		task.wait(0.6)
		Bramka.zamknij(pas, brama)
		Bramka.zwolnij(pas, brama)
	end)
	dojdz(humanoid, root, wyjscie.Position + wPrzod * 8, 1)
	return true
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

-- Pobiera wygląd znajomych gracza z Robloxa. Widzi ich tylko ten gracz.
local function wczytajZnajomych()
	local ok, strony = pcall(function()
		return Players:GetFriendsAsync(Players.LocalPlayer.UserId)
	end)
	if not ok then
		return
	end
	local lista = strony:GetCurrentPage()
	Random.new():Shuffle(lista)
	for i = 1, math.min(#lista, ILU_ZNAJOMYCH) do
		local udane, model = pcall(function()
			local opis = Players:GetHumanoidDescriptionFromUserIdAsync(lista[i].Id)
			return Players:CreateHumanoidModelFromDescriptionAsync(opis, Enum.HumanoidRigType.R15)
		end)
		if udane and model then
			model:SetAttribute("Znajomy", lista[i].DisplayName)
			table.insert(znajomi, model)
		end
	end
end

local function wybierz(numer: number): Model?
	if numer % 2 == 0 and #znajomi > 0 then
		return znajomi[(numer // 2 - 1) % #znajomi + 1]
	end
	local lista = wzory()
	if #lista == 0 then
		return znajomi[1]
	end
	return lista[(numer - 1) % #lista + 1]
end

local function przeprowadz(numer: number, bramaWejscia: string, bramaWyjscia: string)
	local wzor = wybierz(numer)
	local pas = wzor and Bramka.zajmij(bramaWejscia)
	if not (wzor and pas) then
		return
	end
	local scan = Bramka.marker("Lane" .. pas .. "_Scan", bramaWejscia)
	local wyjscie = Bramka.marker("Lane" .. pas .. "_Exit", bramaWejscia)
	local model = wzor:Clone()
	model.Name = "Klient_" .. numer
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if not (scan and wyjscie and humanoid and root and root:IsA("BasePart")) then
		model:Destroy()
		Bramka.zwolnij(pas, bramaWejscia)
		return
	end

	humanoid.WalkSpeed = 8
	humanoid.JumpPower = 0
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	local imie = model:GetAttribute("Znajomy")
	if type(imie) == "string" then
		humanoid.DisplayName = imie
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		humanoid.NameDisplayDistance = 45
	else
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = false
			part.CollisionGroup = "Klienci"
		end
	end

	local folder = workspace:FindFirstChild("KlienciWyglad")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "KlienciWyglad"
		folder.Parent = workspace
	end
	local wPrzod = plasko(wyjscie.Position - scan.Position).Unit
	local start = scan.Position - wPrzod * 12 + Vector3.new(0, 3, 0)
	model:PivotTo(CFrame.lookAt(start, start + wPrzod))
	model.Parent = folder
	Ekwipunek.ubierz(model)

	if not przejdz(model, humanoid, root, bramaWejscia, pas) then
		Bramka.zwolnij(pas, bramaWejscia)
		model:Destroy()
		return
	end

	-- Hydrant stoi przy bramkach poziomu 3.
	if bramaWejscia == "MyGym_EntryGate" and Hydrant.zajmij(true) then
		local ok, err = pcall(function()
			local miejsce, patrzy = Hydrant.miejsce()
			if miejsce and patrzy then
				graj(humanoid, CHOD)
				dojdz(humanoid, root, miejsce - patrzy * 3, 1)
				dojdz(humanoid, root, miejsce, 0.3)
				stan(humanoid, root, patrzy)
				Hydrant.skanuj(model)
				Hydrant.napij(model)
				graj(humanoid, CHOD)
				dojdz(humanoid, root, miejsce - patrzy * 3, 1)
			end
		end)
		Hydrant.zwolnij()
		if not ok then
			warn(err)
		end
	end

	graj(humanoid, STOJ)
	humanoid:Move(Vector3.zero)
	local pasWyjscia = nil
	local czekanie = os.clock()
	while model.Parent and os.clock() - czekanie < 15 do
		pasWyjscia = Bramka.zajmij(bramaWyjscia)
		if pasWyjscia then
			break
		end
		task.wait(0.3)
	end
	if pasWyjscia and not przejdz(model, humanoid, root, bramaWyjscia, pasWyjscia) then
		Bramka.zwolnij(pasWyjscia, bramaWyjscia)
	end
	model:Destroy()
end

function Klienci.start()
	task.spawn(wczytajZnajomych)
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
