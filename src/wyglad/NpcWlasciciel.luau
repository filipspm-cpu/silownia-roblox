-- NPC właściciela. Bierze wygląd i animację z konta Bartss23.
local InsertService = game:GetService("InsertService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local USER_ID = 1081614611
local NAZWA = "Bartss23"
local MODEL = "NPC_Bartss23"
local IDLE_ZAPAS = "rbxassetid://507766388"
local IDLE_WLASCICIEL = "rbxassetid://10921315373"

local NpcWlasciciel = {}

local function idleId(opis: HumanoidDescription?): string
	if not opis or opis.IdleAnimation <= 0 then
		return IDLE_ZAPAS
	end

	local ok, paczka = pcall(function()
		return InsertService:LoadAsset(opis.IdleAnimation)
	end)
	if ok and paczka then
		local klip = paczka:FindFirstChild("Animation1", true)
		local id = if klip and klip:IsA("Animation") then klip.AnimationId else nil
		paczka:Destroy()
		if id and id ~= "" then
			return id
		end
	end

	if opis.IdleAnimation == 1113742618 then
		return IDLE_WLASCICIEL
	end
	return "rbxassetid://" .. tostring(opis.IdleAnimation)
end

local function grajIdle(humanoid: Humanoid, id: string)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end
	for _, track in animator:GetPlayingAnimationTracks() do
		track:Stop(0)
	end
	local animacja = Instance.new("Animation")
	animacja.AnimationId = id
	local ok, track = pcall(function()
		return animator:LoadAnimation(animacja)
	end)
	if ok and track then
		track.Looped = true
		track:Play()
	end
end

function NpcWlasciciel.pokaz()
	local opis = Players:GetHumanoidDescriptionFromUserIdAsync(USER_ID)
	local model = Workspace:FindFirstChild(MODEL)
	if not model then
		model = Players:CreateHumanoidModelFromDescriptionAsync(opis, Enum.HumanoidRigType.R15)
		model.Name = MODEL
		model.Parent = Workspace
		model:PivotTo(CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(180), 0))
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	if humanoid then
		humanoid.DisplayName = NAZWA
		humanoid.WalkSpeed = 0
		humanoid.JumpPower = 0
	end
	if root and root:IsA("BasePart") then
		root.Anchored = true
	end
	if humanoid then
		grajIdle(humanoid, idleId(opis))
	end
end

return NpcWlasciciel
