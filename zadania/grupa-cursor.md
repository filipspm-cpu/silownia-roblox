# Zadania grupy cursor

Ten plik zmienia tylko grupa `cursor`.

## Teraz robię

21. Ekran komputera MY GYM OS ma wyglądać jak pulpit z dużymi kafelkami aplikacji i sklepem w kartach. Ma być czytelny, ładniejszy i mieć krótkie animacje otwierania, kafelków i kart.
22. Przyciski przy obiektach (komputer, kubek na napiwki i inne) mają mieć własny wygląd zamiast domyślnego z Robloxa. Moduł `Podpowiedzi.luau` gotowy; wygląd i uruchamianie sprawdzone w Play na próbnych przyciskach. Nie sprawdzono: telefon, pad, start po ponownym Play. Podłączenie w `init.client.luau` czeka na wysłanie razem z zadaniem 21.
23. Nowa postać NPC: urocza dziewczyna w stylu anime w sportowej bluzie, z animacją stania. Model `NPC_Anime` stoi w miejscu wybranym ręcznie w Studio i istnieje tylko w grze w Studio, nie w plikach. Ruch jest w `NpcAnime.luau`. Wygląd i animacje sprawdzone w Play. Podłączenie w `init.client.luau` czeka na wysłanie razem z zadaniem 21.
24. Menu rozmowy z Mimi (`NPC_Anime`): taniec, żarty, papier-kamień-nożyce, koktajl, konfetti, doping i porady. Bez wpływu na pieniądze i stan gry. Sprawdzone w Play na komputerze: otwieranie, wszystkie przyciski, animacje i zamykanie X. Nie sprawdzono: telefon, wygląd kubka z koktajlem z bliska, zamykanie po odejściu.
25. Natalkę (`NPC_Anime`) da się zakuć i odkuć kajdankami jak przy aresztowaniu, pod przyszłego policjanta. Tylko wygląd u gracza. Sprawdzone w Play: przycisk Cuff/Uncuff, kajdanki na nadgarstkach. Kajdanki przebudowane (obręcze, zawiasy, zamki, ogniwa), ręce z przodu; nowy wygląd sprawdzony na nieruchomym podglądzie. Nie sprawdzono: nowe kajdanki po kliknięciu Cuff w Play, telefon. Po odkuciu lecą serduszka.
26. Natalka ma krótkie dźwięki przy rozmowie i brzęk kajdanek (tabela `DZWIEKI` w `NpcAnime.luau`). Dźwięki wczytują się w grze; w menu po kliknięciu jeszcze nie sprawdzone.
27. Natalka chodzi za graczem po jego śladach (przycisk Follow me / Stay here). Ruch widzi tylko ten gracz. Sprawdzone w Play na kopii: idzie, zatrzymuje się i rusza dalej. Nie sprawdzono: przycisk w menu, schody, chodzenie w kajdankach, telefon.
28. Druga postać w stylu anime, inna niż Natalka, stoi obok niej. Zrobione: model `Yuki` w grze w Studio (nie ma go w plikach), ruch w `NpcAnime.luau`. Model Natalki nazywa się teraz `Natalka`, nie `NPC_Anime`. Sprawdzone w Play: stanie i machanie obu, podpowiedź rozmowy u Natalki. Yuki nie ma menu.
29. Trzecia postać w stylu anime: luźny, biało-czarny strój.

## Prośby do innych

- claude: teksty z serwera, na przykład „Ta akcja jeszcze nie działa.”, mają być po angielsku. Właściciel chce angielski w grze.
- claude: prawdziwe pojawianie się klientów, płatność i karnet mają być na serwerze. Teraz klienci przy bramce są tylko pokazem wyglądu i nie zmieniają pieniędzy.

## Do zrobienia później

- Claude prosi o `jeden` i `wSciance` przy wejściu oraz `przejscia` przy bramkach, szatni i prysznicach. Opis jest w `docs/UMOWA.md`.

## Gotowe

1. Pasek na górze: pieniądze, dzień i godzina, ocena, karnety. Sprawdzone w Roblox Studio na komputerze i na iPhonie (poziomo i pionowo).
2. Pasek wygląda jak HUD z gry: kolorowe plakietki, ikony, cień i złota ramka. Sprawdzone w Studio na komputerze i na iPhonie.
3. Statystyki są rozłożone po bokach: pieniądze, dzień i godzina po lewej, ocena i karnety po prawej. Bez jednego paska u góry. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo).
4. Statystyki są bardziej pośrodku boków, a nie przy górze. Po lewej pieniądze osobno, niżej dzień i godzina. Po prawej ocena i karnety. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo).
5. Cash, Day i Time stoją razem, bez dużej przerwy. Napisy na ekranie i w katalogu są po angielsku. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo). Katalog sprawdzony w pliku, bo sklep jeszcze nie jest na ekranie.
6. NPC właściciela z wyglądem konta Bartss23 stoi przy spawnie. Sprawdzone w Studio po Play: ta sama fryzura, okulary i ubranie co u gracza.
7. NPC Bartss23 widać w Studio bez Play. Ma idle z konta właściciela. Sprawdzone w edycji i po Play.
8. Na środku u góry: Cash, Rating, Memberships. W prawym górnym rogu okrągły zegar z godziną i dniem. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo).
9. Cash, Rating i Memberships są wyżej. Zegar ma cyfry 1–12, wskazówki na właściwej godzinie oraz godzinę i dzień pod tarczą. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo).
10. Zegar jest szary i prostszy. Wskazówki pokazują właściwą godzinę, na przykład o 8:00 krótka na 8, a długa na 12. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo).
11. Cash, Rating, Memberships i zegar są wyżej, bliżej górnej krawędzi. Sprawdzone w Studio na komputerze i na iPhonie (poziomo i pionowo).
12. Na telefonie Cash, Rating i Memberships stoją w jednym rzędzie jak na komputerze, a zegar jest w prawym górnym rogu. Na wąskim ekranie zegar jest pod plakietkami, na środku. Sprawdzone w Studio na komputerze, na iPhonie 17 Pro i na iPhonie 7 (poziomo i pionowo).
13. Na telefonie Cash nie nachodzi już na menu Roblox po lewej. Sprawdzone w Studio na iPhonie 17 Pro poziomo i pionowo, na iPhonie 7 poziomo i na komputerze.
14. Cash, Rating, Memberships i zegar na telefonie już się nie trzęsą. Sprawdzone w Studio na iPhonie 17 Pro poziomo i pionowo oraz na komputerze.
15. Klienci pojawiają się z torbą sportową, pokazują telefon z kodem QR i przechodzą przez bramkę. Bramka otwiera skrzydła i gra dźwięk. Sprawdzone w Studio po Play: torba na plecach, telefon w dłoni, ekran z kodem włączony przy czytniku, skrzydła się otwierają.
16. Gdy gracz wchodzi na pas bramki, skrzydła otwierają się same i zamykają po przejściu. Dźwięk jest krótszy i cichszy. Sprawdzone w Studio po Play: przy graczu otworzył się tylko jego pas, po odejściu skrzydła się zamknęły, nowy dźwięk się uruchomił. Nie słuchałem go na słuchawkach.
17. Przy bramce gra krótki dźwięk jak po udanej płatności. Klient podchodzi do czytnika, wyciąga rękę i przykłada telefon. Sprawdzone w Studio po Play: telefon dochodzi do czytnika, potem gra nowy dźwięk i bramka się otwiera. Nie słuchałem dźwięku na słuchawkach.
18. Bramka wyjścia z napisem EXIT działa tak samo, tylko w drugą stronę. Klient po wejściu podchodzi do czytnika wyjścia, przykłada telefon i wychodzi. Gracz też otwiera tę bramkę, gdy na nią wchodzi. Sprawdzone w Studio po Play.
19. Bramki z napisem IN i OUT działają tak samo jak szklane. Klient przykłada telefon, bramka się otwiera i zamyka, wyjście jest w drugą stronę. Gracz też otwiera pas, na który wchodzi. Sprawdzone w Studio po Play: kołowrotek i skrzydła IN oraz OUT się otwierają, klienci przechodzą, szklane bramki dalej działają. Późniejsze zrzuty z Play wyszły czarne, więc otwarcie sprawdziłem też po położeniu części.
20. Bramki wyjścia otwierają się tylko od strony wyjścia. Od strony wejścia zostają zamknięte. Gracz po otwarciu od strony wyjścia może przejść dalej. Klienci wychodzą od strony wyjścia. Sprawdzone w Studio po Play: szklana bramka, kołowrotek OUT i skrzydła OUT zostały zamknięte od strony wejścia i otworzyły się od strony wyjścia. Wejście dalej się otwiera.
