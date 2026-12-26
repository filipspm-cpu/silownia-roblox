-- Lista rzeczy do kupienia. Kształt wpisu: typ Pozycja w src/wspolne/Typy.luau.
-- Każde id potrzebuje pliku Modele/<id>.luau.
return {
	{
		id = "lawka",
		nazwa = "Flat bench",
		kategoria = "sila",
		cena = 1900,
		szer = 1,
		gleb = 1.5,
		opis = "There is no gym without it.",
		uzycie = { podejscie = { x = 1, z = 0 }, poza = "lawka" },
	},
}
