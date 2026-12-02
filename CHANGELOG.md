# Historia zmian (co zostało dodane w kolejnych krokach)

## Wersja bazowa 1.3 (przed pracą w tej rozmowie)
Układ Słoneczny (33 kule do zebrania + sekretna Planeta X), rakieta ROU-01 z lotem i hiper-napędem, kapitan Adam,
baza z platformą i stojakiem na miniatury, stocznia (ROU-02, ROU-03, UFO dla VIP), lądowanie na planetach z detektorem
i kilofem, odłamki, teleport do Mgławicy Oriona z bossem Cyklopem i blasterem, 5 okien zapisu.

## Zmiany krok po kroku
1. **Analiza kodu** i lista problemów (uwięzienie poza płytą bazy, niewidoczne efekty bossa, shadery, struktura).
2. **Płyta i teren**: podjazdy ze wszystkich stron (koniec uwięzienia), betonowa płyta ze szwami i żółtą linią,
   ziemia z plamami trawy wokół płyty (maska szumu + kępki trawy w MultiMesh, falujące na wietrze).
3. **Blaster**: grube, świecące pociski (rdzeń, poświata, flara), błysk przy lufie, widoczne trafienia.
4. **Cyklop**: jasne ciało, poświata, latarnia z daleka, odsunięty ciemny pył. **Nowe ataki**: celny strzał, wachlarz,
   seria, pociski naprowadzające (można zestrzelić), kula energii ostrzegająca przed atakiem, wybuch po pokonaniu.
5. **Warsztat Wojtka**: budynek, do którego się wchodzi (kolizje, kamera we wnętrzu), mechanik Wojtek, ulepszenia
   statków (pierwsze $300, każde +$100, +50 prędkości, maks. 25 na statek, zapis).
6. **Gwiazdozbiór Oriona** po pokonaniu Cyklopa: gwiazdy ze strażnikami, zbieranie, nagrody, hologram nad bazą, zapis.
7. **Zmiany Oriona**: 7 najjaśniejszych gwiazd w prawdziwym układzie 3D (RA/Dec, lata świetlne), większe odstępy,
   strażnicy z mniejszą liczbą HP.
8. **Realna skala w betametrach** (1 Bm = 1000 km): odległości i prędkości w HUD, w sklepie i w warsztacie
   przeliczane tak, by czas lotu został taki sam.
9. **Kapitan Adam** wyjaśnia, że Bm to betametr (tysiąc kilometrów).
10. **Makemake** (planeta karłowata za Plutonem) i **kapitan Tymon** na jej powierzchni z obozem; daje **blaster Mk II**
    (+75% obrażeń, szybsze strzały, złote pociski). Adam wspomina o Tymonie.
11. **Teleskop** w bazie: 15 gwiazdozbiorów, obiekty głębokiego nieba, licznik obserwacji (zapis).
12. **Klawisz H**: okno Sterowanie / Misje / Cele / Ustawienia (czułość myszy, podpowiedzi, pełny ekran), gra wstrzymana.
13. **Nowy HUD**: górna karta (statek i kule z paskiem), status i podpowiedzi wyśrodkowane na dole;
    teleskop z czytelniejszymi napisami (tablice, obwódki, skalowanie z oknem), widok szeroki (V), pełny ekran (F11).
- **MULTIPLAYER (do 5 graczy)**: klient WebSocket w `main.gd` (sekcja MULTIPLAYER na końcu pliku, pola serwera/nazwy w menu zapisu, lista graczy na HUD), serwer relay w `server/` (Node.js + ws), `render.yaml`, `MULTIPLAYER.md`.
