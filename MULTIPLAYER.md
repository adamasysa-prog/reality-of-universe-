# Multiplayer - Realities of Universe (do 5 graczy)

Gra na Netlify to statyczny eksport webowy, więc nie może hostować serwera.
Multiplayer działa tak: **gra (Netlify)** <-> **mały serwer WebSocket** (folder `server/`).
Wersja webowa obsługuje tylko WebSocket, więc adres musi być `wss://...` (HTTPS).

## 1. Serwer
Lokalnie (test):

    cd server
    npm install
    npm start          # ws://localhost:8080

W internecie (np. Render.com, darmowy plan):
1. Wrzuć repo na GitHub.
2. Render -> New -> Blueprint -> wskaż repo (plik `render.yaml` ustawia wszystko).
3. Dostaniesz adres `https://rou-multiplayer.onrender.com`; w grze wpisz
   `wss://rou-multiplayer.onrender.com`.
   (Darmowy plan usypia się po bezczynności - pierwsze połączenie może trwać ok. minutę.)

Alternatywy: Fly.io, Railway, własny VPS (`docker build -t rou server && docker run -p 8080:8080 rou`,
za reverse proxy z certyfikatem TLS, np. Caddy).

Opcjonalne zmienne: `MAX_PLAYERS` (domyślnie 5), `ALLOWED_ORIGINS`
(np. `https://twoja-gra.netlify.app`, puste = każdy).

## 2. Gra
W menu wyboru zapisu wpisz adres serwera i swoją nazwę, potem kliknij GRAJ.
Puste pole adresu = gra solo, jak dotychczas. Adres i nazwa zapamiętują się.

## Co jest synchronizowane
Pozycja, obrót i nazwa każdego gracza (statek w locie, astronauta pieszo).
Inni gracze widoczni są tylko w tej samej "przestrzeni": kosmos, mgławica Oriona
albo ta sama planeta/księżyc na powierzchni. Postęp (kule, pieniądze, zapis)
pozostaje lokalny dla każdego gracza. Nie ma synchronizacji bossa ani odłamków.
Szósty gracz dostaje komunikat "serwer pełny".

## Uwagi
- Serwer jest relayem: waliduje i ogranicza komunikaty, ale gracze sami podają swoją pozycję (bez anty-cheatu).
- Po zmianie `main.gd` wyeksportuj grę ponownie i wgraj na Netlify.
