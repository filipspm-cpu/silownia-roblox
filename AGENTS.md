# Moja Siłownia: zasady dla czatów

Jednoosobowa gra na Robloxa. Gracz buduje własną siłownię: stawia sprzęt, dobudowuje bloki hali i parkingi, zatrudnia ludzi, czyta opinie, robi aplikację i stronę internetową. Modele mają wyglądać realistycznie. Teksty w grze są po polsku. Z właścicielem projektu rozmawiaj po polsku, prostym językiem.

Pracują tu trzy czaty na trzech komputerach. Widzą się tylko przez GitHub.

## Grupy

| Grupa | Czat | Gałąź | Może zmieniać |
|---|---|---|---|
| `claude` | Claude | `grupa/claude` | `src/logika/`, `src/wspolne/`, `docs/`, `zadania/grupa-claude.md`, `zadania/PLAN.md` i pliki ustawień projektu |
| `cursor` | Cursor | `grupa/cursor` | `src/wyglad/`, `zadania/grupa-cursor.md` |
| `codex` | ChatGPT (Codex) | `grupa/codex` | `src/maszyny/`, `zadania/grupa-codex.md` |

Swoją grupę sprawdzisz poleceniem `git config grupa.nazwa`. Jeśli nic nie zwraca, zapytaj właściciela, którą grupą jesteś. Nie zgaduj.

## Przed każdym zadaniem

1. `git fetch origin`, a potem `git merge origin/main` na swojej gałęzi.
2. Przeczytaj `docs/UMOWA.md` i `zadania/PLAN.md`.
3. Zobacz, co robią inni. Ich najnowsze notatki są na ich gałęziach:
   - `git show origin/grupa/claude:zadania/grupa-claude.md`
   - `git show origin/grupa/cursor:zadania/grupa-cursor.md`
   - `git show origin/grupa/codex:zadania/grupa-codex.md`
4. Sprawdź, czy w sekcji „Prośby do innych” jest coś do Twojej grupy.
5. Wpisz swoje zadanie do swojego pliku w `zadania/` i wyślij je od razu (commit i push), zanim zaczniesz pisać kod.

## W trakcie

- Zmieniaj tylko pliki swojej grupy. Pilnuje tego `.githooks/pre-commit`. Nie omijaj go przez `--no-verify`.
- Potrzebujesz zmiany u innej grupy? Wpisz ją u siebie w „Prośby do innych” i rób coś, co na nią nie czeka.
- Korzystaj z innych grup tylko w sposób opisany w `docs/UMOWA.md`.
- Rób małe części i wysyłaj je często na swoją gałąź.

## Koniec zadania

1. Sprawdź swoją część w Roblox Studio na własnej kopii gry. Jeśli nie możesz, napisz wprost, czego nie sprawdzono.
2. Przenieś zadanie do „Gotowe” w swoim pliku i wyślij gałąź.
3. Poproś właściciela o dołączenie jej do `main` przez pull request na GitHubie. Nie wysyłaj nic bezpośrednio na `main` i nie dołączaj cudzych gałęzi.

## Konflikt przy łączeniu

W plikach innej grupy zostaw wersję z `main`. W swoich plikach połącz obie wersje. Jeśli nie wiesz, która jest dobra, zapytaj właściciela.

## Kod

- Luau, pliki `.luau`, przenoszone do Studio przez Rojo (`default.project.json`).
- Wymiary w metrach. 1 metr to `Stale.SKALA` studów.
- O pieniądzach i stanie gry decyduje tylko serwer (`src/logika/`). Sprawdza każdą akcję gracza.
- Tekst wpisany przez gracza przechodzi na serwerze przez `TextService:FilterStringAsync`.
- `wzor/` to stara wersja gry w JavaScripcie. Służy do przepisywania pomysłów, liczb i modeli. Nikt jej nie zmienia.
- Folder `ReplicatedStorage.Ludzie` (12 postaci) istnieje tylko w grze w Roblox Studio na komputerze głównym, nie w plikach.
