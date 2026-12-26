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

Środek podstawy modelu jest w punkcie (0, 0, 0), a przód patrzy w +Z. Model mieści się w `szer` × `gleb` z katalogu. Wszystkie części są zakotwiczone.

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
| `kup` | `{ id, x, z, obrot }` | jeszcze nie |
| `przesun` | `{ uid, x, z, obrot }` | jeszcze nie |
| `sprzedaj` | `{ uid }` | jeszcze nie |
| `napraw` | `{ uid }` | jeszcze nie |
| `blok` | `{ kolumna, rzad, typ }` | jeszcze nie |
| `otworz` | `{ otwarta }` | jeszcze nie |
| `cennik` | `{ wejscie, karnet }` | jeszcze nie |
| `zatrudnij` | `{ id }` | jeszcze nie |
| `zwolnij` | `{ id }` | jeszcze nie |
| `odpowiedz` | `{ id, rodzaj }` | jeszcze nie |

Akcje aplikacji i strony internetowej dojdą, gdy grupa `claude` zacznie te zadania. Kształty danych powyżej są ustalone, więc ekrany można robić, zanim akcja zacznie działać. Nieobsługiwana akcja zwraca `ok = false`.
