---
phase: 05-wielowzorowosc-i-lista-wzorow
plan: 03
subsystem: testing-and-deployment
tags: [flutter, testing, firebase-hosting, verification, checkpoint]

# Dependency graph
requires:
  - phase: 05-wielowzorowosc-i-lista-wzorow
    plan: 01
    provides: "UnauthorizedAccessPanel, helpery domenowe Fazy 5 oraz neutralne konfiguracje startowe"
  - phase: 05-wielowzorowosc-i-lista-wzorow
    plan: 02
    provides: "Orkiestracja D-01..D-12 w StudioShell, opcjonalne DI, serializowany auto-save, deferCommit, auto-scroll oraz photoPickerOverride"
provides:
  - "Zaktualizowany test/widget_test.dart dopasowany do D-04 (brak presetów) i D-09 ('Czapka') z zachowaniem PAT-06"
  - "Nowa suita test/phase5_flows_test.dart (11 testów przepływów) z FakeUser, FakeAuthAllowlistService, FakeCloudProjectsService i FakeGeminiKnittingService"
  - "Poprawki UX w StudioShell (ValueKey na TabSetupView) oraz TabStepsView (dynamiczny pomiar wysokości kart w _performAutoScroll)"
  - "Wdrożenie produkcyjne Web (flutter build web --release z databaseId=pracownia-raglanu-db) wyłącznie na Firebase Hosting (https://pracownia-raglanu-4827.web.app, HTTP 200)"
  - "Zatwierdzony przez użytkownika ręczny smoke test live (checkpoint:human-verify -> approved)"
affects: []

# Actuals (#2632) — estimateTokens (chars/4) over realized diff
actuals:
  tokens: 14901
  tasks: 3
  commits: 1
  plan_head_before: 19b60d2f9b61bf287704047e60e47a8b32c185e8
  plan_head_after: eeb5372ce24d09b4e7fd35b7033e0bd50753c8bc

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Deterministyczne testy przepływów StudioShell przez wstrzyknięte FakeUser, FakeAuthAllowlistService, FakeCloudProjectsService (śledzenie maxConcurrentSaves) i FakeGeminiKnittingService"
    - "Kluczowanie TabSetupView przez ValueKey('setup_${_sessionEpoch}_$_activeProjectId'), gwarantujące natychmiastowe odświeżenie TextEditingController po odrzuceniu szkicu gościa (D-07)"
    - "Empiryczny pomiar wysokości i numerów zamontowanych kart w TabStepsView._performAutoScroll przez _sliverListKey z zawężaniem przedziału [minBoundOffset, maxBoundOffset]"

key-files:
  created:
    - test/phase5_flows_test.dart
  modified:
    - test/widget_test.dart
    - lib/ui/studio_shell.dart
    - lib/ui/tab_steps.dart

key-decisions:
  - "D-01 / T-05-08: Wdrożenie wykonano wyłącznie poleceniem firebase deploy --only hosting bez modyfikacji ani ponownego deployu firestore.rules (git diff -- firestore.rules pusty)."
  - "T-05-07: Build produkcyjny flutter build web --release bez flag --dart-define zachował databaseId=pracownia-raglanu-db w build/web/firebase-config.json."
  - "Task 3 (checkpoint:human-verify): Użytkownik zatwierdził ręczny smoke test na https://pracownia-raglanu-4827.web.app odpowiedzią 'approved'."

patterns-established:
  - "Suita test/phase5_flows_test.dart stanowi regresyjny wzorzec testowania współbieżności auto-save, dialogów D-06/D-07/D-09/D-10, resetu sesji D-08 i auto-scrolla D-11 bez zewnętrznych paczek mockujących."

requirements-completed:
  - PAT-01
  - PAT-02
  - PAT-03
  - PAT-04
  - PAT-05
  - PAT-06

coverage:
  - id: D1
    description: "Aktualizacja test/widget_test.dart pod usunięte presety (D-04), nową etykietę 'Czapka' (D-09) i komunikat trybu gościa (PAT-06)"
    requirement: PAT-06
    verification:
      - kind: unit
        ref: "test/widget_test.dart (4/4 testy)"
        status: pass
    human_judgment: false
  - id: D2
    description: "Nowa suita test/phase5_flows_test.dart pokrywająca D-01..D-12 i PAT-01..PAT-06 (brak dostępu, auto-save i serializacja, D-06, async AI patch, D-07, D-08, D-09..D-12)"
    requirement: PAT-04
    verification:
      - kind: unit
        ref: "test/phase5_flows_test.dart (11/11 testów przepływów)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Build produkcyjny flutter build web --release z pracownia-raglanu-db w build/web/firebase-config.json oraz hosting-only deploy bez zmian w firestore.rules (D-01, T-05-07, T-05-08)"
    requirement: PAT-01
    verification:
      - kind: other
        ref: "build/web/firebase-config.json (pracownia-raglanu-db) && https://pracownia-raglanu-4827.web.app (HTTP 200) && git diff -- firestore.rules (pusty)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Ręczny smoke test na żywej aplikacji https://pracownia-raglanu-4827.web.app (checkpoint:human-verify)"
    requirement: PAT-02
    verification:
      - kind: other
        ref: "checkpoint:human-verify Task 3 -> user response: approved"
        status: pass
    human_judgment: false

# Metrics
duration: 1 session + checkpoint pause (approved 2026-12-26)
completed: 2026-12-26
status: complete
---

# Phase 05 Plan 03: Weryfikacja automatyczna, build produkcyjny Web, deploy Hosting i smoke test live Summary

**Dodano 11 testów przepływów Fazy 5 w `test/phase5_flows_test.dart` (łącznie `36/36` testów zielonych i zero uwag `flutter analyze`), usunięto 2 błędy UX w `StudioShell`/`TabStepsView`, wdrożono build produkcyjny Web z `pracownia-raglanu-db` wyłącznie na Firebase Hosting (`HTTP 200`, `firestore.rules` nietknięte) oraz uzyskano zatwierdzenie ręcznego smoke testu live (`approved`).**

## Performance

- **Completed:** 2026-12-26 (commit `eeb5372`: `2026-12-25T22:05:57Z`, zatwierdzenie `Task 3`: `2026-12-26T06:49:55Z`)
- **Tasks:** 3 (2 automatyczne + 1 `checkpoint:human-verify` zatwierdzony)
- **Files modified:** 4 (1 utworzony, 3 zmodyfikowane)
- **Actual diff size:** `4 files changed, 1478 insertions(+), 13 deletions(-)` (`59 604` znaków ≈ `14 901` tokenów `chars/4` względem estymaty `42 000`)

## Accomplishments

- Zaktualizowano `test/widget_test.dart`: zmieniono asercje dla usuniętej sekcji `'Gotowe projekty startowe'` na `findsNothing` (`D-04`), zachowano sprawdzenie trybu gościa (`PAT-06`) oraz zmieniono wybór typu w dialogu `+ Nowy wzór` na `'Czapka'` (`D-09`).
- Utworzono `test/phase5_flows_test.dart` (`1389` linii, zero zewnętrznych zależności mockujących) z klasami `FakeUser`, `FakeAuthAllowlistService`, `FakeCloudProjectsService` oraz `FakeGeminiKnittingService`, pokrywając 11 scenariuszy przepływów dla `D-01..D-12` i `PAT-06`:
  - konto spoza `allowed_users` (wyświetlanie `bartosz.jankiewicz@gmail.com` i kluczy `access_denied_*` na wszystkich 4 ekranach, zero wywołań chmurowych, działanie kalkulatora w RAM),
  - brak presetów i banera ręcznego zapisu, debounce `800 ms` dla tytułu / `350 ms` dla rzędów, `flush` przy otwarciu listy i serializacja równoległych zapisów (`maxConcurrentSaves == 1`),
  - ochrona postępu `D-06` (brak dialogu dla zmian niestrukturalnych, czekanie na submit/blur w polach liczbowych, poprawne działanie `copy` / `reset` / `cancel` oraz reset `_IntField`),
  - anulowanie asynchronicznego patcha AI ze zdjęcia (`onApplyAiPatch` zwracające `null` bez fałszywego komunikatu sukcesu w historii czatu),
  - tryb gościa bez zapisów do chmury i `SharedPreferences` (`PAT-06`) oraz auto-zapis startowego wzoru na pustym koncie,
  - otwieranie `pracownia_last_project_<uid>` przez `await _prefsFuture` (wyścig Pitfall 2),
  - obie ścieżki dialogu `D-07` (`d07_save_draft_btn` i `d07_discard_draft_btn`),
  - pełny reset stanu RAM i rotacja klucza `TabVerifierAssistantView` po wylogowaniu (`D-08`),
  - dialog `+ Nowy wzór` z 4 wyborami (`D-09`), duplikacja z `0%` postępu (`D-10`), inteligentne otwieranie i przewijanie do rzędu `46` / sekcji `'sleeves'` / `allDone` (`D-11`),
  - anulowanie oczekującego timera auto-save i pusty stan `'+ Utwórz pierwszy wzór'` po usunięciu ostatniego wzoru (`D-12`).
- Naprawiono 2 błędy UX wykryte przez nowe testy w `lib/ui/studio_shell.dart` i `lib/ui/tab_steps.dart` (opisane w sekcji `Deviations from Plan`).
- Zbudowano produkcyjną aplikację Flutter Web bez flag `--dart-define` (`build/web/firebase-config.json` zawiera `pracownia-raglanu-db`, 2 wystąpienia), wdrożono wyłącznie Firebase Hosting (`firebase deploy --only hosting --project pracownia-raglanu-4827 --non-interactive`) przy nietkniętym `firestore.rules` (`D-01`), potwierdzono `HTTP 200` na `https://pracownia-raglanu-4827.web.app`.
- Uzyskano zatwierdzenie ręcznego smoke testu live (`Task 3: checkpoint:human-verify` → `approved`).

## Task Commits

Każdy commit kodu wykonano na gałęzi `main` (`branching_strategy: "none"`, `use_worktrees: false`, `SEQUENTIAL=true`):

1. **Task 1: Aktualizacja test/widget_test.dart i budowa test/phase5_flows_test.dart z fake DI** — `eeb5372` (`test(05-03): add Phase 5 flow tests and fix scroll/reset bugs`)
2. **Task 2: Build produkcyjny Web (pracownia-raglanu-db) i wdrożenie wyłącznie Firebase Hosting (D-01, SC-6)** — brak commitu plików śledzonych (`web/firebase-config.json` wyłącznie do odczytu; wygenerowane `build/web/` wdrożone na Firebase Hosting bez zmian w `firestore.rules`).
3. **Task 3: Ręczny smoke test na żywej aplikacji https://pracownia-raglanu-4827.web.app** — `checkpoint:human-verify` zatwierdzony przez użytkownika: `approved` (brak commitu kodu).

## Files Created/Modified

- `test/phase5_flows_test.dart` — nowa suita 11 testów przepływów Fazy 5 z helperami `FakeUser`, `FakeAuthAllowlistService`, `FakeCloudProjectsService` i `FakeGeminiKnittingService`.
- `test/widget_test.dart` — aktualizacja asercji `Gotowe projekty startowe` → `findsNothing` (`D-04`) i `'Czapka raglanowa'` → `'Czapka'` (`D-09`).
- `lib/ui/studio_shell.dart` — dodano `key: ValueKey('setup_${_sessionEpoch}_$_activeProjectId')` na `TabSetupView`.
- `lib/ui/tab_steps.dart` — dodano `_sliverListKey` i przebudowano `_performAutoScroll` o dynamiczny pomiar wysokości wyrenderowanych kart rzędów z zawężaniem przedziału (`minBoundOffset`/`maxBoundOffset`, do 18 skoków).

## Decisions Made

- **Wdrożenie wyłącznie na Hosting (`D-01`):** nie uruchamiano deployu `firestore:rules` ani nie modyfikowano reguł; `git diff -- firestore.rules` pozostał pusty przed i po wdrożeniu.
- **Brak flag `--dart-define` podczas buildu produkcyjnego (`T-05-07`):** zachowano automatyczne wczytywanie pełnego `web/firebase-config.json` z `databaseId: pracownia-raglanu-db`.
- **Akceptacja live przez użytkownika:** wszystkie scenariusze smoke testu z `Task 3` (tryb gościa, brak dostępu, dialog `D-07`, lista wzorów / `+ Nowy wzór` / `Duplikuj`, ochrona postępu `D-06`, inteligentne otwarcie `D-11`, reset po `Wyloguj` `D-08`) zostały zatwierdzone odpowiedzią `approved`.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Odświeżanie `TextEditingController` po odrzuceniu szkicu gościa z fokusem (`D-07`)**
- **Found during:** Task 1 (`test/phase5_flows_test.dart`)
- **Issue:** Gdy użytkownik odrzucał lokalny szkic gościa (`d07_discard_draft_btn`), mając aktywny fokus na polu nazwy w `TabSetupView`, `TextEditingController` pola nie odświeżał się natychmiast do tytułu wczytanego wzoru z chmury.
- **Fix:** Dodano `key: ValueKey('setup_${_sessionEpoch}_$_activeProjectId')` na `TabSetupView` w `lib/ui/studio_shell.dart`, wymuszając czyste odtworzenie stanu formularza przy zmianie sesji lub aktywnego projektu.
- **Files modified:** `lib/ui/studio_shell.dart`
- **Commit:** `eeb5372`

**2. [Rule 1 - Bug] Niezawodny auto-scroll leniwego `SliverList.builder` do rzędu `46` (`D-11`)**
- **Found during:** Task 1 (`test/phase5_flows_test.dart`)
- **Issue:** Poprzedni `_performAutoScroll` bazował na sztywnej estymacie wysokości karty (`165.0 px`) i limicie `6` skoków, co nie zawsze doprowadzało `SliverList.builder` do zbudowania celu (np. rzędu `46` w korpusie przy wyższych rzeczywistych kartach).
- **Fix:** W `lib/ui/tab_steps.dart` dodano `_sliverListKey` oraz empiryczny pomiar wysokości i numerów aktualnie zamontowanych kart `_BodyRowCard`/`_SleeveRowCard` wraz z monotonicznym zawężaniem przedziału `[minBoundOffset, maxBoundOffset]` i limitem `18` skoków, dzięki czemu `D-11` niezawodnie przewija listę do rzędu `46`.
- **Files modified:** `lib/ui/tab_steps.dart`
- **Commit:** `eeb5372`

## Known Stubs

None — skan `TODO|FIXME|placeholder|coming soon|not available` w `test/phase5_flows_test.dart`, `test/widget_test.dart`, `lib/ui/studio_shell.dart` i `lib/ui/tab_steps.dart` nie wykrył żadnych stubów.

## Threat Flags

None — nie wprowadzono nowych endpointów sieciowych, zmian w `firestore.rules`, zmian w `web/firebase-config.json` ani nowych zależności `pubspec.yaml`. Wszystkie mitygacje `T-05-07` (`pracownia-raglanu-db` w `build/web/firebase-config.json`) i `T-05-08` (pusty `git diff -- firestore.rules`, wyłącznie `--only hosting`) zostały potwierdzone; nie wypisywano `$FIREBASE_TOKEN`.

## Verification Results

- `/opt/flutter/bin/flutter analyze` (Task 1) → `No issues found!`
- `/opt/flutter/bin/flutter test` (Task 1) → `36/36` zaliczonych (`21` testów w `test/raglan_engine_test.dart` + `4` testy w `test/widget_test.dart` + `11` testów przepływów w `test/phase5_flows_test.dart`)
- `grep -c 'pracownia-raglanu-db' web/firebase-config.json` → `2`
- `grep -c 'pracownia-raglanu-db' build/web/firebase-config.json` → `2` (Task 2 build istnieje i zawiera `pracownia-raglanu-db`)
- `firebase deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` (Task 2) → sukces bez deployu reguł
- `https://pracownia-raglanu-4827.web.app` (Task 2) → `HTTP 200`
- `git diff -- firestore.rules` → pusty (`0` linii diffu)
- `Task 3: checkpoint:human-verify` → zatwierdzony przez użytkownika (`approved`)

## Issues Encountered

- Podczas Task 1 nowe testy przepływów wykryły dwa rzeczywiste problemy UX (`TabSetupView` przy odrzucaniu szkicu z fokusem oraz stałą estymatę wysokości w `TabStepsView._performAutoScroll`), naprawione atomowo w tym samym commicie `eeb5372`.
- Zadanie `05-03` zostało zatrzymane zgodnie z projektem na blokującym checkpointcie `Task 3` i wznowione jako sesja kontynuacyjna po odpowiedzi użytkownika `approved`.

## User Setup Required

None — wszystkie zależności i wdrożenie Hosting zostały zakończone; nie wymaga się dodatkowej konfiguracji.

## Next Phase Readiness

Faza 5 (`05-wielowzorowosc-i-lista-wzorow`) jest w całości ukończona (plany `05-01`, `05-02`, `05-03` zakończone, `PAT-01..PAT-06` spełnione, aplikacja produkcyjna wdrożona i zatwierdzona na `https://pracownia-raglanu-4827.web.app`). Repo jest gotowe do weryfikacji fazy / zakończenia milestone'u bez wykonywania `git push`.

## Self-Check: PASSED

Zweryfikowano przed aktualizacją `ROADMAP.md` / `STATE.md`:
- `test/phase5_flows_test.dart` — FOUND (`11` `testWidgets`)
- `test/widget_test.dart` — FOUND (`1` `test` + `3` `testWidgets` = `4`)
- `lib/ui/studio_shell.dart` — FOUND (`ValueKey('setup_${_sessionEpoch}_$_activeProjectId')`)
- `lib/ui/tab_steps.dart` — FOUND (`_sliverListKey`, ulepszone `_performAutoScroll`)
- `build/web/firebase-config.json` — EXISTS (`pracownia-raglanu-db`, liczba wystąpień `2`)
- Commit `eeb5372` (`eeb5372ce24d09b4e7fd35b7033e0bd50753c8bc`) — obecny jako `HEAD` (1 commit od `19b60d2f9b61bf287704047e60e47a8b32c185e8`)
- `git diff -- firestore.rules` — pusty (`CLEAN`)

---
*Phase: 05-wielowzorowosc-i-lista-wzorow*
*Completed: 2026-12-26*
