# Umowa między grupami

Tu jest wszystko, na czym jedna grupa może polegać u drugiej. Zmienia ją tylko grupa `claude`. Grupa `cursor` wpisuje prośbę w swoim pliku w `zadania/`.

Kształt danych opisuje `src/wspolne/Typy.luau`, liczby `src/wspolne/Stale.luau`.

## Układ działki

- Punkt (0, 0) to środek frontu budynku. X biegnie w prawo, Z rośnie w stronę ulicy, budynek jest na ujemnym Z.
- Działka ma 5 kolumn i 3 rzędy bloków po 10 × 10 m. Rząd 1 jest przy ulicy. Blok to `hala` albo `parking`.
- Na start są dwa bloki hali: kolumny 2 i 3, rząd 1.
- Nowy blok hali musi stykać się bokiem z istniejącą halą.
- Parking w rzędzie 2 lub 3 wymaga parkingu bliżej ulicy w tej samej kolumnie, żeby auta miały wyjazd.
- `obrot` sprzętu to 0, 1, 2 albo 3, czyli wielokrotność 90°.

## Maszyny (robi `cursor`, używa też `claude`)

```lua
local Maszyny = require(ReplicatedStorage.Maszyny)
Maszyny.Katalog            -- lista wpisów typu Pozycja
Maszyny.znajdz("lawka")    -- jeden wpis albo nil
Maszyny.zbuduj("lawka")    -- nowy Model
```

Pola dodatkowe w katalogu:

- `jeden = true`: można mieć tylko jeden taki sprzęt.
- `wSciance = true`: stoi w ścianie frontowej, na `z = 0` i z `obrot = 0`.
- `przejscia`: prostokąty, po których da się chodzić wewnątrz sprzętu.

Wejście musi mieć `id = "wejscie"`, `jeden` i `wSciance`. Bramki, szatnia i prysznice potrzebują `przejscia`, bo inaczej są dla klientów pełną ścianą. Przejście musi dochodzić do krawędzi sprzętu tam, gdzie się wchodzi.

Środek podstawy modelu jest w punkcie (0, 0, 0), a przód patrzy w +Z. Model mieści się w `szer` × `gleb` z katalogu. Wszystkie części są zakotwiczone.

## Ustawianie sprzętu (robi `claude`, używa `cursor` w trybie budowania)

```lua
local Siatka = require(ReplicatedStorage.Wspolne.Siatka)

local x, z = Siatka.zeSwiata(stan.dzialka, punktPodKursorem)
x, z = Siatka.przyciagnij(pozycja, x, z, obrot)
local powod = Siatka.sprawdz(stan.bloki, stan.sprzet, Maszyny.znajdz, { id = pozycja.id, x = x, z = z, obrot = obrot }, uid)
podglad:PivotTo(Siatka.wSwiecie(stan.dzialka, x, z, obrot))
```

- `powod` to `nil`, gdy miejsce jest dobre, albo gotowy tekst dla gracza. `uid` podaj tylko przy przesuwaniu. Serwer sprawdza to samo.
- `Siatka.sprawdz` trwa około 1 ms. Licz ją tylko wtedy, gdy zmieni się `x`, `z` albo `obrot`.
- Postawione modele są w `workspace.Silownie.<UserId>`. Każdy ma atrybuty `uid` i `id`, po nich rozpoznasz kliknięty sprzęt.
- `kup` zwraca dodatkowo `uid`, a `sprzedaj` zwraca `zwrot`: 60% ceny, a za zepsuty sprzęt 30%.
## Serwer do gracza (robi `claude`, odbiera `cursor`)

`Siec.Zdarzenie.OnClientEvent(nazwa, dane)`

| Nazwa | Dane | Kiedy |
|---|---|---|
| `stan` | cały `Stan` | po każdej zmianie, najwyżej kilka razy na sekundę |
| `komunikat` | `{ tekst, rodzaj }`, rodzaj: `dobry`, `zly`, `info` | gdy coś się wydarzy |

## Gracz do serwera (wysyła `cursor`, obsługuje `claude`)

`Siec.Akcja:InvokeServer(nazwa, dane)` zwraca `{ ok, powod }`. Gdy `ok` jest `false`, `powod` to gotowy tekst dla gracza.

| Nazwa | Dane | Działa? |
|---|---|---|
| `stan` | `{}` | tak |
| `kup` | `{ id, x, z, obrot }` | tak |
| `przesun` | `{ uid, x, z, obrot }` | tak |
| `sprzedaj` | `{ uid }` | tak |
| `napraw` | `{ uid }` | jeszcze nie |
| `blok` | `{ kolumna, rzad, typ }` | jeszcze nie |
| `otworz` | `{ otwarta }` | jeszcze nie |
| `cennik` | `{ wejscie, karnet }` | jeszcze nie |
| `zatrudnij` | `{ id }` | jeszcze nie |
| `zwolnij` | `{ id }` | jeszcze nie |
| `odpowiedz` | `{ id, rodzaj }` | jeszcze nie |

Akcje aplikacji i strony internetowej dojdą, gdy grupa `claude` zacznie te zadania. Kształty danych powyżej są ustalone, więc ekrany można robić, zanim akcja zacznie działać. Nieobsługiwana akcja zwraca `ok = false`.
