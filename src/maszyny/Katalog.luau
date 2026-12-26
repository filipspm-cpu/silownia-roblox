-- Lista rzeczy do kupienia. Kształt wpisu: typ Pozycja w src/wspolne/Typy.luau.
-- Każde id potrzebuje pliku Modele/<id>.luau.
return {
	{
		id = "lawka",
		nazwa = "Ławka płaska",
		kategoria = "sila",
		cena = 1900,
		szer = 1,
		gleb = 1.5,
		opis = "Bez niej nie ma siłowni.",
		uzycie = { podejscie = { x = 1, z = 0 }, poza = "lawka" },
	},
}
