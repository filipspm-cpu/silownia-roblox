-- Wejście do katalogu maszyn. Inne grupy używają tylko tych funkcji.
local Katalog = require(script.Katalog)

local poId = {}
for _, pozycja in Katalog do
	assert(poId[pozycja.id] == nil, "Powtórzone id w katalogu: " .. pozycja.id)
	poId[pozycja.id] = pozycja
end

local Maszyny = { Katalog = Katalog }

function Maszyny.znajdz(id: string)
	return poId[id]
end

-- Zwraca nowy Model. Środek podstawy jest w punkcie (0, 0, 0), przód patrzy w +Z.
function Maszyny.zbuduj(id: string): Model
	local modul = script.Modele:FindFirstChild(id)
	assert(modul, "Brak modelu: " .. id)
	local model = require(modul)()
	model.Name = id
	return model
end

return Maszyny
