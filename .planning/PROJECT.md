# Pracownia Raglanu 3D — PROJECT.md

## Wizja projektu
Samodzielna aplikacja internetowa **Flutter Web / PWA** dla **Małgosi** (bez konieczności korzystania z Antigravity), hostowana na klasycznym **Firebase Hosting** w projekcie **`pracownia-raglanu-4827`**. Łączy:
1. **Deterministyczny silnik matematyczny** (port 1:1 z `raglan-studio/engine/raglan_engine.py` do Dart) — eliminuje błędy arytmetyki LLM, rozjeżdżanie wzoru w rzędach skróconych, „komin” na dekolcie i spóźnione przypisy.
2. **Interaktywną wizualizację 3D i schemat krawiecki 2D** — podgląd proporcji swetra, kardiganu lub czapki raglanowej (łącznie z opcją porównania prostej linii cyklicznej Bresenhama z 2-fazowym łukiem *S-curve*).
3. **Instrukcję krok po kroku („Zero Prucia”)** — 100% rozwinięty zapis po polsku bez skrótów typu `(3p, 3l) × 3`, z alertami na górze każdego rzędu i synchronizacją postępu w chmurze.
4. **Weryfikator oczek i Detektywa błędów** — diagnoza rozbieżności (np. `+1 o.` na lewym przodzie, przesunięty marker) z naprawą bez prucia.
5. **Asystenta AI Gemini (Firebase AI Logic)** — odczyt wzorów/etykiet włóczek ze zdjęć oraz czat dziewiarski zasilany kontekstem bieżącego projektu, zabezpieczony **logowaniem Google i białą listą kont (`allowed_users`)** z konta administratora (`bartosz.jankiewicz@gmail.com`).

## Kluczowe decyzje architektoniczne
- **Projekt GCP/Firebase:** `pracownia-raglanu-4827` (`[BYOP Mode]`, klasyczny Firebase Hosting `.web.app`).
- **Platforma:** responsywny Flutter Web / PWA (telefon, tablet, desktop) z instalacją na ekranie głównym.
- **Model dostępu:** kalkulator, 3D, 2D, instrukcje i weryfikator działają natychmiast bez ściany logowania; zapis projektów w Firestore i wywołania Gemini AI (`firebase_ai`) wymagają logowania Google oraz obecności na zatwierdzonej liście (`bartosz.jankiewicz@gmail.com` lub `allowed_users/{emailLower}`).
- **Konstrukcja dziewiarska:** bezszwowy podział po karczku na 3 obwody (1 korpus + 2 rękawy w okrążeniach); domyślnie prosta linia raglanu (równomierny rozkład cykliczny Bresenhama) z opcjonalnym przełącznikiem `curvedCompound` (*S-curve*); opcjonalny podwójny mankiet łączony bezszwowo na drutach (0 szycia).
- **Wersja modelu LLM:** `gemini-4-hydrogen` (z fallbackiem `gemini-3.8-flash`) przez `FirebaseAI.googleAI()` (wewnętrznie powiązane z `FirebaseAuth` domyślnej aplikacji).

## Zwalidowane możliwości — Faza 5 (`PAT-01..PAT-06`, `D-01..D-12`)
- ✓ **Wielowzorowość w Firestore (`PAT-01`, `D-01`, `D-04`):** niezależne wzory w `knitting_projects` z ID `wzor_<timestamp>_<hex>`, nazwą (`1..120` znaków UTF-16) i niezmienionymi regułami `firestore.rules` (audyt 5/5); seed pustego konta obejmuje wyłącznie kardigan Małgosi (`wife_turquoise_cardigan`), bez kart presetów w `TabSetupView` (przy zachowaniu `builtInPresets` w silniku).
- ✓ **Automatyczny start i `Lista wzorów` (`PAT-02`, `PAT-03`, `D-09`, `D-10`, `D-11`, `D-12`):** odtwarzanie ostatniego wzoru (`pracownia_last_project_<uid>`), prosta lista sortowana malejąco po `updatedAt ?? createdAt` (nazwa, daty, `Ukończone rzędy: {done} z {total}`, akcje Otwórz / Zmień nazwę / Duplikuj / Usuń), dialog `+ Nowy wzór` (3 neutralne typy lub kopia bieżącego), duplikacja z `0%` postępu oraz inteligentne otwarcie (`Instrukcja` + auto-scroll do pierwszego nieukończonego rzędu lub `Projekt` przy `0%`).
- ✓ **100% debounced auto-save i ochrona postępu (`PAT-04`, `D-05`, `D-06`):** automatyczny zapis bez ręcznego przycisku (`800 ms` parametry/nazwa, `350 ms` rzędy) ze zserializowaną kolejką `_flushBeforeTransition` i niemutowalnymi migawkami danych; zmiany strukturalne lub patch AI przy `completedRowsCount > 0` otwierają 3-opcyjny dialog ochrony postępu (kopia `0%` / reset postępu / pozostaw bez zmian).
- ✓ **Spójna blokada dostępu i czysty tryb gościa (`PAT-05`, `PAT-06`, `D-02`, `D-03`, `D-07`, `D-08`):** współdzielony `UnauthorizedAccessPanel` (`bartosz.jankiewicz@gmail.com` z `mailto:`/kopiowaniem i `Wyloguj`) na 4 ekranach dla kont spoza `allowed_users`; czysty tryb gościa w RAM (`0` zapisów do Firestore i `SharedPreferences`) z dialogiem wyboru po zalogowaniu (`D-07`) oraz pełnym resetem stanu RAM/czatu/weryfikatora po `Wyloguj` (`D-08`).

## Poza zakresem (odroczone)
- Historia zmian wzoru / cofanie (`undo`) — odroczone poza Milestone `v1.0`.

---
*Last updated: 2026-12-26 after Phase 5*
