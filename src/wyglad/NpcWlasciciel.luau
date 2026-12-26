-- NPC właściciela. Bierze wygląd z konta Bartss23 i stawia postać przy spawnie.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local USER_ID = 1081614611
local NAZWA = "Bartss23"
local MODEL = "NPC_Bartss23"
local IDLE = "rbxassetid://507766388"

local NpcWlasciciel = {}

function NpcWlasciciel.pokaz()
	if Workspace:FindFirstChild(MODEL) then
		return
	end

	local opis = Players:GetHumanoidDescriptionFromUserIdAsync(USER_ID)
	local model = Players:CreateHumanoidModelFromDescriptionAsync(opis, Enum.HumanoidRigType.R15)
	model.Name = MODEL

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

	model.Parent = Workspace
	model:PivotTo(CFrame.new(14, 3, 10) * CFrame.Angles(0, math.rad(-90), 0))

	if humanoid then
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then
			animator = Instance.new("Animator")
			animator.Parent = humanoid
		end
		local animacja = Instance.new("Animation")
		animacja.AnimationId = IDLE
		local ok, track = pcall(function()
			return animator:LoadAnimation(animacja)
		end)
		if ok and track then
			track.Looped = true
			track:Play()
		end
	end
end

return NpcWlasciciel
