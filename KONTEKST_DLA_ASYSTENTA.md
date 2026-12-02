# Kontekst projektu dla asystenta AI (wklej na początku nowej rozmowy)

## Czym jest projekt
Gra 3D w Godot 4.x „REALITIES OF UNIVERSE – Space Simulator”: zbieranie miniatur ciał niebieskich w Układzie Słonecznym.
Jeden plik `main.gd` (`extends Node3D`, ~12 900 linii) buduje cały świat z kodu: brak scen pomocniczych i assetów.
Pełny opis: `README.md`. Historia zmian: `CHANGELOG.md`. Aktualny kod: `main.gd` (ten plik jest źródłem prawdy).

## Jak pracuje użytkownik i czego oczekuje
- Pisze po polsku, krótkimi poleceniami, często z literówkami. Odpowiadaj po polsku, zwięźle, bez zbędnych wstępów.
- Chce **gotowy zmodyfikowany `main.gd`**, a w kodzie nie zmieniać nic poza tym, o co prosi.
- Gra jest rozwijana iteracyjnie: kolejne prośby dodają funkcje do tego samego pliku.
- Nie uruchamiałem kodu w Godocie: błędy zgłasza użytkownik (numer linii i komunikat). Po poprawce oddawaj cały plik.

## Zasady edycji, które się sprawdziły
- Zmiany robione skryptami Pythona z `str.replace` i asercją, że fragment występuje dokładnie raz (unika cichych błędów).
- Nowe funkcje wstawiać w osobnych sekcjach z nagłówkiem `# ====` i dopisywać wywołania w `_ready()`.
- Po zmianie sprawdzać: duplikaty `func`, wywołania `_nazwa(` bez definicji, brak tabulatorów, parzystość `"""`.
- Uważać na nazwy zmiennych zasłaniające funkcje wbudowane (np. `sign`, `scale`), na `%` w stringach bez operatora formatowania
  oraz na zamianę `.` na `,` w tekście z „św.”.
- Dane ciał i statków to słowniki; zapis w `ConfigFile` (`save_1..5.cfg`), nowe pola z wartością domyślną.

## Najważniejsze fakty o grze
- Ciała: 35 w kodzie (34 liczą się do stojaka, Planeta X jest sekretna). Makemake został dodany jako 34.
- Statki: ROU-01 / ROU-02 / ROU-03 / UFO (VIP). Ulepszenia u Wojtka: $300 + $100 za każde, +50 prędkości, maks. 25 na statek.
- Boss: Cyklop w Mgławicy Oriona; po jego pokonaniu odblokowuje się gwiazdozbiór Oriona (7 gwiazd ze strażnikami).
- Blaster Mk II od kapitana Tymona na Makemake (za Plutonem). Teleskop w bazie pokazuje 15 gwiazdozbiorów.
- **Betametr (Bm) = 1000 km** wg definicji autora. Skala realna jest tylko wyświetlaniem; geometria świata jest skompresowana,
  a czas lotu nie zmienia się.
- Maszyna stanów `State` obsługuje wszystkie tryby (lot, powierzchnia, rozmowy, sklep, warsztat, Tymon, teleskop).
- Klawisze: H pomoc, F10 menu, F11 pełny ekran, V widok teleskopu (szczegóły w README).

## Decyzje projektowe i interpretacje próśb (można zmienić)
- „Mniej, jasne” w Orionie zrozumiane jako 7 najjaśniejszych gwiazd.
- Gwiazdy Oriona w prawdziwym układzie 3D (skala 30 m na rok świetlny); wygląd Oriona jak z Ziemi tylko z portalu.
- Blaster Mk II jest darmowy (otrzymywany w rozmowie). Zmiana na zakup wymaga edycji `_tymon_advance`.
- Teleskop pokazuje całe niebo (baza leży na biegunie, realistycznie widać by tylko północną półkulę).
- Misje i cele w oknie H są generowane z aktualnego postępu (funkcje `_help_missions_bb`, `_help_goals_bb`).
- Górny HUD: tylko statek i liczba kul; pieniądze i stojak widać w oknie H.

## Pomysły na dalszy rozwój
- Podział pliku na moduły, shadery do `.gdshader`, dane ciał jako Resource.
- Nagrody za obserwacje w teleskopie, więcej gwiazdozbiorów, planety i Księżyc w teleskopie.
- Dźwięk, muzyka, obsługa kontrolera, tłumaczenia.
- Wydajność: tańsze shadery powierzchni, ograniczenie odświeżania nieba.

## Multiplayer
Klient: sekcja MULTIPLAYER na końcu main.gd (funkcje _mp_*, zmienne mp_*). Tylko WebSocket (wymóg wersji web/Netlify), adres wss://. Serwer: server/server.js (relay, maks. 5). Pozycje wysyłane 10 Hz, widoczność wg zakresu (kosmos / mgławica / powierzchnia danego ciała). Postęp zostaje lokalny.
