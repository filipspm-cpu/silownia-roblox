-- Przyciski przy obiektach (komputer, kubek, papier...). Tylko wygląd: co robi przycisk, ustala jego właściciel.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Podpowiedzi = {}

-- Tu najłatwiej zmienić wygląd.
local TLO = Color3.fromRGB(14, 20, 36)
local BIALY = Color3.fromRGB(242, 244, 247)
local JASNY = Color3.fromRGB(164, 178, 200)
local WYS = 64
local KOLOR_DOMYSLNY = Color3.fromRGB(46, 170, 104)
-- Kolor zależy od początku napisu na obiekcie.
local KOLORY = {
	{ "Computer", Color3.fromRGB(47, 111, 237) },
	{ "Tip jar", Color3.fromRGB(226, 160, 40) },
	{ "Toilet paper", Color3.fromRGB(32, 156, 168) },
	{ "Basketball", Color3.fromRGB(232, 112, 48) },
	{ "Natalka", Color3.fromRGB(240, 120, 170) },
}

local function kolorDla(prompt: ProximityPrompt): Color3
	for _, wpis in KOLORY do
		if string.sub(prompt.ObjectText, 1, #wpis[1]) == wpis[1] then
			return wpis[2]
		end
	end
	return KOLOR_DOMYSLNY
end

local function rog(rodzic: Instance, px: number)
	local r = Instance.new("UICorner")
	r.CornerRadius = UDim.new(0, px)
	r.Parent = rodzic
end

local function ruch(co: Instance, czas: number, cel: { [string]: any }, styl: Enum.EasingStyle?)
	TweenService:Create(co, TweenInfo.new(czas, styl or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), cel):Play()
end

local function napis(rodzic: Instance, px: number, kolor: Color3, czcionka: Enum.Font, y: number, wys: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = czcionka
	t.TextSize = px
	t.TextColor3 = kolor
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Position = UDim2.fromOffset(66, y)
	t.Size = UDim2.new(1, -78, 0, wys)
	t.Parent = rodzic
	return t
end

local function pokaz(prompt: ProximityPrompt, wejscie: Enum.ProximityPromptInputType, gdzie: Instance): () -> ()
	local kolor = kolorDla(prompt)
	local polaczenia: { RBXScriptConnection } = {}

	local b = Instance.new("BillboardGui")
	b.Name = "Podpowiedz"
	b.Adornee = prompt.Parent :: any
	b.AlwaysOnTop = true
	b.Active = true
	b.ResetOnSpawn = false

	local karta = Instance.new("TextButton")
	karta.Name = "Karta"
	karta.Text = ""
	karta.AutoButtonColor = false
	karta.AnchorPoint = Vector2.new(0.5, 0.5)
	karta.Position = UDim2.fromScale(0.5, 0.5)
	karta.BackgroundColor3 = TLO
	karta.BackgroundTransparency = 0.06
	karta.Parent = b
	rog(karta, 16)
	local linia = Instance.new("UIStroke")
	linia.Color = kolor
	linia.Thickness = 2
	linia.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	linia.Parent = karta
	local skala = Instance.new("UIScale")
	skala.Scale = 0.6
	skala.Parent = karta

	-- klawisz z ciemniejszym spodem, wciska się przy naciśnięciu
	local spod = Instance.new("Frame")
	spod.BackgroundColor3 = kolor:Lerp(Color3.new(), 0.45)
	spod.Position = UDim2.fromOffset(10, 12)
	spod.Size = UDim2.fromOffset(44, 42)
	spod.Parent = karta
	rog(spod, 11)
	local klawisz = Instance.new("TextLabel")
	klawisz.Name = "Klawisz"
	klawisz.BackgroundColor3 = kolor
	klawisz.Position = UDim2.fromOffset(10, 9)
	klawisz.Size = UDim2.fromOffset(44, 41)
	klawisz.Font = Enum.Font.GothamBold
	klawisz.TextColor3 = BIALY
	klawisz.TextSize = 22
	klawisz.Parent = karta
	rog(klawisz, 11)
	if wejscie == Enum.ProximityPromptInputType.Touch then
		klawisz.Text = "TAP"
		klawisz.TextSize = 15
	elseif wejscie == Enum.ProximityPromptInputType.Gamepad then
		klawisz.Text = ""
		local obraz = Instance.new("ImageLabel")
		obraz.BackgroundTransparency = 1
		obraz.AnchorPoint = Vector2.new(0.5, 0.5)
		obraz.Position = UDim2.fromScale(0.5, 0.5)
		obraz.Size = UDim2.fromOffset(30, 30)
		obraz.Image = UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode)
		obraz.Parent = klawisz
	else
		local znak = UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode)
		klawisz.Text = if znak ~= "" then string.upper(znak) else prompt.KeyboardKeyCode.Name
		klawisz.TextSize = if #klawisz.Text > 2 then 12 else 22
	end

	local akcja = napis(karta, 18, BIALY, Enum.Font.GothamBold, 11, 22)
	local obiekt = napis(karta, 13, JASNY, Enum.Font.GothamMedium, 34, 18)

	-- pasek przytrzymania
	local tor = Instance.new("Frame")
	tor.BackgroundColor3 = Color3.fromRGB(44, 56, 82)
	tor.BorderSizePixel = 0
	tor.Position = UDim2.new(0, 66, 1, -9)
	tor.Size = UDim2.new(1, -80, 0, 4)
	tor.Visible = prompt.HoldDuration > 0
	tor.Parent = karta
	rog(tor, 2)
	local postep = Instance.new("Frame")
	postep.BackgroundColor3 = kolor
	postep.BorderSizePixel = 0
	postep.Size = UDim2.fromScale(0, 1)
	postep.Parent = tor
	rog(postep, 2)

	local function odswiez()
		akcja.Text = prompt.ActionText
		obiekt.Text = prompt.ObjectText
		local bezOpisu = prompt.ObjectText == ""
		obiekt.Visible = not bezOpisu
		akcja.Position = UDim2.fromOffset(66, if bezOpisu then 20 else 11)
		local duzo = Vector2.new(1000, 100)
		local a = TextService:GetTextSize(akcja.Text, 18, Enum.Font.GothamBold, duzo).X
		local o = TextService:GetTextSize(obiekt.Text, 13, Enum.Font.GothamMedium, duzo).X
		local szer = math.max(150, math.ceil(math.max(a, o)) + 88)
		karta.Size = UDim2.fromOffset(szer, WYS)
		-- zapas dookoła, żeby ramka i powiększenie się nie ucinały
		local w, h = szer + 24, WYS + 20
		b.Size = UDim2.fromOffset(w, h)
		b.SizeOffset = Vector2.new(prompt.UIOffset.X / w, prompt.UIOffset.Y / h)
	end
	odswiez()
	for _, wlasnosc in { "ActionText", "ObjectText", "UIOffset" } do
		table.insert(polaczenia, prompt:GetPropertyChangedSignal(wlasnosc):Connect(odswiez))
	end

	local function wcisnij(tak: boolean)
		ruch(klawisz, 0.07, { Position = UDim2.fromOffset(10, if tak then 12 else 9) })
		ruch(skala, 0.1, { Scale = if tak then 0.96 else 1 })
	end
	table.insert(polaczenia, prompt.PromptButtonHoldBegan:Connect(function()
		wcisnij(true)
		ruch(postep, prompt.HoldDuration, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
	end))
	table.insert(polaczenia, prompt.PromptButtonHoldEnded:Connect(function()
		wcisnij(false)
		ruch(postep, 0.12, { Size = UDim2.fromScale(0, 1) })
	end))
	table.insert(polaczenia, prompt.Triggered:Connect(function()
		wcisnij(true)
		linia.Color = BIALY
		ruch(linia, 0.3, { Color = kolor })
	end))
	table.insert(polaczenia, prompt.TriggerEnded:Connect(function()
		wcisnij(false)
	end))

	-- dotyk i mysz
	if prompt.ClickablePrompt then
		local trzyma = false
		karta.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				trzyma = true
				prompt:InputHoldBegin()
			end
		end)
		karta.InputEnded:Connect(function(input)
			if trzyma and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
				trzyma = false
				prompt:InputHoldEnd()
			end
		end)
	end

	b.Parent = gdzie
	ruch(skala, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)

	return function()
		for _, p in polaczenia do
			p:Disconnect()
		end
		ruch(skala, 0.1, { Scale = 0 })
		task.delay(0.1, function()
			b:Destroy()
		end)
	end
end

function Podpowiedzi.start()
	local gdzie = Instance.new("ScreenGui")
	gdzie.Name = "Podpowiedzi"
	gdzie.ResetOnSpawn = false
	gdzie.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local schowaj: { [ProximityPrompt]: () -> () } = {}
	local function ukryj(prompt: ProximityPrompt)
		local f = schowaj[prompt]
		if f then
			schowaj[prompt] = nil
			f()
		end
	end
	ProximityPromptService.PromptShown:Connect(function(prompt, wejscie)
		if prompt.Style == Enum.ProximityPromptStyle.Custom then
			ukryj(prompt)
			schowaj[prompt] = pokaz(prompt, wejscie, gdzie)
		end
	end)
	ProximityPromptService.PromptHidden:Connect(ukryj)

	local function ustaw(d: Instance)
		if d:IsA("ProximityPrompt") then
			d.Style = Enum.ProximityPromptStyle.Custom
		end
	end
	workspace.DescendantAdded:Connect(ustaw)
	for _, d in workspace:GetDescendants() do
		ustaw(d)
	end
end

return Podpowiedzi
