# Plan gry

Pracują dwa czaty. `claude` robi wszystko, co w grze działa. `cursor` robi wszystko, co widać. Zadania są ułożone od najważniejszych i każda grupa bierze po kolei ze swojej listy. Ten plik zmienia grupa `claude`.

## claude: działanie gry

1. Kupowanie, przesuwanie i sprzedawanie sprzętu ze sprawdzaniem miejsca.
2. Dobudowywanie bloków hali i parkingów, budynek i ulica w świecie gry.
3. Klienci: wchodzą przez bramki, przebierają się, ćwiczą, wychodzą. Ruch postaci na maszynach. Część klientów przyjeżdża autem na parking.
4. Pieniądze, dni, ceny, karnety i opinie zależne od tego, co spotkało klienta. Teksty opinii.
5. Pracownicy: recepcja, sprzątanie, serwis, trener, programista.
6. Zapis gry (klucz `User_<UserId>`).
7. Działanie aplikacji i strony internetowej.

## cursor: ekrany i maszyny

1. Pasek na górze: pieniądze, dzień i godzina, ocena, karnety.
2. Podstawowe modele z `wzor/items.js`: wejście, recepcja, bramki, szatnia, prysznice, bieżnia, rower, klatka do przysiadów, stojak z hantlami.
3. Katalog na dole z kategoriami i podglądem modeli.
4. Tryb budowania: kamera z góry, podgląd sprzętu pod kursorem, obracanie, stawianie. Ma działać też na telefonie.
5. Pozostałe maszyny z `wzor/items.js` oraz trzy modele aut na parking.
6. Ekran rozbudowy: wybór miejsca na blok hali albo parking.
7. Nowe maszyny: schody, rower powietrzny, ergometr narciarski, maszyna Smitha, ławka skośna, modlitewnik, prostowanie nóg, butterfly, wiosło siedząc, hack przysiad, poręcze z drążkiem, kettlebell, liny treningowe, skrzynia do skoków, ławka rzymska.
8. Panele: opinie z odpowiedziami, pracownicy, finanse.
9. Sauna, bar, automat, dystrybutor wody, biurko, sofa, lustro, telewizor, roślina, ścianka.
10. Panele aplikacji i strony internetowej z podglądem na żywo.
