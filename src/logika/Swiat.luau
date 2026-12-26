-- To, co stoi w świecie gry: workspace.Silownie.<UserId>.<uid>
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Maszyny = require(ReplicatedStorage:WaitForChild("Maszyny"))
local Siatka = require(ReplicatedStorage:WaitForChild("Wspolne").Siatka)

local silownie = Instance.new("Folder")
silownie.Name = "Silownie"
silownie.Parent = workspace

local Swiat = {}

function Swiat.nowaDzialka(gracz: Player): Folder
	local folder = Instance.new("Folder")
	folder.Name = tostring(gracz.UserId)
	folder.Parent = silownie
	return folder
end

local function gdzie(sesja, s): CFrame
	return Siatka.wSwiecie(sesja.stan.dzialka, s.x, s.z, s.obrot)
end

function Swiat.postaw(sesja, s)
	local model = Maszyny.zbuduj(s.id)
	model.Name = tostring(s.uid)
	model:SetAttribute("uid", s.uid)
	model:SetAttribute("id", s.id)
	model:PivotTo(gdzie(sesja, s))
	model.Parent = sesja.folder
end

function Swiat.przestaw(sesja, s)
	sesja.folder[tostring(s.uid)]:PivotTo(gdzie(sesja, s))
end

function Swiat.usun(sesja, uid: number)
	sesja.folder[tostring(uid)]:Destroy()
end

return Swiat
