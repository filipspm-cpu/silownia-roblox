-- Dziewczyna w stylu anime. Model NPC_Anime stoi w grze w Studio, tu jest tylko jej ruch: stoi i co jakiś czas macha.
local Workspace = game:GetService("Workspace")

local MODEL = "NPC_Anime"
local STANIE = "rbxassetid://941003647"
local MACHANIE = "rbxassetid://507770239"
local CO_ILE_MACHA = NumberRange.new(8, 15) -- sekundy

local NpcAnime = {}

local function wczytaj(animator: Animator, id: string): AnimationTrack
	local a = Instance.new("Animation")
	a.AnimationId = id
	return animator:LoadAnimation(a)
end

function NpcAnime.start()
	task.spawn(function()
		local model = Workspace:WaitForChild(MODEL, 30)
		local humanoid = model and model:WaitForChild("Humanoid", 30)
		local animator = humanoid and humanoid:WaitForChild("Animator", 30)
		if not animator then
			return
		end
		local stanie = wczytaj(animator, STANIE)
		stanie.Looped = true
		stanie.Priority = Enum.AnimationPriority.Idle
		stanie:Play()

		local machanie = wczytaj(animator, MACHANIE)
		machanie.Looped = false
		machanie.Priority = Enum.AnimationPriority.Action
		local los = Random.new()
		while model.Parent do
			task.wait(los:NextNumber(CO_ILE_MACHA.Min, CO_ILE_MACHA.Max))
			machanie:Play(0.25)
		end
	end)
end

return NpcAnime
