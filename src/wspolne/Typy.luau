-- Kształt danych, którymi wymieniają się grupy. Zmienia go tylko grupa claude.

-- Skąd klient podchodzi do sprzętu i co na nim robi. Metry, względem środka sprzętu.
export type Uzycie = {
	podejscie: { x: number, z: number },
	pozycja: { x: number, z: number }?, -- domyślnie środek sprzętu
	obrot: number?, -- radiany
	poza: string, -- nazwa animacji, np. "lawka"
}

-- Prostokąt względem środka sprzętu, w metrach. x i z to jego środek, boki to wielokrotność 0,5.
export type Przejscie = { x: number, z: number, szer: number, gleb: number }

-- Wpis w katalogu (grupa cursor)
export type Pozycja = {
	id: string,
	nazwa: string,
	kategoria: string, -- baza | cardio | sila | strefa | uslugi | wystroj
	cena: number,
	szer: number, -- metry, wielokrotność 0,5
	gleb: number, -- metry, wielokrotność 0,5
	opis: string,
	prad: number?, -- koszt na dzień
	uzycie: Uzycie?,
	jeden: boolean?, -- można mieć tylko jeden
	wSciance: boolean?, -- stoi w ścianie frontowej (z = 0), np. wejście
	przejscia: { Przejscie }?, -- gdzie da się chodzić w środku, np. w szatni i między bramkami
}

-- Sprzęt postawiony na działce (grupa claude)
export type Sprzet = { uid: number, id: string, x: number, z: number, obrot: number, zuzycie: number, zepsuty: boolean }
export type Blok = { kolumna: number, rzad: number, typ: string } -- hala | parking
export type Opinia = { id: number, autor: string, gwiazdki: number, tresc: string, dzien: number, odpowiedz: boolean }
export type Pracownik = { id: number, imie: string, rola: string, poziom: number, pensja: number }

-- Pełny stan gry, który serwer wysyła do ekranu gracza
export type Stan = {
	dzialka: number, -- numer działki, potrzebny do Siatka.wSwiecie
	pieniadze: number,
	dzien: number,
	minuta: number, -- minuta doby, 480 = 8:00
	otwarta: boolean,
	ocena: number,
	karnety: number,
	bloki: { Blok },
	sprzet: { Sprzet },
	opinie: { Opinia },
	pracownicy: { Pracownik },
}

export type Wynik = { ok: boolean, powod: string? }

return nil
