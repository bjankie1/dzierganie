---
phase: 261226-akg-przenies-odczyt-parametrow-ze-zdjecia-z-
plan: 01
subsystem: ui
tags: [flutter, web, firebase-hosting, file-picker, gemini, photo-import, wr-06, wr-09]
requires:
  - phase: 05-03
    provides: Baseline TabSetupView, TabVerifierAssistantView, StudioShell, WR-06/WR-09 photo guards, Firebase Hosting setup
  - phase: 261226-aby
    provides: Verifier assistant card cleanup without redundant allowlist button
provides:
  - _PhotoConfigImportCard in TabSetupView directly below _buildPatternIdentityCard with WR-06 and WR-09 guards preserved 1:1
  - Clean TabVerifierAssistantView containing only knitting Q&A chat with updated subtitle and guest prompt
  - StudioShell rewiring of geminiService and onApplyAiPatch to TabSetupView
  - Updated TabSetupView AI cancellation test and new StudioShell placement integration test
  - Live Firebase Hosting deployment on pracownia-raglanu-4827 (HTTP 200)
affects: [lib/ui/tab_setup.dart, lib/ui/tab_verifier_assistant.dart, lib/ui/studio_shell.dart, test/phase5_flows_test.dart]
tech-stack:
  added: []
  patterns:
    - Stateful _PhotoConfigImportCard with didUpdateWidget reset on uid/isAuthorized change and post-await startedUid/isAuthorized guards
    - Hidden photo import card when isSignedInWithoutAccess is true to keep exactly one UnauthorizedAccessPanel per tab
key-files:
  created: []
  modified:
    - lib/ui/tab_verifier_assistant.dart
    - lib/ui/tab_setup.dart
    - lib/ui/studio_shell.dart
    - test/phase5_flows_test.dart
key-decisions:
  - "Ukryto kartę _PhotoConfigImportCard całkowicie przy isSignedInWithoutAccess == true, aby nie duplikować UnauthorizedAccessPanel ani tekstu 'Tryb bez logowania' w TabSetupView."
  - "Zachowano 1:1 zabezpieczenia WR-06 (rozszerzenia jpg/jpeg/png/webp, limit 10 MB sprawdzany przez lengthSync() przed readAsBytes() oraz po odczycie) i WR-09 (_analyzingImage aktywne przez cały await onApplyAiPatch, zwalniane w finally)."
  - "Wdrożono wyłącznie Firebase Hosting (--only hosting) bez flag --dart-define i bez zmian w firestore.rules."
patterns-established:
  - "Photo import UI and optional Gemini patch hooks live on TabSetupView rather than TabVerifierAssistantView."
requirements-completed:
  - QUICK-261226-akg
status: complete
actuals:
  tokens: 6852
  tasks: 2
  commits: 1
plan_head_before: 3b4d61d30bde614bfddc0ab4bb7397b2f65b444a
plan_head_after: 5482da3cba2e11c95b802172c23db6481d2f37d3
duration: 4m 37s
completed: 2026-12-26
---

# Quick Task 261226-akg: Przeniesienie odczytu parametrów ze zdjęcia do zakładki Projekt — Summary

**Przeniesiono import parametrów projektu ze zdjęcia (wraz z opcjonalną wskazówką tekstową, miniaturą 48×48 i strażnikami `WR-06`/`WR-09`) z `TabVerifierAssistantView` do `_PhotoConfigImportCard` w `TabSetupView`, przepięto zależności w `StudioShell`, zaktualizowano testy (`45/45` OK) i wdrożono wyłącznie Firebase Hosting (`HTTP 200`).**

## Performance

- **Duration:** 4m 37s (`277 s`)
- **Started:** 2026-12-26T07:40:18Z
- **Completed:** 2026-12-26T07:44:55Z
- **Tasks:** 2/2
- **Files modified:** 4 (`lib/ui/studio_shell.dart`, `lib/ui/tab_setup.dart`, `lib/ui/tab_verifier_assistant.dart`, `test/phase5_flows_test.dart`)
- **Commit (code/tests on `main`):** `5482da3` (`feat(quick-261226-akg): move photo parameter import to Projekt tab`)

## Accomplishments

- **Task 1 (`5482da3`) — Refaktoryzacja UI, spięcie `StudioShell` i testy (TDD RED → GREEN):**
  - `lib/ui/tab_verifier_assistant.dart`: usunięto `dart:typed_data`, `package:file_picker/file_picker.dart`, parametry/pola `onApplyAiPatch` i `photoPickerOverride`, stany `_analyzingImage`/`_aiNotice`/`_pendingImageBytes`/`_pendingImageName`, stałe `_maxPhotoBytes`/`_allowedPhotoExts`, metodę `_pickAndAnalyzePhoto()`, przypisanie `_aiNotice = null;` w `_sendChat()` oraz cały blok UI zdjęcia. Zaktualizowano podtytuł na `'Pomoc dziewiarska krok po kroku dopasowana do bieżącego wzoru'` i tekst dla gościa na `'Zaloguj się kontem Google, aby zadawać pytania dziewiarskie dopasowane do Twojego bieżącego projektu.'`.
  - `lib/ui/tab_setup.dart`: dodano opcjonalne `geminiService`, `onApplyAiPatch`, `photoPickerOverride` oraz prywatny stanowy widget `_PhotoConfigImportCard` bezpośrednio pod `_buildPatternIdentityCard` (przekazując obliczone `isSignedInWithoutAccess`, aby uniknąć duplikacji warunku). Karta jest ukryta dla `isSignedInWithoutAccess == true` i obsługuje 3 stany: `!cloudConfigured`, niezalogowany gość (`'Zaloguj, aby wgrać zdjęcie'`), oraz autoryzowany użytkownik (pole wskazówki bez `labelText`, przycisk `'Dodaj zdjęcie wzoru / etykiety / swetra'` min. `48×48`, miniatura `48×48` i status `_aiNotice`). Przeniesiono 1:1 zabezpieczenia `WR-06`/`WR-09`, reset stanu w `didUpdateWidget` przy zmianie `uid`/`isAuthorized` oraz sprawdzenia `startedUid` i `isAuthorized` po każdym `await`.
  - `lib/ui/studio_shell.dart`: przekazano `geminiService: _geminiService` i `onApplyAiPatch: _handleApplyAiPatch` do `TabSetupView` oraz usunięto `onApplyAiPatch` z `TabVerifierAssistantView`.
  - `test/phase5_flows_test.dart`: zaktualizowano test `'async AI photo patch returning null shows cancellation notice without chat success entry'` pod `TabSetupView` (z weryfikacją `extractCalls == 1`, `applyCalls == 1`, komunikatu `'Anulowano zastosowanie odczytu ze zdjęcia.'` i braku `'Próbka 24 o.'`) oraz dodano test integracyjny `'authorized user sees photo import only in TabSetupView and updated verifier subtitle'`.
  - Potwierdzono fazę TDD RED (błąd kompilacji przed dodaniem `geminiService` do `TabSetupView`), a następnie fazę GREEN: `/opt/flutter/bin/flutter analyze` → `No issues found! (ran in 2.3s)` i `/opt/flutter/bin/flutter test` → `00:46 +45: All tests passed!`.
- **Task 2 — Build produkcyjny i wdrożenie Firebase Hosting:**
  - `/opt/flutter/bin/flutter build web --release` (bez `--dart-define`): sukces w `92.6s` (`Wasm dry run succeeded.`, `✓ Built build/web`).
  - `build/web/firebase-config.json`: potwierdzono obecność `pracownia-raglanu-db` (`2` wystąpienia).
  - `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive`: `41` plików przesłanych i opublikowanych (`Deploy complete!`).
  - `https://pracownia-raglanu-4827.web.app`: `HTTP 200`.
  - `git diff -- firestore.rules`: pusty (reguły bezpieczeństwa nietknięte).

## Task Commits

1. **Task 1: Przenieś import parametrów ze zdjęcia z `TabVerifierAssistantView` do `TabSetupView`, podepnij w `StudioShell` i zaktualizuj testy** — `5482da3` (`feat`)
2. **Task 2: Build produkcyjny web i wdrożenie wyłącznie Firebase Hosting** — operacja build/deploy (brak zmian śledzonych plików w git)

## Verification Results

- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "Dodaj zdjęcie wzoru / etykiety / swetra"` → `1` (oczekiwano `== 1`)
- `grep -v '^//' lib/ui/tab_verifier_assistant.dart | grep -c "Dodaj zdjęcie wzoru / etykiety / swetra"` → `0` (oczekiwano `== 0`)
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "onApplyAiPatch"` → `7` (oczekiwano `>= 2`)
- `grep -v '^//' lib/ui/tab_verifier_assistant.dart | grep -c "onApplyAiPatch"` → `0` (oczekiwano `== 0`)
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "file_picker"` → `1` (oczekiwano `== 1`)
- `grep -v '^//' lib/ui/tab_verifier_assistant.dart | grep -c "file_picker"` → `0` (oczekiwano `== 0`)
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "UnauthorizedAccessPanel"` → `1` (oczekiwano `== 1`)
- `grep -v '^//' lib/ui/studio_shell.dart | grep -c "onApplyAiPatch"` → `1` (oczekiwano `== 1`)
- `grep -c "pracownia-raglanu-db" build/web/firebase-config.json` → `2` (oczekiwano `>= 1`)
- `test -z "$(git diff -- firestore.rules)"` → `exit 0` (nietknięte)
- `/opt/flutter/bin/flutter analyze` → `No issues found! (ran in 2.3s)`
- `/opt/flutter/bin/flutter test` → `45/45` (`All tests passed!`)
- `curl https://pracownia-raglanu-4827.web.app` → `HTTP 200`

## Deviations from Plan

- **Commit kodu na `main` zgodnie z poleceniem orkiestratora:** treść `PLAN.md` zawierała wzmiankę „bez `git commit`”, natomiast nadrzędna instrukcja uruchomieniowa nakazała atomiczny commit wyłącznie 4 plików kodu/testów na `main` (bez `.planning/` i bez `git push`). Wykonano commit `5482da3` obejmujący dokładnie 4 pliki; pliki `.planning/` pozostawiono niezatwierdzone dla kroku dokumentacyjnego orkiestratora, a `git push` nie został uruchomiony.
- **Uwaga operacyjna z deployu:** `firebase-tools` wyświetlił standardowe ostrzeżenie o deprecjacji uwierzytelniania przez zmienną środowiskową tokena (wartość tokena nie była wypisywana ani logowana).

## Known Stubs

Brak.

## Self-Check: PASSED

- Zmodyfikowane pliki istnieją: `lib/ui/tab_verifier_assistant.dart`, `lib/ui/tab_setup.dart`, `lib/ui/studio_shell.dart`, `test/phase5_flows_test.dart`.
- Commit `5482da3` znajduje się w historii `HEAD` na gałęzi `main` (`DELETIONS=none`).
- Artefakt `build/web/firebase-config.json` zawiera `pracownia-raglanu-db` (`2` wystąpienia), Hosting odpowiada `HTTP 200`, `git diff -- firestore.rules` jest pusty.
- `ROADMAP.md` i `STATE.md` nie były modyfikowane; brak `git push`; pliki `.planning/` nie zostały zacommitowane.
