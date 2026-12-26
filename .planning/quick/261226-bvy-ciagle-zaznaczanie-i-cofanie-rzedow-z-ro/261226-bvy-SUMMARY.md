---
phase: 261226-bvy-ciagle-zaznaczanie-i-cofanie-rzedow-z-ro
plan: 01
subsystem: progress-model, ui, firestore-compat, hosting
tags: [flutter, raglan, contiguous-progress, underarm-split, tab-steps, firebase-hosting]
requires:
  - phase: 05
    provides: "Serializowana kolejka zapisu Firestore, `TabStepsView`, `findFirstIncompleteTarget`, reguły `firestore.rules` (length 2..4096)"
provides:
  - "Dwa ciągłe kursory całkowite (`lastCompletedBodyRow`, `lastCompletedSleeveRow`) z helperami domenowymi w `lib/engine/raglan_models.dart`"
  - "Blokada rękawów przed `underarm_split` (`splitRow`) i równoległe dzierganie korpusu oraz rękawów po `splitRow`"
  - "Zgodny z niezmienionymi regułami `firestore.rules` zapis `'[]'` / `'[$cursor]'` oraz migracja starych tablic `[1,2,3,4]` przez `max`"
  - "Czytelne wielowierszowe bloki instrukcji `_InstructionStepBlock` z nagłówkiem `<Zone>`, wypunktowaniem `'• '`, `Text.rich` (`height: 1.5`) i limitem auto-scrollu `28`"
  - "Wdrożenie produkcyjne na Firebase Hosting (`https://pracownia-raglanu-4827.web.app`, `HTTP 200`)"
affects: [tab_steps, studio_shell, cloud_projects_service, raglan_models]
actuals:
  tokens: 16632
  tasks: 2
  commits: 1
plan_head_before: 76f6fbc3efb5d448df58d487531e15f7c62e2afe
plan_head_after: 2bbd6832c5a35e7ee4043e6225dfc84078ae9453
commits: 1
tech-stack:
  added: []
  patterns:
    - "Ciągły model postępu oparty na 2 kursorach całkowitych (prefix mark + rollback)"
    - "Kompatybilność wsteczna wire JSON bez modyfikacji `firestore.rules` (`encodeRowCursor` / `decodeMaxRowCursor`)"
    - "Dekoracja z nierównomiernym `Border(left: ...)` opakowana w `ClipRRect` bez `borderRadius` w `BoxDecoration`"
key-files:
  created: []
  modified:
    - lib/engine/raglan_models.dart
    - lib/services/cloud_projects_service.dart
    - lib/ui/studio_shell.dart
    - lib/ui/tab_steps.dart
    - test/raglan_engine_test.dart
    - test/phase5_flows_test.dart
key-decisions:
  - "Model postępu uproszczono do dwóch kursorów `lastCompletedBodyRow` i `lastCompletedSleeveRow` bez zmiany schematu ani reguł `firestore.rules`."
  - "W `decodeMaxRowCursor` dodano strażnik `item.isFinite` przed `toInt()`, aby uniknąć błędów na `NaN`/`Infinity` w uszkodzonych ładunkach JSON."
  - "W `_InstructionStepBlock` użyto `parts.length == 1 ? parts.first : bodyText`, aby pojedynczy krok ze zbędnym separatorem `' -> '` również nie wyciekał surowego separatora."
requirements-completed:
  - QUICK-261226-bvy
duration: 9min
completed: 2026-12-26
status: complete
---

# Quick Task 261226-bvy: Ciągłe zaznaczanie i cofanie rzędów z blokadą rękawów oraz czytelne bloki instrukcji Summary

**Przeniesiono śledzenie postępu na dwa ciągłe kursory całkowite (`lastCompletedBodyRow`, `lastCompletedSleeveRow`) z blokadą rękawów przed `underarm_split` i zachowaniem pełnej kompatybilności `firestore.rules`, przebudowano renderowanie kroków w `TabStepsView` na czytelne wielowierszowe bloki stref z `Text.rich` (`height: 1.5`) oraz wdrożono wersję produkcyjną na Firebase Hosting (`HTTP 200`).**

## Performance

- **Duration:** ~9 min
- **Started:** 2026-12-26T08:38:17Z
- **Completed:** 2026-12-26T08:46:50Z
- **Tasks:** 2/2
- **Files modified:** 6 (`845` insertions, `178` deletions)

## Accomplishments

- **Task 1 — Model ciągłego postępu, kompatybilność Firestore, UX instrukcji i testy (`2bbd683`):**
  - `lib/engine/raglan_models.dart`: dodano helpery `underarmSplitRowNumber`, `clampContiguousProgress`, `toggleContiguousBodyRow`, `toggleContiguousSleeveRow` oraz zaktualizowano `findFirstIncompleteTarget` pod dwa kursory `int`.
  - `lib/services/cloud_projects_service.dart`: zamieniono pola `completedBodyRows`/`completedSleeveRows` w `SavedCloudProject` na `lastCompletedBodyRow`/`lastCompletedSleeveRow`, dodano `encodeRowCursor` (`'[]'` / `'[$cursor]'`) i `decodeMaxRowCursor` (`max` z listy z ignorowaniem niepoprawnych/nieliczbowych/`NaN`/ujemnych wartości), przepuszczono odczytane wartości przez `clampContiguousProgress` i zachowano niezmienione klucze wire `'completedBodyRowsJson'`/`'completedSleeveRowsJson'` oraz wszystkie limity UTF-8.
  - `lib/ui/studio_shell.dart`: przeniesiono stan na `_lastCompletedBodyRow`/`_lastCompletedSleeveRow`, dodano getter `_completedRowsCount`, podpięto `clampContiguousProgress` w `_applyLoadedProject`, `toggleContiguousBodyRow`/`toggleContiguousSleeveRow` w `_toggleBodyRow`/`_toggleSleeveRow` (bez zbędnego `setState` i zapisu przy zablokowanych rękawach) oraz niemutowalne migawki `int` w `_flushCloudSave`.
  - `lib/ui/tab_steps.dart`: zaktualizowano filtrację, liczniki, `_syncOpenFocus`, `_jumpToNext`, etykiety `Semantics`, zwiększono limit `jumps` w `_performAutoScroll` z `18` do `28`, dodano baner blokady rękawów przed `splitRow` i `locked` na `_SleeveRowCard` (`onTap: null`, `onChanged: null`), zastąpiono `SelectableText.rich` przez `Text.rich` (`height: 1.5`) oraz wprowadzono `_InstructionStepBlock` (`ClipRRect` + `Border(left: ...)`, podział po `\n`, nagłówek `<Zone>`, rozbicie `' -> '` na wypunktowanie `'• '`).
  - `test/raglan_engine_test.dart` i `test/phase5_flows_test.dart`: zaktualizowano istniejące testy/fakes pod kursory `int` i dodano 7 nowych testów (4 jednostkowe + 3 widgetowe).
- **Task 2 — Build Flutter Web i deploy Firebase Hosting:**
  - `/opt/flutter/bin/flutter build web --release` (bez `--dart-define`): sukces (`90.4s`, `Wasm dry run succeeded.`).
  - `grep -c 'pracownia-raglanu-db' build/web/firebase-config.json`: `2` wystąpienia.
  - `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive`: sukces (`41` plików, release complete).
  - `https://pracownia-raglanu-4827.web.app`: `HTTP 200`.
  - `git diff -- firestore.rules`: pusty.

## Task Commits

1. **Task 1: Dwa ciągłe kursory postępu, kompatybilność Firestore, czytelne bloki instrukcji i testy** - `2bbd683` (`feat(quick-261226-bvy): enforce contiguous row progress and multi-line row instructions`)
2. **Task 2: Build produkcyjny Flutter Web i deploy wyłącznie na Firebase Hosting** - brak commita (zadanie deployowe; artefakty `build/web` są ignorowane/generowane)

**Plan metadata:** pozostawione niezatwierdzone dla orkiestratora (zgodnie z instrukcją zadania).

## Verification Results

- `test "$(grep -v '^//' lib/ui/tab_steps.dart | grep -c 'SelectableText\.rich' || true)" -eq 0` -> `0` (PASS)
- `/opt/flutter/bin/flutter analyze` -> `No issues found! (ran in 2.2s)` (PASS)
- `/opt/flutter/bin/flutter test` -> **52/52 (`All tests passed!`)**:
  - `test/raglan_engine_test.dart`: **29/29**
  - `test/widget_test.dart`: **4/4**
  - `test/phase5_flows_test.dart`: **19/19** (w tym auto-scroll `D-11` do `Rząd 46`, ciągłe zaznaczanie/cofanie, blokada/odblokowanie rękawów, renderowanie bloków bez `SelectableText` i bez `' -> '`)
- `/opt/flutter/bin/flutter build web --release` (bez `--dart-define`) -> sukces (`90.4s`), `pracownia-raglanu-db` w `build/web/firebase-config.json` (`2` wystąpienia)
- `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` -> `Deploy complete!` (`41` plików)
- `curl https://pracownia-raglanu-4827.web.app` -> `HTTP 200`
- `git diff -- firestore.rules` -> pusty (plik nietknięty, nie wdrażano reguł)

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] Przewinięcie nagłówka `TabStepsView` w nowym teście widgetowym blokady/odblokowania rękawów**
- **Found during:** Task 1 (pierwsze uruchomienie `flutter test`)
- **Issue:** Otwarcie projektu z `lastCompletedBodyRow: splitRow - 1` słusznie uruchamia auto-scroll `D-11` do `Rząd $splitRow`, przez co pasek `SegmentedButton` (`Rękawy` / `Karczek i korpus`) znika poza górną krawędzią viewportu w teście.
- **Fix:** Dodano lokalny helper `scrollToHeader()` (`controller?.jumpTo(0)`) przed kliknięciem przycisków sekcji oraz zwiększono `delta: 800, maxScrolls: 150` przy `scrollUntilVisible` do `Rząd $splitRow`.
- **Files modified:** `test/phase5_flows_test.dart`
- **Commit:** `2bbd683`

**2. [Rule 2 - Missing Critical Functionality] Strażnik `item.isFinite` w `CloudProjectsService.decodeMaxRowCursor`**
- **Found during:** Task 1 (`lib/services/cloud_projects_service.dart`)
- **Issue:** Wywołanie `.toInt()` na `NaN` lub `Infinity` (gdyby trafiły do listy) rzuca `UnsupportedError`.
- **Fix:** Dodano warunek `item is num && item.isFinite` przed `item.toInt()` i pokryto przypadek `double.nan` w `test/raglan_engine_test.dart`.
- **Files modified:** `lib/services/cloud_projects_service.dart`, `test/raglan_engine_test.dart`
- **Commit:** `2bbd683`

## Known Stubs

Brak (skan `git diff` pod `lib/` nie wykazał żadnych `TODO`, `FIXME` ani zaślepek).

## Self-Check: PASSED

- Wszystkie 6 zmodyfikowanych plików istnieje i zostało zweryfikowanych testami oraz `flutter analyze`.
- Commit `2bbd683` istnieje na `main` (`git merge-base --is-ancestor 2bbd683 HEAD`).
- `firestore.rules`, `ROADMAP.md` i `STATE.md` pozostają nietknięte; nie wykonano `git push` ani commita plików `.planning/`.
