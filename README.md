# REALITIES OF UNIVERSE – Space Simulator (Godot 4.x)

Gra kosmiczna o zbieraniu miniatur ciał niebieskich w Układzie Słonecznym.
Cały świat (planety, baza, postacie, interfejs, shadery, efekty) jest budowany **z kodu** w jednym skrypcie `main.gd`
(`extends Node3D`, ok. 12 900 linii). Nie ma żadnych zewnętrznych assetów, tekstur ani modeli.

> Uwaga: kod był pisany i edytowany bez uruchamiania w Godocie. Jeśli przy pierwszym uruchomieniu pojawi się błąd
> parsera lub wykonania, podaj numer linii i treść komunikatu – to zwykle jedna drobna poprawka.

---

## 1. Jak uruchomić

1. Godot **4.x** (zalecane 4.2 lub nowszy, renderer **Forward+**: dużo świateł i ciężkie shadery proceduralne).
2. Nowy projekt → nowa scena 3D → korzeń typu **Node3D** o nazwie `Main`.
3. Do korzenia dołącz skrypt `main.gd` (nie dodawaj innych węzłów, wszystko tworzy `_ready()`).
4. Zapisz scenę (np. `main.tscn`) i ustaw ją jako główną (F6 / Project Settings → Application → Run → Main Scene).
5. Uruchom (F5). Pojawi się menu z 5 oknami zapisu.

Zalecane ustawienia projektu:
- Display → Window → Size: 1920×1080, Stretch → Mode `canvas_items`, Aspect `keep` (interfejs skaluje się z oknem).
- Pełny ekran: w grze **F11**. Gra uruchomiona w zakładce *Game* edytora (Godot 4.4+) nie przejdzie na pełny ekran,
  wyłącz osadzanie gry (*Embed Game on Next Play*) albo uruchom wyeksportowaną grę.
- Klawisze są tworzone w kodzie (`_setup_input`), nie trzeba ich dodawać w Input Map.

Zapisy i ustawienia (folder `user://`):
- `save_1.cfg` … `save_5.cfg`: postęp w oknach zapisu (`ConfigFile`, sekcja `progress`).
- `settings.cfg`: ustawienia globalne (czułość myszy, podpowiedzi), sekcja `settings`.
- `progress.cfg`: stary zapis (jest automatycznie migrowany do okna 1).

---

## 2. Sterowanie (klawisz **H** w grze pokazuje je wszystkie)

Na pieszo: `W A S D` ruch, `Shift` bieg, `Spacja` skok, mysz kamera, `E` interakcja, `LPM` kilof (na powierzchni planet).
W locie: mysz kierunek, `W/S` ciąg, `X` stop, `A/D` boki, `Spacja/Ctrl` góra/dół, `Q/E` przechył, `Shift` hiper,
`Tab` następny cel, `L` lądowanie, `B` powrót do bazy, `LPM` lub `F` blaster (w Mgławicy Oriona).
Teleskop: mysz obraca niebo, kółko lub strzałki góra/dół zoom, strzałki lewo/prawo lub `Tab` następny gwiazdozbiór,
`V` widok okular/szeroki, `Q`/`E` wyjście.
Ogólne: `H` pomoc i ustawienia, `Esc` zwolnij/przechwyć mysz, `F10` menu i zapis, `F11` pełny ekran.

---

## 3. Pętla gry

1. W bazie na Ziemi rozmawiasz z kapitanem Adamem, wsiadasz do rakiety (E przy rakiecie), start z odliczaniem i autopilotem.
2. Lecisz między ciałami (`Tab` wybiera cel, znacznik pokazuje kierunek i odległość).
3. Kule ciał, na których nie da się lądować (Słońce, Ziemia, Jowisz, Saturn, Uran, Neptun), zbierasz w locie, lecąc w kulę; kule pozostałych planet i księżyców trzeba **wylądować i wykopać** kilofem (detektor pokazuje kierunek).
4. Odłamki (kryształy) dają pieniądze. Odłamki na powierzchni i kule dają też bonusy.
5. Wracasz do bazy (`B`), stawiasz kule na stojaku (E przy stojaku). Gdy wszystkie są na stojaku, dostajesz **przepustkę VIP** (UFO + Planeta X).
6. Za pieniądze: statki w stoczni, ulepszenia u mechanika Wojtka.
7. Poza głównym wątkiem: Mgławica Oriona (boss Cyklop, kryształy, blaster), gwiazdozbiór Oriona (7 gwiazd ze strażnikami),
   Makemake (kapitan Tymon, blaster Mk II), teleskop (15 gwiazdozbiorów do obserwacji).

---

## 4. Świat i układ współrzędnych

Jednostka świata = metr gry. Świat jest silnie skompresowany względem rzeczywistości (patrz sekcja 8: skala w betametrach).

| Obiekt | Położenie / opis |
|---|---|
| Baza (płyta betonowa) | wokół (0,0,0), płyta ±60 m (`SLAB_HALF`), z 4 podjazdami i terenem z trawą (`GROUND_PATCH_RADIUS` 520 m) |
| Rakieta / platforma startowa | (0,0,0) |
| Kapitan Adam | (-4,0,27) |
| Stojak na miniatury | środek (0,0,36) |
| Stocznia | (10,0,8) |
| Warsztat Wojtka (budynek, wchodzi się) | środek (32,0,-8), rozmiar 14×4,5×10, wejście od zachodu |
| Teleskop | (-10,0,10) |
| Hologram Oriona nad bazą | (0,9.2,19) |
| Ziemia | środek (0,-1800,0), promień 1800 m (`EARTH_RADIUS`) |
| Teleport do Mgławicy | pierścień (0,1200,-2600) |
| Mgławica Oriona | środek (0,40000,480000) |
| Powierzchnie planet (świat lądowania) | (0,0,-60000) |

Kamera daleka: 700 000 m (`CAMERA_FAR`). Gwiazdy tła są na 300 km i podążają za kamerą.

### Ciała niebieskie (35 w kodzie, 34 liczą się do stojaka)
Słońce, Merkury, Wenus, Ziemia, Księżyc, Mars (Fobos, Deimos), Ceres, Jowisz (Io, Europa, Ganimedes, Kallisto),
Saturn (Mimas, Enceladus, Tetyda, Dione, Rea, Tytan, Japet), Uran (Miranda, Ariel, Umbriel, Tytania, Oberon),
Neptun (Proteusz, Tryton), Pluton (Charon), **Makemake**, oraz sekretna **Planeta X** (nie liczy się do 34).
Nie wszystkie są lądowalne: Słońce, Ziemia, Jowisz, Saturn, Uran i Neptun są tylko do zbierania w locie.

---

## 5. Statki, ekonomia, postacie

Statki (`_define_ships`, prędkości w m/s gry; hiper zawiera `HYPER_BONUS` 300):

| Statek | Cena | Lot | Hiper | Boki | Zasięg zbierania |
|---|---|---|---|---|---|
| ROU-01 | 0 | 90 | 1000 | 40 | 45 m |
| ROU-02 | 1500 | 130 | 1300 | 55 | 70 m |
| ROU-03 | 3500 | 180 | 1900 | 75 | 110 m |
| UFO (tylko VIP) | 10000 | 3000 | 15000 | 300 | 250 m |

Ulepszenia (warsztat Wojtka): pierwsze $300, każde kolejne o $100 więcej, +50 do prędkości lotu i hipera, maks. 25 na statek.
Blaster: podstawowy 12 obr. / 0,14 s; Mk II (od kapitana Tymona) ×1,75 obrażeń i szybszy.

Postacie:
- **Kapitan Adam** (baza): wprowadza zadanie, mówi o betametrach, teleskopie i Tymonie.
- **Mechanik Wojtek** (warsztat): ulepszenia (klawisze 1–4 wybierają statek).
- **Kapitan Tymon** (powierzchnia Makemake): daje blaster Mk II w pierwszej rozmowie.

---

## 6. Mgławica Oriona i gwiazdozbiór

- Wejście przez pierścień teleportu nad bazą (lot przez środek). Po wejściu dostajesz blaster.
- **Cyklop**: 3000 HP, oko jest słabym punktem (x3), 3 fazy, ataki: celny strzał, wachlarz, seria, pociski naprowadzające
  (można je zestrzelić). Odradza się przy każdym wejściu. Nagroda $3000, odblokowuje gwiazdozbiór Oriona.
- **Gwiazdozbiór Oriona**: 7 najjaśniejszych gwiazd (Betelgeza, Bellatriks, Alnitak, Alnilam, Mintaka, Saiph, Rigel) w prawdziwym układzie 3D
  (kierunek z nieba RA/Dec, odległość w latach świetlnych, skala 30 m na rok świetlny, początek w portalu).
  Każdą gwiazdę strzeże wróg (HP 200–720; Betelgeza i Rigel to elity). Pokonaj strażnika, potem wleć w gwiazdę.
  Nagrody: $300 za gwiazdę, $5000 za cały gwiazdozbiór. Hologram nad bazą pokazuje postęp.

---

## 7. Teleskop i interfejs

- **Teleskop**: widok nieba z projekcją gnomoniczną, 15 gwiazdozbiorów (prawdziwe RA/Dec i jasności), 3 obiekty głębokiego nieba,
  ~3200 gwiazd tła, licznik obserwacji zapisywany w slocie. Napisy skalują się z oknem, `V` przełącza widok szeroki.
- **HUD**: górna karta (statek i liczba kul z paskiem), na dole status i podpowiedzi. Klawisz **H**: okno z zakładkami
  Sterowanie / Misje / Cele / Ustawienia (czułość myszy, podpowiedzi lotu, pełny ekran). Gra jest wtedy wstrzymana.

---

## 8. Realna skala odległości (betametr)

Jednostka **Bm = betametr = 1000 km** (tak ją zdefiniował autor gry; w SI to megametr). Geometria świata nie zmienia się:
odległości i prędkości na ekranie są **tylko przeliczane** na realne wartości tym samym współczynnikiem, więc **czas lotu jest taki sam**.
Przeliczenie (`_build_real_scale`, `REAL_BODIES`): przy powierzchni ciała według jego prawdziwego rozmiaru, dalej tak, by odległość od Ziemi
była prawdziwa. Prędkości w HUD mają w nawiasie wartość w Bm/s (w mgławicy w latach świetlnych na sekundę).

---

## 9. Architektura kodu (`main.gd`)

Kolejność sekcji w pliku (nagłówki `# ====`): USTAWIENIA / SHADERY / ZMIENNE → URUCHOMIENIE (`_ready`) → STEROWANIE →
MATERIAŁY → ŚRODOWISKO → UKŁAD SŁONECZNY (definicje i tworzenie ciał) → BAZA → TEREN (podjazdy, trawa) → RAKIETA → STOJAK →
KAPITAN ADAM → ASTRONAUTA → KAMERY → INTERFEJS → GWIAZDY → REALNA SKALA → INTERAKCJA → KULE I ZAPIS → CELE (znacznik) → ROZMOWA →
ODLICZANIE I START → LOT → POWRÓT → RUCH ASTRONAUTY → ŚWIAT/HUD → STATKI I STOCZNIA → WARSZTAT → GWIAZDOZBIÓR ORIONA →
KAPITAN TYMON → TELESKOP → POMOC (H) → POWIERZCHNIE → MENU I ZAPISY → PODPISY CIAŁ → PLANETA X I VIP → UFO →
TELEPORT → MGŁAWICA → BOSS → GŁÓWNA PĘTLA (`_process`, `_physics_process`).

**Maszyna stanów** (`enum State`): IDLE, COUNTDOWN, LIFTOFF, FLYING, RETURNING, TALKING, SHOP, LANDING, SURFACE, WARP, WORKSHOP, TYMON, TELESCOPE.
Wejście obsługuje `_unhandled_input` (łańcuch `if/elif` po stanach). Dane ciał to słowniki (`bodies`, `ships`, `orion_stars`), nie klasy.

Główne mechanizmy:
- **Lot**: limit prędkości zależny od wysokości nad ciałem (`nearest_surface * 0.35`), kolizje z podkrokami, dynamiczny `near` kamery.
- **Planety**: shader proceduralny (`PLANET_SHADER`), atmosfery, pierścienie, księżyce na orbitach, światło słoneczne liczone od kamery.
- **Powierzchnie**: osobny świat w (0,0,-60000) budowany przy lądowaniu (detektor kuli, kilof, odłamki, mnożnik grawitacji).
- **Walka**: pociski gracza i wrogów w `bolts` / `boss_shots`, trafienia segment-sfera, efekty `_spawn_burst`.
- **Zapis**: `_save_progress` / `_load_progress` (5 slotów + autosave co 60 s), ustawienia osobno w `settings.cfg`.

Pola zapisu (`save_N.cfg`, sekcja `progress`): collected, placed, talked, money, owned, equipped, upgrades, orion_unlocked,
orion_rewarded, orion_claimed, blaster_level, observed, vip, playtime, saved_at.

Najważniejsze stałe do strojenia (początek pliku): `WALK_SPEED`, `HYPER_BONUS`, `ORB_BONUS`, `NEBULA_SHARD_VALUE`, `BOSS_MAX_HP`, `BOSS_REWARD`,
`BLASTER_COOLDOWN`, `BOLT_DAMAGE`, `UPGRADE_*`, `MAX_UPGRADES`, `ORION_SCALE_LY`, `ORION_*_REWARD`, `GUARD_AGGRO`, `GRASS_*`, `AUTOSAVE_INTERVAL`.

---

## 10. Jak bezpiecznie rozwijać kod

- Zmieniaj małe fragmenty; przy dodawaniu funkcji trzymaj sekcje z nagłówkami `# ====`.
- Nowe ciało niebieskie: dopisz `_def(...)` w `_define_bodies()` oraz wpis w `REAL_BODIES` (inaczej `_build_real_scale` zgłosi błąd).
- Nowy statek: wpis w `_define_ships()` (i tablicach `owned`/`upgrades`, które muszą mieć tyle samo elementów).
- Nowy stan: dodaj do `enum State`, do `match` w `_process` oraz do łańcucha w `_unhandled_input`.
- Zapis: nowe pola dopisuj w `_save_progress` i `_load_progress` z wartością domyślną (stare zapisy muszą działać).
- Po większej zmianie sprawdź, czy nie ma zduplikowanych nazw funkcji i czy każde wywołanie `_nazwa(` ma definicję.

---

## 11. Znane ograniczenia i pomysły

- Plik jest bardzo duży; naturalny następny krok to podział na moduły (shadery do plików `.gdshader`, dane ciał do zasobów, zapis, boss, UI).
- Shadery proceduralne są ciężkie (krater/fbm na całej powierzchni); na słabszych kartach warto zmniejszyć liczbę oktaw.
- Moje sprawdzenia były statyczne (brak duplikatów funkcji, brak niezdefiniowanych wywołań), nie testowałem w uruchomionym Godocie.
- Pomysły: nagrody za obserwacje w teleskopie, więcej gwiazdozbiorów, cel w misjach na Planecie X, dźwięk i muzyka, kontrolery.

## Multiplayer
Do 5 graczy przez serwer WebSocket - patrz `MULTIPLAYER.md` (serwer w folderze `server/`).
