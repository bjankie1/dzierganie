---
phase: 05-wielowzorowosc-i-lista-wzorow
plan: 02
subsystem: ui-and-orchestration
tags: [flutter, firestore, auto-save, access-control, dialogs, auto-scroll, di]

# Dependency graph
requires:
  - phase: 05-wielowzorowosc-i-lista-wzorow
    plan: 01
    provides: "UnauthorizedAccessPanel, kMaxPatternTitleLength, hasStructuralDifferenceFrom, buildBoundedCopyTitle, findFirstIncompleteTarget, createNeutralConfigForType"
provides:
  - "Utwardzony CloudProjectsService z kMaxPatternTitleLength i czytelnym mapowaniem FirebaseException permission-denied"
  - "PatternsListView bez banera ręcznego zapisu, z UnauthorizedAccessPanel oraz dialogami D-06, D-07, D-09, D-10 i finalnym copywritingiem PL"
  - "TabSetupView bez siatki presetów, z deferCommit (+ pre-callback unfocus) dla pól strukturalnych i kompaktowym UnauthorizedAccessPanel"
  - "TabStepsView z openFocusToken, auto-scrollem leniwej SliverList.builder, banerem ukończenia całości, Semantics na checkboxach i UnauthorizedAccessPanel"
  - "TabVerifierAssistantView z async onApplyAiPatch, activeProjectId, opcjonalnym photoPickerOverride i obsługą isCheckingAccess w UnauthorizedAccessPanel"
  - "StudioShell z opcjonalnym DI, await _prefsFuture, serializowanym _flushCloudSave, resetem RAM (_sessionEpoch) oraz orkiestracją D-04..D-12"
affects:
  - 05-03-PLAN.md

# Actuals (#2632) — estimateTokens (chars/4) over realized diff
actuals:
  tokens: 30420
  tasks: 3
  commits: 3
  plan_head_before: 0d23a3ea584c96b817cc4026c68dff94478c08f5
  plan_head_after: 0481eb420de4d8aaac64f6852bcc5b99ef350011

# Tech tracking
tech-stack:
  added: []
  patterns:
    - "Serializowana kolejka zapisu (_activeSaveFuture + _pendingSaveAfterCurrent + _pendingShowError) chroniąca niezmienność createdAt i przed wskrzeszeniem usuniętego dokumentu"
    - "Opcjonalne wstrzykiwanie zależności w StudioShell (authService, cloudService, geminiService) z flagą _ownsAuthService"
    - "deferCommit z _focus.unfocus() i _suppressBlurCommit przed wywołaniem callbacku w _NumField/_IntField, aby Navigator.pop dialogu D-06 nie przywracał fokusu"
    - "Iteracyjne przewijanie leniwego SliverList.builder przez GlobalKey + Scrollable.ensureVisible + ograniczone skoki estymatą"
    - "Izolacja stanu efemerycznego sesji i projektu przez ValueKey('steps_...') oraz ValueKey('verifier_...') z _sessionEpoch"

key-files:
  created: []
  modified:
    - lib/services/cloud_projects_service.dart
    - lib/ui/patterns_list_view.dart
    - lib/ui/tab_setup.dart
    - lib/ui/tab_steps.dart
    - lib/ui/tab_verifier_assistant.dart
    - lib/ui/studio_shell.dart

key-decisions:
  - "D-01: firestore.rules pozostawione bez zmian (git diff -- firestore.rules pusty)."
  - "D-05 / 05-UI-SPEC: Całkowite usunięcie banera ręcznego zapisu i parametrów currentUnsavedTitle/isCurrentPersistedInCloud/onSaveCurrentDraft; bez gołego 'Anuluj' w 5 dialogach."
  - "D-10: _duplicateCloudPattern przekazuje surowy proj.titlePl do showCopyPatternNameDialog, które dokładnie raz wywołuje buildBoundedCopyTitle (brak podwójnego sufiksu '(kopia) (kopia)')."
  - "D-12 / UX-01: Licznik postępu na karcie wzoru zmieniony na 'Ukończone rzędy: {done} z {total}' (bez błędu odmiany '1 skończonych rzędów'), przy zachowaniu krótkich etykiet 'Otwórz', 'Duplikuj', 'Usuń', 'Wyloguj'."
  - "UX-02: Checkboxy w TabStepsView opakowane w Semantics z celem dotykowym 48×48px; przyciski w dialogach, panelach i kartach listy wzorów z minimumSize 48×48px."
  - "Kontrakt StudioShell._handleApplyAiPatch: wydzielono metodę na _StudioShellState, aby bezpiecznie strzec State.context przez mounted po asynchronicznym dialogu D-06."

patterns-established:
  - "Klucze widgetowe pod testy 05-03: appbar_patterns_list_btn, access_denied_*, d06_copy_btn, d06_reset_btn, d06_cancel_btn, d07_save_draft_btn, d07_discard_draft_btn."
  - "Parametr photoPickerOverride w TabVerifierAssistantView pod deterministyczne testy anulowanego patcha AI bez natywnego FilePicker."

requirements-completed:
  - PAT-01
  - PAT-02
  - PAT-03
  - PAT-04
  - PAT-05
  - PAT-06

coverage:
  - id: D1
    description: "CloudProjectsService używa kMaxPatternTitleLength i mapuje FirebaseException permission-denied na czytelny polski komunikat (D-01)"
    requirement: PAT-01
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Zachowanie live przy błędzie permission-denied i serializacji zapisu zostanie potwierdzone testami 05-03 oraz weryfikacją przeglądarkową."
  - id: D2
    description: "PatternsListView bez banera ręcznego zapisu, z UnauthorizedAccessPanel oraz dialogami D-06, D-07, D-09, D-10 i D-12"
    requirement: PAT-04
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Interakcje dialogów i responsywność 390×844 / oba motywy zostaną pokryte testami phase5_flows_test.dart w 05-03."
  - id: D3
    description: "TabSetupView bez siatki presetów (D-04), z deferCommit dla pól strukturalnych (D-06) i kompaktowym UnauthorizedAccessPanel (D-03)"
    requirement: PAT-05
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Scenariusze submit/blur -> D-06 copy/reset/cancel zostaną zweryfikowane widgetowo w 05-03."
  - id: D4
    description: "TabStepsView z openFocusToken, auto-scrollem leniwej listy (D-11), banerem ukończenia całości, Semantics i panelem D-03"
    requirement: PAT-02
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Auto-scroll leniwej listy dla długich karczków oraz przełączenie na sekcję rękawów zostaną przetestowane w 05-03."
  - id: D5
    description: "TabVerifierAssistantView z async onApplyAiPatch, activeProjectId, photoPickerOverride oraz isCheckingAccess/UnauthorizedAccessPanel"
    requirement: PAT-06
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Anulowanie patcha AI bez fałszywego komunikatu sukcesu i reset czatu po wylogowaniu zostaną przetestowane w 05-03."
  - id: D6
    description: "StudioShell z opcjonalnym DI, _prefsFuture, serializowanym _flushCloudSave, _handleSignOut, _requestConfigChange i przepływami D-07..D-12"
    requirement: PAT-03
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Pełna suita testów przepływów end-to-end i aktualizacja test/widget_test.dart należą do Planu 05-03."

# Metrics
duration: 6 min
completed: 2026-12-25
status: complete
---

# Phase 05 Plan 02: Wdrożenie delty D-01..D-12 i napraw współbieżności w serwisie i 5 widokach UI Summary

**Zakończono implementację delty `D-01..D-12` oraz napraw wyścigów/sesji w `CloudProjectsService`, `PatternsListView`, `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView` i `StudioShell` — z opcjonalnym DI pod testy widgetowe, serializowanym auto-save, `deferCommit`, auto-scrollem leniwej listy i czystym wynikiem `flutter analyze` (`No issues found!`).**

## Performance

- **Duration:** 6 min (365 s)
- **Started:** 2026-12-25T21:49:21Z
- **Completed:** 2026-12-25T21:55:26Z
- **Tasks:** 3
- **Files modified:** 6
- **Actual diff size:** `6 files changed, 1275 insertions(+), 572 deletions(-)` (`121 681` znaków ≈ `30 420` tokenów `chars/4` względem estymaty `46 000`)

## Accomplishments

- Utwardzono `lib/services/cloud_projects_service.dart`: użycie `kMaxPatternTitleLength` w `_boundedTitle`, jawne mapowanie `FirebaseException` (`permission-denied` oraz błędy sieciowe) na czytelne polskie komunikaty z instrukcją naprawy i adresem `kAdminEmailLower`, a także komentarz o serializacji `ref.get()` → `set`/`update` w `StudioShell._flushCloudSave()`.
- Zaktualizowano `lib/ui/patterns_list_view.dart`: usunięto baner ręcznego zapisu i jego 3 parametry (`D-05`), podpięto `UnauthorizedAccessPanel` (`D-03`) z `onSignOut`, zastąpiono szablonowe presety przez `NewPatternChoice` (`D-09`), sparametryzowano `_RenamePatternDialog` i dodano `showCopyPatternNameDialog` (`D-10`), `showProgressConflictDialog` (`D-06`), `showGuestDraftOnSignInDialog` (`D-07`), zastosowano finalne teksty z `05-UI-SPEC.md` (zero gołego `'Anuluj'`, `'Ukończone rzędy: {done} z {total}'`, odstępy `4/8/16/24/32/48/64px`, przyciski `>= 48px`).
- Zaktualizowano `lib/ui/tab_setup.dart`: usunięto siatkę presetów (`D-04`) i parametry `activePresetId`/`onSelectPreset`/`isPersistedInCloud`, podpięto kompaktowy `UnauthorizedAccessPanel` (`D-03`) oraz pełny auto-save (`D-05`), wdrożono `deferCommit: hasStartedProgress` z `_focus.unfocus()` i `_suppressBlurCommit` oraz post-frame restore w `_NumField`/`_IntField` (`D-06`), a także `kMaxPatternTitleLength` w `_PatternTitleField`.
- Zaktualizowano `lib/ui/tab_steps.dart`: dodano `openFocusToken`, `ScrollController`, `GlobalKey _targetRowKey`, iteracyjne `_performAutoScroll` dla leniwego `SliverList.builder`, reset stanu przy pustym postępie, baner `'Wszystkie rzędy tego wzoru są ukończone.'` (`D-11`), `super.key` na `_BodyRowCard`/`_SleeveRowCard`, etykiety `Semantics` + `48×48px` na checkboxach (`UX-02`) oraz kompaktowy `UnauthorizedAccessPanel` z zachowaniem komunikatu trybu gościa (`PAT-06`).
- Zaktualizowano `lib/ui/tab_verifier_assistant.dart`: dodano `activeProjectId`, `onSignOut`, opcjonalny `photoPickerOverride`, asynchroniczny `onApplyAiPatch` z anulowaniem bez fałszywego komunikatu sukcesu (`D-06`) oraz `UnauthorizedAccessPanel` dla `auth.isCheckingAccess || !auth.isAuthorized` wyłącznie po zachowanych gałęziach `!auth.cloudConfigured` i `!auth.isSignedIn`.
- Przebudowano `lib/ui/studio_shell.dart`: opcjonalne DI z `_ownsAuthService` (plus obsługa wstępnie zalogowanego fake `authService`), `await _prefsFuture`, serializowana kolejka `_flushCloudSave()` (`_activeSaveFuture`/`_pendingSaveAfterCurrent`/`_pendingShowError`), `_resetSessionToGuestStarter()` i `_handleSignOut()` (`D-08`, `_sessionEpoch`), `_openTargetProject()` (`D-11`), dialog `D-07` w `_bootstrapUserPatterns`, `_requestConfigChange()` (`D-06`), `_createNewPattern()` (`D-09`), `_duplicateCloudPattern()` przekazujący surowy `proj.titlePl` (`D-10`), `_deleteCloudPattern()` anulujący zapis przed `deleteProject` (`D-12`) oraz `ValueKey` z `_sessionEpoch` i `_activeProjectId`.
- Zweryfikowano brak zmian w `firestore.rules` (`D-01`) oraz brak zmian w `test/widget_test.dart` (pozostawiony dla Planu `05-03`).

## Task Commits

Każde zadanie zostało zatwierdzone atomowo na gałęzi `main` (`branching_strategy: "none"`, `use_worktrees: false`, `SEQUENTIAL=true`):

1. **Task 1: Utwardzenie `CloudProjectsService` i aktualizacja `PatternsListView`** — `c479641` (`feat(05-02): harden cloud service and update PatternsListView dialogs`)
2. **Task 2: Aktualizacja `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView`** — `f6e32ae` (`feat(05-02): update setup, steps, and verifier tabs for D-02..D-11`)
3. **Task 3: Orkiestracja w `StudioShell` — DI, serializowany auto-save, `D-04..D-12`** — `0481eb4` (`feat(05-02): orchestrate Phase 5 flows and concurrency safety in StudioShell`)

## Files Created/Modified

- `lib/services/cloud_projects_service.dart` — `kMaxPatternTitleLength`, komentarz o serializacji w `StudioShell._flushCloudSave()`, mapowanie `FirebaseException` (`permission-denied`).
- `lib/ui/patterns_list_view.dart` — `NewPatternChoice`, `ProgressConflictChoice`, `GuestDraftChoice`, `showCopyPatternNameDialog`, `showProgressConflictDialog`, `showGuestDraftOnSignInDialog`, sparametryzowany `_RenamePatternDialog`, usunięty baner ręcznego zapisu, `UnauthorizedAccessPanel`, zaktualizowany copywriting PL z `05-UI-SPEC.md`.
- `lib/ui/tab_setup.dart` — usunięta sekcja presetów i `isPersistedInCloud`, kompaktowy `UnauthorizedAccessPanel`, `deferCommit` w `_NumField`/`_IntField` z pre-callback `_focus.unfocus()`.
- `lib/ui/tab_steps.dart` — `openFocusToken`, `ScrollController`, `_performAutoScroll`, baner ukończenia całości, `super.key` i `Semantics` 48×48px na kartach rzędów, kompaktowy `UnauthorizedAccessPanel`.
- `lib/ui/tab_verifier_assistant.dart` — `activeProjectId`, `onSignOut`, `photoPickerOverride`, `Future<String?>` dla `onApplyAiPatch`, kompaktowy `UnauthorizedAccessPanel` dla `isCheckingAccess || !isAuthorized`.
- `lib/ui/studio_shell.dart` — opcjonalne DI, `_prefsFuture`, `_activeSaveFuture`/`_pendingSaveAfterCurrent`, `_lastSignedInUid`, `_sessionEpoch`, `_stepsFocusToken`, `_isProgressDialogOpen`, `_resetSessionToGuestStarter`, `_handleSignOut`, `_openTargetProject`, `_requestConfigChange`, `_handleApplyAiPatch`.

## Decisions Made

- **Współgranie z `05-UI-SPEC.md`:** zastosowano wszystkie doprecyzowane teksty polskie (`Zachowaj obecny wzór i postęp`, `Zachowaj wzór` / `Usuń wzór`, `Wróć do listy`, `Wróć bez kopiowania`, `Zachowaj obecną nazwę`, `Ukończone rzędy: {done} z {total}`) przy zachowaniu wszystkich kluczy widgetowych (`appbar_patterns_list_btn`, `access_denied_*`, `d06_*`, `d07_*`) i krótkich etykiet kart/menu (`Otwórz`, `Duplikuj`, `Usuń`, `Wyloguj`).
- **Kontrast i dostępność w `TabStepsView`:** baner ukończenia używa `StudioColors.tealDark` w motywie jasnym i `scheme.primary` w ciemnym; checkboxy rzędów mają `Semantics` i rozmiar dotykowy `48×48px`.
- **Wstępnie zalogowany `authService` w DI:** w `StudioShell.initState()` dodano bezpieczne rozpoznanie początkowego zalogowanego użytkownika (zapamiętanie `_lastSignedInUid` oraz post-frame `_bootstrapUserPatterns` dla konta uprawnionego), aby ułatwić testy widgetowe w Planie `05-03`.
- **Zatrzymanie spinnera `_analyzingImage` przed `onApplyAiPatch`:** w `TabVerifierAssistantView` spinner analizy zdjęcia wyłącza się tuż przed otwarciem asynchronicznego dialogu `D-06`, bez modyfikacji `_aiNotice` ani `_chatHistory` przed poznaniem wyniku dialogu.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug / Lint] Wydzielenie `_handleApplyAiPatch` z `StudioShell.build()`**
- **Found during:** Task 3 (`flutter analyze`)
- **Issue:** Inline closure `onApplyAiPatch` w `build(BuildContext context)` wywoływała `ScaffoldMessenger.of(context)` po `await _requestConfigChange(merged)` pod warunkiem `if (mounted)`, co zgłaszało lint `use_build_context_synchronously` (przesłonięcie `State.context`).
- **Fix:** Wydzielono metodę `Future<String?> _handleApplyAiPatch(Map<String, dynamic> patch, String summary)` na `_StudioShellState` i podpięto ją jako tear-off.
- **Files modified:** `lib/ui/studio_shell.dart`
- **Commit:** `0481eb4`

**2. [Rule 2 - Correctness] Zgodność z `05-UI-SPEC.md` (copywriting, odstępy `4/8/16/24`, `Semantics` 48×48px)**
- **Found during:** Tasks 1–2
- **Issue:** Plan `05-02-PLAN.md` zawierał roboczą etykietę `'Anuluj'` na `d06_cancel_btn` oraz starszy format postępu, podczas gdy `05-UI-SPEC.md` i instrukcja orkiestratora wymagają finalnych polskich tekstów bez gołego `'Anuluj'`, skali odstępów `4/8/16/24/32/48/64px` i etykiet `Semantics` `48×48px`.
- **Fix:** Zastosowano finalne teksty z `05-UI-SPEC.md` przy pełnym zachowaniu kluczy `d06_*`, `d07_*`, `access_denied_*`, `appbar_patterns_list_btn` i krótkich etykiet `'Otwórz'`, `'Duplikuj'`, `'Usuń'`, `'Wyloguj'`.
- **Files modified:** `lib/ui/patterns_list_view.dart`, `lib/ui/tab_steps.dart`, `lib/ui/tab_setup.dart`
- **Commit:** `c479641`, `f6e32ae`

## Known Stubs

None — skan `TODO|FIXME|placeholder|coming soon|not available` we wszystkich 6 zmodyfikowanych plikach nie wykrył żadnych stubów.

## Threat Flags

None — nie wprowadzono nowych endpointów sieciowych, zmian w `firestore.rules` ani nowych zależności `pubspec.yaml`. Zastosowano mitigations `T-05-03` (guard `!canSync` + `UnauthorizedAccessPanel`), `T-05-04` (`_resetSessionToGuestStarter` + `_sessionEpoch`), `T-05-05` (serializacja `_activeSaveFuture` + anulowanie timera w `_deleteCloudPattern`) oraz `T-05-06` (`deferCommit` + `hasStructuralDifferenceFrom` + `_isProgressDialogOpen` + `await onApplyAiPatch`).

## Verification Results

- `/opt/flutter/bin/flutter analyze` → `No issues found! (ran in 2.9s)`
- Task 1 grep checks (`Zapisz bieżący wzór w bazie` = 0, `onSaveCurrentDraft` = 0, `isCurrentPersistedInCloud` = 0, `currentUnsavedTitle` = 0, `Text('Anuluj')` = 0, `UnauthorizedAccessPanel`, `showProgressConflictDialog`, `showGuestDraftOnSignInDialog`, `showCopyPatternNameDialog`, `kMaxPatternTitleLength`) → PASSED
- Task 2 grep checks (`Gotowe projekty startowe` = 0, `onSelectPreset` = 0, `activePresetId` = 0, `deferCommit` >= 2, `openFocusToken` >= 1, `activeProjectId` >= 1, `photoPickerOverride` >= 1, `UnauthorizedAccessPanel` we wszystkich 3 zakładkach) → PASSED
- Task 3 grep checks (`_selectPreset` = 0, `_saveCurrentDraftToCloud` = 0, `_activePresetId` = 0, `_activeSaveFuture` = 6, `_prefsFuture` = 4, `_sessionEpoch` = 4, `_requestConfigChange` = 5, `_handleSignOut` = 6) → PASSED
- Kontrola `buildBoundedCopyTitle`: wywołane wyłącznie w `lib/ui/studio_shell.dart:447` (`copyAndApply`) i wewnątrz `lib/ui/patterns_list_view.dart` (`_CreatePatternDialog` i `showCopyPatternNameDialog`); `_duplicateCloudPattern` przekazuje surowy `proj.titlePl`.
- `git diff 0d23a3e..HEAD -- firestore.rules` → pusty (`0` linii diffu).
- `test/widget_test.dart` → nienaruszony (zostanie zaktualizowany w `05-03`).

## Issues Encountered

- W `Task 3` wstępne `grep -c 'initialTitle: proj.titlePl'` zwróciło `2` zamiast `1` (ponieważ zarówno `_renameCloudPattern`, jak i `_duplicateCloudPattern` przekazują surowy `proj.titlePl`). Zweryfikowano ręcznie wszystkie wywołania `buildBoundedCopyTitle` — brak podwójnego sufiksu.
- Testy widgetowe nie były uruchamiane w tym planie zgodnie z `05-VALIDATION.md` (`05-03` Wave 3 Task 1 aktualizuje `test/widget_test.dart` pod usunięte presety `D-04` i nowe parametry oraz dodaje `test/phase5_flows_test.dart`).

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan `05-03` może natychmiast zaktualizować `test/widget_test.dart` pod `D-04`/`D-09`, dodać kompletną suitę testów przepływów `test/phase5_flows_test.dart` (korzystając z DI w `StudioShell` i `photoPickerOverride` w `TabVerifierAssistantView`), zbudować `flutter build web --release` (bez `--dart-define`), wdrożyć na Firebase Hosting i przeprowadzić końcową weryfikację live.

Brak blokerów. Nie wykonano `git push`.

## Self-Check: PASSED

Zweryfikowano przed aktualizacją `STATE.md` / `ROADMAP.md`:
- `lib/services/cloud_projects_service.dart` — FOUND
- `lib/ui/patterns_list_view.dart` — FOUND
- `lib/ui/tab_setup.dart` — FOUND
- `lib/ui/tab_steps.dart` — FOUND
- `lib/ui/tab_verifier_assistant.dart` — FOUND
- `lib/ui/studio_shell.dart` — FOUND
- Commity `c479641`, `f6e32ae`, `0481eb4` — obecne jako przodkowie `HEAD`
- `firestore.rules` — brak diffu (`0` linii)
- `flutter analyze` — `No issues found!`

---
*Phase: 05-wielowzorowosc-i-lista-wzorow*
*Completed: 2026-12-25*
