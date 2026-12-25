# REQUIREMENTS.md — Pracownia Raglanu 3D

## Silnik obliczeniowy (ENG)
- **ENG-01:** Obsługa 3 typów wyrobów: `cardigan` (płaski ze zintegrowaną plisą), `pullover` (w okrążeniach), `hat` (czapka raglanowa 4 kliny z negative ease 5–10% i zbieżnością denka do 8–12 o.).
- **ENG-02:** Dwa tryby wymiarowania: `dimensions` (wymiary docelowe w cm) oraz `normalize` (normalizacja wzoru książkowego np. `13×20` do próbki po praniu `18×24`).
- **ENG-03:** Katalog 9 ściegów (`checkerboard`, `stockinette`, `double_moss`, `single_moss`, `cables`, `garter`, `rib_1x1`, `rib_2x2`, `rib_3x2`) z kompensacją `α_w` (szerokość, np. warkocze `0.78` + `cableFlare`) i `α_h` (kompresja pionowa, np. plisa francuska `1.18` z rzędami wyrównującymi co ~10 cm).
- **ENG-04:** Reguła anty-„komin”: rozliczanie zakładki plis (`N_cast_on = N_effective + N_overlap`) i dodawania `M1R`/`M1L` aktywne już od 1. rzędu GSR.
- **ENG-05:** Wybór geometrii linii raglanu: `straightCyclic` (domyślny, równomierny cykl Bresenhama → prosta linia) oraz `curvedCompound` (2-fazowe nachylenie *S-curve*).
- **ENG-06:** Fazowanie pionowe (`ΔR ≡ 0 mod H_motif`, gładki rękaw podczas GSR) i poziome (symetria pleców `(2m+1)W`, mostek pod pachą `mod 2W` lub bezszwowa 2-oczkowa ścieżka boczna).
- **ENG-07:** 100% rozwinięty polski opis rzędów (ZERO skrótów `(3p, 3l) × 3` / `(2P 2L)4`), alerty inline na górze rzędu, bezszwowy podział na 3 obwody oraz opcjonalny podwójny mankiet łączony na drutach (0 szycia).
- **ENG-08:** 7 automatycznych niezmienników kontroli jakości oraz `diagnoseRow(...)` (wykrywanie przesuniętego markera, narzutu/rozwarstwionego moheru, nadmiarowego `M1`, pominiętego odpoczynku rękawów, niezamkniętej dziurki).

## Wizualizacja 3D i 2D (VIZ)
- **VIZ-01:** Interaktywny model 3D (`CustomPainter` + orbita dotykowa/myszą + zoom + 4 presety kamery: Przód, Tył/Kark, Bok/Raglan, Góra/Dekolt).
- **VIZ-02:** Parametryczna geometria superelips: wyraźne podniesienie karku, symulacja błędu „komin” (`unIncreasedNeckRows > 6`), prosta vs *S-curve* linia raglanu, nakładane plisy z guzikami 3D, opcjonalna stójka z patką na bok, kieszenie bomberkowe, podwójny mankiet oraz czapka raglanowa.
- **VIZ-03:** Cieniowanie kierunkowe + poświata Fresnela dla moheru (halo), tryb X-Ray stref konstrukcyjnych z legendą.
- **VIZ-04:** Podświetlanie aktywnego rzędu na modelu 3D (`activeRowProgress`).
- **VIZ-05:** Responsywny schemat krawiecki 2D (`CustomPainter`) z wymiarami w cm, liczbami oczek, podniesieniem karku i mostkiem pod pachą (oraz rzutem 4 klinów dla czapki).

## Interfejs i UX „Zero Prucia” (UX)
- **UX-01:** 100% po polsku, ciepły minimalistyczny styl pracowni dziewiarskiej (jasny i ciemny motyw), bez żargonu chmurowego w UI.
- **UX-02:** Responsywny układ PWA: `NavigationBar` na telefonie (`< 768px`), szyna/górna nawigacja na tablecie i desktopie, pola dotykowe min. `48px`.
- **UX-03:** 3 gotowe presety (kardigan turkus+moher wg beżowego swetra, sweter warkoczowy, czapka raglanowa).
- **UX-04:** Interaktywna lista rzędów z checkboxami (`SharedPreferences` lokalnie + Firestore po zalogowaniu), filtrami faz, przełącznikiem Karczek/Rękawy i podświetlaniem tokenów.
- **UX-05:** Dedykowany Weryfikator Oczek z proporcjonalnym paskiem 11 stref i przyciskami demo (Rząd 27, przesunięty marker).
- **UX-06:** Manifest PWA (`web/manifest.json` + `web/index.html`) gotowy do instalacji na ekranie głównym telefonu/tabletu.

## Firebase i Bezpieczeństwo (FB)
- **FB-01:** Logowanie Google (`signInWithPopup` na Web, bez zawieszeń DWDS).
- **FB-02:** Biała lista kont `allowed_users/{emailLower}` zarządzana z poziomu aplikacji wyłącznie przez administratora (`bartosz.jankiewicz@gmail.com`).
- **FB-03:** Synchronizacja zapisanych projektów i postępu rzędów w Cloud Firestore (`knitting_projects/{projectId}`, filtrowane po `ownerId == user.uid`).
- **FB-04:** Restrykcyjne reguły `firestore.rules` (wygenerowane przez `firestore-rules-author` i zaudytowane na ≥ 4/5): default deny, brak publicznych odczytów/zapisów, walidacja schematu i limitów rozmiarów, weryfikacja `email_verified == true`.
- **FB-05:** Klasyczny Firebase Hosting (`firebase.json`, `.firebaserc` → `pracownia-raglanu-4827.web.app`).

## Asystent AI Gemini (AI)
- **AI-01:** Integracja `firebase_ai` (`FirebaseAI.googleAI()`), model `gemini-4-hydrogen` z fallbackiem `gemini-3.8-flash`.
- **AI-02:** Odczyt parametrów ze zdjęć (etykieta włóczki, wzór książkowy, zmierzony sweter) do ustrukturyzowanego JSON → walidacja i przeliczenie przez deterministyczny `RaglanEngine`.
- **AI-03:** Czat dziewiarski osadzony w dokładnym stanie bieżącego projektu (`CompiledPattern`), dostępny wyłącznie dla zatwierdzonych użytkowników.

## Wielowzorowość i lista wzorów (PAT — Faza 5)
- **PAT-01:** Możliwość tworzenia wielu niezależnych wzorów z własną nazwą (`1..120` znaków) oraz pełnym zestawem parametrów zapisywanych w bazie Firebase (`knitting_projects` z istniejącymi regułami `firestore.rules`).
- **PAT-02:** Na starcie aplikacji po zalogowaniu automatycznie otwiera się ostatnio otwarty wzór użytkownika (zapamiętany per UID lub najnowszy z bazy); pierwszy start na pustym koncie zapisuje wzór startowy w bazie.
- **PAT-03:** Ekran **Lista wzorów** wyświetla dla każdego wzoru: nazwę, datę utworzenia, postęp (liczba skończonych rzędów z łącznej liczby rzędów) oraz datę ostatniej zmiany (zmiana parametrów lub ostatni ukończony rząd).
- **PAT-04:** Automatyczny zapis (debounce `800 ms` dla parametrów/nazwy, `350 ms` dla rzędów) oraz akcje na liście: Otwórz, Zmień nazwę, Duplikuj, Usuń i Wróć do aktualnego wzoru.
- **PAT-05:** Dostęp do listy wzorów i zapisów w bazie wymaga zalogowania przez Google (i obecności na liście uprawnionych).
- **PAT-06:** Bez logowania użytkowniczka może swobodnie tworzyć, nazywać i przeliczać wzór oraz korzystać z podglądu 3D/2D, instrukcji i weryfikatora w pamięci — nic nie zapisuje się do bazy ani do `SharedPreferences`.
