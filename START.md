# Jak zacząć

Wszędzie, gdzie jest `ADRES`, wklej adres projektu z GitHuba, np. `https://github.com/twoja-nazwa/silownia-roblox.git`.

## 1. Na każdym z trzech komputerów

Zainstaluj Git:

```powershell
winget install --id Git.Git -e
```

Otwórz nowe okno PowerShell i podpisz się. Te dane będą widoczne przy każdej zmianie, więc zamiast prywatnego maila możesz użyć adresu `noreply` z ustawień GitHuba (Settings, Emails).

```powershell
git config --global user.name "Twoja nazwa"
git config --global user.email "twoj-adres-noreply"
```

Pobierz projekt. Za pierwszym razem otworzy się okno logowania do GitHuba.

```powershell
git clone ADRES silownia-roblox
```

Otwórz folder `silownia-roblox` w swoim czacie i wklej mu wiadomość z punktu 2.

## 2. Wiadomość startowa

**Komputer 1, Claude:**

```text
Jesteś grupą claude w tym projekcie. Przeczytaj AGENTS.md, docs/UMOWA.md i zadania/PLAN.md. Uruchom: git config core.hooksPath .githooks oraz git config grupa.nazwa claude. Przejdź na gałąź grupa/claude (utwórz ją z origin/main, jeśli jej nie ma). Potem weź pierwsze wolne zadanie ze swojej listy i pracuj według AGENTS.md.
```

**Komputer 2, Cursor (tryb Agent):**

```text
Jesteś grupą cursor w tym projekcie. Przeczytaj AGENTS.md, docs/UMOWA.md i zadania/PLAN.md. Uruchom: git config core.hooksPath .githooks oraz git config grupa.nazwa cursor. Przejdź na gałąź grupa/cursor (utwórz ją z origin/main, jeśli jej nie ma). Potem weź pierwsze wolne zadanie ze swojej listy i pracuj według AGENTS.md.
```

**Komputer 3, ChatGPT (Codex):**

```text
Jesteś grupą codex w tym projekcie. Przeczytaj AGENTS.md, docs/UMOWA.md i zadania/PLAN.md. Uruchom: git config core.hooksPath .githooks oraz git config grupa.nazwa codex. Przejdź na gałąź grupa/codex (utwórz ją z origin/main, jeśli jej nie ma). Potem weź pierwsze wolne zadanie ze swojej listy i pracuj według AGENTS.md.
```

## 3. Na co dzień

Do każdego czatu wystarczy napisać:

```text
Pobierz zmiany, sprawdź, co zrobili inni, i zrób następne zadanie ze swojej listy.
```

Gdy czat skończy, wejdź na GitHub i dołącz jego gałąź do `main` (Pull requests, New pull request, Merge). Pozostałe czaty dostaną ją przy następnym pobraniu zmian.

## 4. Roblox Studio

Do przenoszenia skryptów z plików do Studio służy Rojo (https://rojo.space): program na komputerze i wtyczka w Studio.

- **Komputer główny:** otwórz właściwą grę, przejdź na gałąź `main`, uruchom `rojo serve` w folderze projektu i kliknij Connect we wtyczce.
- **Pozostałe komputery:** to samo, ale na pustej grze testowej i na swojej gałęzi.

Rojo zastępuje w Studio foldery `Wspolne`, `Maszyny`, `Logika` i `Wyglad` zawartością plików. Skryptów w tych folderach nie poprawiaj ręcznie w Studio, bo zmiany znikną.
