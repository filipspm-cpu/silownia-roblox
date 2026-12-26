-- Wzór modelu: wymiary w metrach, przeliczane na study.
local SKALA = 3.2

return function(): Model
	local model = Instance.new("Model")

	local function klocek(material: Enum.Material, kolor: Color3, rozmiar: Vector3, srodek: Vector3)
		local czesc = Instance.new("Part")
		czesc.Anchored = true
		czesc.Material = material
		czesc.Color = kolor
		czesc.Size = rozmiar * SKALA
		czesc.CFrame = CFrame.new(srodek * SKALA)
		czesc.TopSurface = Enum.SurfaceType.Smooth
		czesc.BottomSurface = Enum.SurfaceType.Smooth
		czesc.Parent = model
	end

	local stal = Color3.fromRGB(32, 33, 36)
	klocek(Enum.Material.Leather, Color3.fromRGB(28, 28, 30), Vector3.new(0.3, 0.08, 1.2), Vector3.new(0, 0.42, 0))
	klocek(Enum.Material.Metal, stal, Vector3.new(0.07, 0.07, 1.1), Vector3.new(0, 0.345, 0))
	for _, z in { -0.5, 0.5 } do
		klocek(Enum.Material.Metal, stal, Vector3.new(0.07, 0.25, 0.07), Vector3.new(0, 0.185, z))
		klocek(Enum.Material.Metal, stal, Vector3.new(0.5, 0.06, 0.08), Vector3.new(0, 0.03, z))
	end

	model.WorldPivot = CFrame.new()
	return model
end
