-- Jedyne połączenie między serwerem (logika) a ekranem gracza (wygląd).
-- Zdarzenie: serwer -> gracz.  Akcja: gracz -> serwer, zwraca Wynik.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAZWA = "Siec"

local folder: Instance
if RunService:IsServer() then
	folder = ReplicatedStorage:FindFirstChild(NAZWA) or Instance.new("Folder")
	folder.Name = NAZWA
	if not folder:FindFirstChild("Zdarzenie") then
		local zdarzenie = Instance.new("RemoteEvent")
		zdarzenie.Name = "Zdarzenie"
		zdarzenie.Parent = folder
	end
	if not folder:FindFirstChild("Akcja") then
		local akcja = Instance.new("RemoteFunction")
		akcja.Name = "Akcja"
		akcja.Parent = folder
	end
	folder.Parent = ReplicatedStorage
else
	folder = ReplicatedStorage:WaitForChild(NAZWA)
end

return {
	Zdarzenie = folder:WaitForChild("Zdarzenie") :: RemoteEvent,
	Akcja = folder:WaitForChild("Akcja") :: RemoteFunction,
}
