# Roadmap: Pracownia Raglanu 3D

## Overview

Aplikacja Flutter Web / PWA dla Małgosi (`https://pracownia-raglanu-4827.web.app`), łącząca deterministyczny silnik matematyczny raglanu, wizualizację 3D/2D, rozwinięte instrukcje krok po kroku bez skrótów, weryfikator oczek, bazę Firebase Firestore z logowaniem Google oraz asystenta Gemini AI.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

- [x] **Phase 1: Silnik deterministyczny w Dart + testy jednostkowe** - Port 1:1 logiki raglanowej, styl linii `straightCyclic`/`curvedCompound`, bezszwowy podział i testy jednostkowe.
- [x] **Phase 2: Wizualizacja 3D, Wykrój 2D i responsywny UI (Flutter Web/PWA)** - Interaktywny mesh 3D, schemat krawiecki 2D, 4 zakładki po polsku i manifest PWA.
- [x] **Phase 3: Warstwa Firebase, AI Logic i reguły bezpieczeństwa** - Auth Google + allowlist, Firestore CRUD, integracja `firebase_ai` oraz `firestore.rules` (audyt 5/5).
- [x] **Phase 4: Provisioning chmury i wdrożenie live** - Konfiguracja `pracownia-raglanu-4827`, AI Logic, release reguł i pierwszy deploy na Firebase Hosting.
- [x] **Phase 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie** - Wiele nazwanych wzorów w Firestore, lista wzorów, auto-zapis i tryb gościa (wstępny prototyp wdrożony na live; oczekuje na `discuss-phase` / korektę wg Open GSD). (completed 2026-12-26)

## Phase Details

### Phase 1: Silnik deterministyczny w Dart + testy jednostkowe
**Goal**: Dostarczenie deterministycznego silnika obliczeniowego w Dart (port 1:1 z `raglan-studio/engine/raglan_engine.py`) wraz z pełnymi testami jednostkowymi.
**Depends on**: Nothing (first phase)
**Requirements**: [ENG-01, ENG-02, ENG-03, ENG-04, ENG-05, ENG-06, ENG-07, ENG-08]
**Success Criteria** (what must be TRUE):
  1. Silnik obsługuje `cardigan`, `pullover`, `hat` oraz tryby `dimensions` i `normalize`.
  2. Parametr `RaglanLineStyle` obsługuje `straightCyclic` (domyślny) i `curvedCompound`.
  3. Podział po karczku na 3 obwody jest bezszwowy, a podwójny mankiet łączy się na drutach.
  4. `flutter test` dla `test/raglan_engine_test.dart` przechodzi w 100%.
**Plans**: Completed in v1.0 baseline (pre-git)

### Phase 2: Wizualizacja 3D, Wykrój 2D i responsywny UI (Flutter Web/PWA)
**Goal**: Stworzenie responsywnego interfejsu Flutter Web/PWA po polsku z wizualizacją 3D, schematem 2D i instrukcjami krok po kroku.
**Depends on**: Phase 1
**Requirements**: [VIZ-01, VIZ-02, VIZ-03, VIZ-04, VIZ-05, UX-01, UX-02, UX-03, UX-04, UX-05, UX-06]
**Success Criteria** (what must be TRUE):
  1. `lib/visualizer/garment_3d_view.dart` renderuje interaktywny model 3D (Fresnel moher halo, X-Ray, aktywny rząd, prosta vs *S-curve* linia raglanu).
  2. `lib/visualizer/schematic_2d_view.dart` rysuje responsywny schemat krawiecki 2D (oraz rzut czapki).
  3. UI ma 4 zakładki po polsku, jasny/ciemny motyw i `SharedPreferences` dla postępu.
  4. Manifest PWA jest skonfigurowany w `web/manifest.json` i `web/index.html`.
**Plans**: Completed in v1.0 baseline (pre-git)

### Phase 3: Warstwa Firebase, AI Logic i reguły bezpieczeństwa
**Goal**: Integracja usług Firebase Auth, Cloud Firestore, Firebase AI Logic oraz bezpiecznych reguł `firestore.rules`.
**Depends on**: Phase 2
**Requirements**: [FB-01, FB-02, FB-03, FB-04, AI-01, AI-02, AI-03]
**Success Criteria** (what must be TRUE):
  1. Logowanie Google działa z białą listą `allowed_users/{emailLower}` zarządzaną przez admina.
  2. `CloudProjectsService` wykonuje CRUD na dokumentach izolowanych po `ownerId` i prefiksie UID.
  3. `GeminiKnittingService` obsługuje odczyt zdjęć do JSON i czat z kontekstem wzoru.
  4. `firestore.rules` (autorstwo: `firestore-rules-author`) uzyskały audyt ≥ 4/5 (uzyskano 5/5, 81/81 testów emulatora).
**Plans**: Completed in v1.0 baseline (pre-git)

### Phase 4: Provisioning chmury i wdrożenie live
**Goal**: Provisioning środowiska chmurowego `pracownia-raglanu-4827` i wdrożenie produkcyjne aplikacji na Firebase Hosting.
**Depends on**: Phase 3
**Requirements**: [FB-05]
**Success Criteria** (what must be TRUE):
  1. API Firebase/Firestore/Auth/AI Logic są włączone w `pracownia-raglanu-4827` z aktywnymi rozliczeniami.
  2. Aplikacja Web, baza Firestore `pracownia-raglanu-db` oraz Google Sign-In są skonfigurowane.
  3. Firebase AI Logic ma ustawione `security.auth-only = true`, a `firestore.rules` są wdrożone.
  4. `https://pracownia-raglanu-4827.web.app` odpowiada HTTP 200.
**Plans**: Completed in v1.0 baseline (pre-git)

### Phase 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie
**Goal**: Obsługa wielu nazwanych wzorów zapisywanych w Cloud Firestore, ekran listy wzorów, otwieranie ostatniego wzoru na starcie oraz czysty tryb gościa bez zapisu. (Uwaga: wstępny prototyp został już wdrożony na live; faza pozostaje otwarta w ROADMAP.md do czasu przejścia `discuss-phase` i ewentualnej korekty wg Open GSD.)
**Depends on**: Phase 4
**Requirements**: [PAT-01, PAT-02, PAT-03, PAT-04, PAT-05, PAT-06]
**Success Criteria** (what must be TRUE):
  1. Wiele niezależnych wzorów w `knitting_projects` z unikalnym ID (`wzor_<timestamp>_<hex>`), nazwą i pełną konfiguracją.
  2. Automatyczne otwieranie ostatnio otwartego wzoru na starcie (`pracownia_last_project_<uid>`).
  3. Ekran **Lista wzorów** pokazuje nazwę, datę utworzenia, postęp (ukończone rzędy), datę ostatniej zmiany oraz akcje: Otwórz, Zmień nazwę, Duplikuj, Usuń.
  4. Debounced auto-save po zmianie parametrów (`800 ms`) i odznaczeniu rzędów (`350 ms`) z natychmiastowym zapisem przy zmianie ekranu.
  5. Pełna praca w trybie gościa w pamięci bez zapisu do bazy i pamięci lokalnej.
  6. Testy widgetowe/jednostkowe, build produkcyjny Web i wdrożenie live przechodzą po uzgodnieniu `05-CONTEXT.md`.
**Plans**: 3/3 plans complete

Plans:
**Wave 1**
- [x] 05-01-PLAN.md — Wave 1: `url_launcher: ^6.3.3`, współdzielony `UnauthorizedAccessPanel` (`D-03`), helpery domenowe (`D-06`, `D-09`, `D-10`, `D-11`) z zachowaniem `builtInPresets` (`D-04`) i testy jednostkowe

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 05-02-PLAN.md — Wave 2: Utwardzenie `CloudProjectsService`, aktualizacja `PatternsListView`, `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView` oraz orkiestracja DI/auto-save/dialogów w `StudioShell` (`D-01..D-12`)

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 05-03-PLAN.md — Wave 3: Aktualizacja `test/widget_test.dart`, nowa suita `test/phase5_flows_test.dart`, build `web --release` (`pracownia-raglanu-db`), deploy wyłącznie Firebase Hosting i `checkpoint:human-verify`
