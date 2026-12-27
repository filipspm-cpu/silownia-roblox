-- Natalka, dziewczyna w stylu anime. Model NPC_Anime stoi w grze w Studio, tu jest jej ruch i menu rozmowy.
-- Wszystko jest tylko na niby u gracza: nie rusza pieniędzy ani stanu gry.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local MODEL = "NPC_Anime"
local IMIE = "Natalka"
local CO_ILE_MACHA = NumberRange.new(8, 15) -- sekundy
local ZASIEG = 16 -- dalej menu samo się zamyka
local TLO, KARTA = Color3.fromRGB(14, 20, 36), Color3.fromRGB(30, 40, 64)
local ROZ, BIALY = Color3.fromRGB(240, 120, 170), Color3.fromRGB(242, 244, 247)

local RUCHY = {
	stanie = "rbxassetid://941003647",
	machanie = "rbxassetid://507770239",
	smiech = "rbxassetid://507770818",
	doping = "rbxassetid://507770677",
	taniec1 = "rbxassetid://507771019",
	taniec2 = "rbxassetid://507776043",
	taniec3 = "rbxassetid://507777268",
}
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

local STAL, CIEMNY = Color3.fromRGB(176, 180, 188), Color3.fromRGB(88, 92, 102)

local function staw(model: Instance, nazwa: string, zlacze: string): any
	local c = model:FindFirstChild(nazwa)
	local j = c and c:FindFirstChild(zlacze)
	return if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then j else nil
end

-- Ręce z przodu, nadgarstki razem, jak przy zwykłym aresztowaniu.
local POZA_KAJDANKI = {
	{ "LeftUpperArm", "LeftShoulder", CFrame.Angles(math.rad(-90), math.rad(120), math.rad(80)) },
	{ "RightUpperArm", "RightShoulder", CFrame.Angles(math.rad(-90), math.rad(-120), math.rad(-80)) },
	{ "LeftLowerArm", "LeftElbow", CFrame.Angles(math.rad(-90), 0, math.rad(20)) },
	{ "RightLowerArm", "RightElbow", CFrame.Angles(math.rad(-90), 0, math.rad(-20)) },
}

local function obracz(reka: BasePart, rodzic: Instance): Attachment
	local p = Instance.new("Part")
	p.Name = "Obracz"
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(0.12, 0.38, 0.38)
	p.Color = STAL
	p.Material = Enum.Material.Metal
	p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
	p.CFrame = reka.CFrame * CFrame.new(0, -0.12, 0) * CFrame.Angles(0, 0, math.rad(90))
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = reka, p
	w.Parent = p
	p.Parent = rodzic
	local a = Instance.new("Attachment")
	a.Name = "Lancuch"
	a.Parent = p
	return a
end

local function zalozKajdanki(model: Instance): (Model, RBXScriptConnection)
	local lewa = model:FindFirstChild("LeftHand") :: BasePart
	local prawa = model:FindFirstChild("RightHand") :: BasePart
	local zbior = Instance.new("Model")
	zbior.Name = "Kajdanki"
	local a0, a1 = obracz(lewa, zbior), obracz(prawa, zbior)
	local lancuch = Instance.new("Beam")
	lancuch.Attachment0, lancuch.Attachment1 = a0, a1
	lancuch.Color = ColorSequence.new(CIEMNY)
	lancuch.Width0, lancuch.Width1 = 0.07, 0.07
	lancuch.FaceCamera = true
	lancuch.LightEmission = 0
	lancuch.Parent = zbior
	local zamek = Instance.new("Part")
	zamek.Name = "Zamek"
	zamek.Size = Vector3.new(0.18, 0.22, 0.14)
	zamek.Color = CIEMNY
	zamek.Material = Enum.Material.Metal
	zamek.CanCollide, zamek.CanTouch, zamek.CanQuery, zamek.Massless = false, false, false, true
	zamek.CFrame = lewa.CFrame * CFrame.new(0, -0.12, 0.16)
	local wz = Instance.new("WeldConstraint")
	wz.Part0, wz.Part1 = lewa, zamek
	wz.Parent = zamek
	zamek.Parent = zbior
	zbior.Parent = model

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
	return zbior, poza
end

local function menu(model: Instance, root: BasePart, graj: (string, number?) -> (), stopRuch: () -> ())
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

	local numerMowy = 0
	local function powiedz(tekst: string)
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
				powiedz("I picked " .. ZNAKI[jej] .. " too! It's a tie!")
				graj("smiech")
			elseif wynik == 1 then
				powiedz("I picked " .. ZNAKI[jej] .. ". You win! So good!")
				graj("doping")
			else
				powiedz("I picked " .. ZNAKI[jej] .. ". I win! Hehe!")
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
				powiedz("Hi hi, " .. gracz.DisplayName .. "! Welcome to the gym!")
				if not zakuta then
					graj("machanie")
				end
			end },
			{ "Dance", function()
				if zakuta then
					powiedz("I can't dance in cuffs! Uncuff me first!")
					return
				end
				powiedz("Watch my moves!")
				graj("taniec" .. los:NextInteger(1, 3), 8)
			end },
			{ "Tell a joke", function()
				powiedz(losowy(ZARTY))
				if not zakuta then
					graj("smiech")
				end
			end },
			{ "Mini game", function()
				ustawGuziki(gra)
				powiedz(if zakuta then "I can try... but my hands are cuffed!" else "Rock, paper, scissors! Pick one!")
			end },
			{ "Smoothie", function()
				if zakuta then
					powiedz("I can't hold a cup like this!")
					return
				end
				powiedz("Strawberry! My favorite! Thank you!")
				graj("doping")
				koktajl(model)
			end },
			{ "Confetti", function()
				local glowa = model:FindFirstChild("Head")
				if glowa and glowa:IsA("BasePart") then
					konfetti(glowa)
				end
				powiedz("Yaaay! Party time!")
				if not zakuta then
					graj("doping")
				end
			end },
			{ "Cheer me on", function()
				powiedz(losowy(DOPING))
				if not zakuta then
					graj("doping")
				end
			end },
			{ "Gym tip", function()
				powiedz(losowy(PORADY))
				if not zakuta then
					graj("machanie")
				end
			end },
			{ if zakuta then "Uncuff" else "Cuff", function()
				if zakuta then
					odkuj()
					powiedz("Phew! Thanks. I'll wait for the officer next time!")
					graj("machanie")
				else
					zakuj()
					powiedz("Ohhhhhh nooo! I'm not a criminal! I'll wait for the officer...")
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
		powiedz(if zakuta then "I'm still cuffed... waiting for the officer!" else "Hiii! I'm " .. IMIE .. "! What do you want to do?")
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

function NpcAnime.start()
	task.spawn(function()
		local model = Workspace:WaitForChild(MODEL, 30)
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
			t.Looped = nazwa == "stanie" or string.sub(nazwa, 1, 6) == "taniec"
			t.Priority = if nazwa == "stanie" then Enum.AnimationPriority.Idle else Enum.AnimationPriority.Action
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
		menu(model, root, graj, stopRuch)

		while model.Parent do
			task.wait(los:NextNumber(CO_ILE_MACHA.Min, CO_ILE_MACHA.Max))
			if not model:FindFirstChild("Kajdanki") and not (teraz and teraz.IsPlaying) then
				graj("machanie")
			end
		end
	end)
end

return NpcAnime
