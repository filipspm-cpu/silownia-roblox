-- Stałe wspólne dla wszystkich grup. Zmienia je tylko grupa claude (patrz docs/UMOWA.md).
return table.freeze({
	SKALA = 3.2, -- ile studów ma 1 metr
	KRATKA = 0.5, -- siatka ustawiania sprzętu, w metrach
	BLOK = 10, -- bok jednego bloku hali albo parkingu, w metrach
	KOLUMNY = 5, -- bloki działki w poziomie
	RZEDY = 3, -- bloki działki w głąb
	ODSTEP_DZIALEK = 120, -- metry między działkami graczy
	MIEJSC_NA_PARKINGU = 4, -- miejsca w jednym bloku parkingu
	PIENIADZE_START = 45000,
})
