---
phase: "05"
fixed_at: "2026-12-26T07:10:00Z"
review_path: ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-REVIEW.md"
iteration: 1
findings_in_scope: 23
fixed: 23
skipped: 0
status: all_fixed
---

# Phase 05: Code Review Fix Report

**Fixed at:** 2026-12-26T07:10:00Z
**Source review:** `.planning/phases/05-wielowzorowosc-i-lista-wzorow/05-REVIEW.md`
**Iteration:** 1

**Summary:**
- Findings in scope: 23
- Fixed: 23
- Skipped: 0
- Verification: `/opt/flutter/bin/flutter analyze` (`No issues found!`), `/opt/flutter/bin/flutter test` (`43/43: All tests passed!`) — uruchomione na głównym drzewie roboczym (`/home/antigravity/bjankie1/dzierganie`, `use_worktrees: false`). `firestore.rules` pozostał bez zmian (`git diff -- firestore.rules` pusty).

## Fixed Issues

### CR-01: Utrata niezapisanych zmian przy zmianie wzoru lub wylogowaniu w trakcie aktywnego zapisu

**Files modified:** `lib/ui/studio_shell.dart`
**Commit:** `a2e3be4`
**Applied fix:** Dodano `_flushBeforeTransition` (czeka na aktywny timer lub `_activeSaveFuture` bez duplikowania zapisu), zastąpiono wszystkie 6 przejść sesji/wzoru (`_handleSignOut`, `copyAndApply`, `_openPatternsList`, `_createNewPattern`, `_openCloudPattern`, `_duplicateCloudPattern`) oraz wprowadzono niemodyfikowalne migawki `config`, `completedBodyRows`, `completedSleeveRows` i `notes` pobierane przed `await _cloudService.saveProject(...)`. Dodatkowo włączono `showSnackOnError: true` przy błędzie auto-save w tle (UI Top Fix #1).

### CR-02: Zamknięcie dialogu `D-07` kliknięciem w tło lub Escape cicho usuwa szkic gościa

**Files modified:** `lib/ui/patterns_list_view.dart`, `lib/ui/studio_shell.dart`
**Commit:** `c1a16b6`, `a2e3be4`
**Applied fix:** Ustawiono `barrierDismissible: false` i opakowano `AlertDialog` w `PopScope(canPop: false)` w `showGuestDraftOnSignInDialog`; w `StudioShell._bootstrapUserPatterns` zmieniono gałąź `else` na jawne `else if (choice == GuestDraftChoice.discardAndOpenLast)`.

### CR-03: Wartości `NaN` w `RaglanConfig.fromJson` i błędne typy w `mergePatch` powodują crash lub utratę konfiguracji

**Files modified:** `lib/engine/raglan_models.dart`
**Commit:** `d280db2`
**Applied fix:** Dodano walidację `isFinite` w `toD`/`toI` w `RaglanConfig.fromJson`. W `mergePatch` odrzucany jest klucz `'id'`, nieznane klucze oraz niepoprawne typy, wartości niefiniczne i nieznane identyfikatory enumów/ściegów (`_validStitches`, `_validRaglanStyles`), aby nigdy nie nadpisywać istniejących parametrów użytkowniczki wartościami domyślnymi.

### CR-04: Bezpośrednia zmiana `uid` w `_onAuthChanged` nie resetuje RAM (ryzyko wycieku danych między kontami)

**Files modified:** `lib/ui/studio_shell.dart`
**Commit:** `a2e3be4`
**Applied fix:** W `_onAuthChanged` dodano reset sesji (`_resetSessionToGuestStarter()`) przy bezpośredniej zmianie `_lastSignedInUid != user.uid` oraz czyszczenie `_autoSaveTimer`, `_pendingSaveAfterCurrent`, `_pendingShowError`, `_bootstrappedUid` i `_cloudProjects` w gałęzi `!auth.isAuthorized`.

### WR-01: `_renameCloudPattern` omija serializację zapisu, a operacje asynchroniczne listy nie weryfikują aktualności sesji

**Files modified:** `lib/ui/studio_shell.dart`
**Commit:** `a2e3be4`
**Applied fix:** Dodano licznik `_listRequestSeq` sprawdzany po każdym `await` i w blokach `catch` metod `_bootstrapUserPatterns` oraz `_refreshCloudProjects`, czyszczenie `_projectsErrorPl = null` przy udanym odświeżeniu, oczekiwanie na aktywny zapis przed `renameProject` oraz sprawdzanie `startedUid == _authService.state.user?.uid` po `await` w `_renameCloudPattern` i `_duplicateCloudPattern`.

### WR-02: Nieosiągalny kod zakończenia czapki (`bind_off`) dla `raglanStripSts` = 1 lub 2

**Files modified:** `lib/engine/raglan_engine.dart`
**Commit:** `d280db2`
**Applied fix:** Przeniesiono emisję alertu `bind_off` oraz instrukcji ściągnięcia czubka nitką do gałęzi `decrease_round` dla `extraCloseRounds == 0 && cr == crownRows` i usunięto martwe duplikaty z gałęzi `else`.

### WR-03: Ujemna liczba oczek (`-4 prawych`) przy generowaniu dziurek dla wąskiej plisy

**Files modified:** `lib/engine/raglan_engine.dart`
**Commit:** `d280db2`
**Applied fix:** Dodano warunki `bhWidth > 0 && cfg.bandSts >= bhWidth + 2` przed generowaniem `buttonholeRows` dla kardiganu.

### WR-04: Impossible-state guard — zbędna pętla `while` w `_buildHatPattern`

**Files modified:** `lib/engine/raglan_engine.dart`
**Commit:** `d280db2`
**Applied fix:** Zamieniono `var castOn` na `final castOn` i zastąpiono nieosiągalną pętlę `while` asercją `assert((castOn - 4 * stripSts) % 4 == 0);`.

### WR-05: Przycisk „Demo: przesunięty marker” zmienia niesąsiadujące sekcje i nie wyzwala diagnozy `shifted_marker`

**Files modified:** `lib/ui/tab_verifier_assistant.dart`
**Commit:** `c1a16b6`
**Applied fix:** Zmieniono parę modyfikowanych sekcji w `_loadShiftedMarkerDemo()` na sąsiadujące `'left_sleeve'` i `'raglan_3'` (z fallbackiem `keys[0]`/`keys[1]`).

### WR-06: Baner ukończenia całego wzoru pozostaje widoczny po odznaczeniu rzędu

**Files modified:** `lib/ui/tab_steps.dart`
**Commit:** `c1a16b6`
**Applied fix:** W `_syncOpenFocus()` dodano czyszczenie `_showAllDoneBanner = false`, gdy `findFirstIncompleteTarget(...).allDone` przestaje być `true`.

### WR-07: Brak anulowania `_performAutoScroll` przy ręcznej zmianie sekcji lub filtrów

**Files modified:** `lib/ui/tab_steps.dart`
**Commit:** `c1a16b6`
**Applied fix:** Dodano licznik `_autoScrollGeneration` przekazywany do `_performAutoScroll` (wraz z warunkiem `_section == _targetSection`) oraz inkrementowany przy ręcznych zmianach `SegmentedButton`, `ChoiceChip` i `FilterChip`.

### WR-08: Przycisk „Wyzeruj postęp” natychmiast usuwa wszystkie ukończone rzędy bez potwierdzenia

**Files modified:** `lib/ui/tab_steps.dart`, `test/phase5_flows_test.dart`
**Commit:** `c1a16b6`, `4a68005`
**Applied fix:** Dodano metodę `_confirmResetProgress` wyświetlającą `AlertDialog` z przyciskami `Zachowaj postęp` (`Key('reset_progress_cancel_btn')`) oraz `Wyzeruj postęp` (`Key('reset_progress_confirm_btn')`) o minimalnym rozmiarze `48×48px`.

### WR-09: Przycisk dodania zdjęcia odblokowuje się przed końcem `onApplyAiPatch` i brak walidacji rozmiaru/MIME pliku

**Files modified:** `lib/ui/tab_verifier_assistant.dart`
**Commit:** `c1a16b6`
**Applied fix:** Dodano strażnika `if (_analyzingImage) return;`, walidację rozszerzenia (`jpg`/`jpeg`/`png`/`webp`), limit rozmiaru `<= 10 MB` (via `file.lengthSync()` z `file_picker` `13.6.3` oraz `bytes.length`) oraz przeniesiono reset `_analyzingImage = false` do bloku `finally` po `await widget.onApplyAiPatch(...)`.

### WR-10: Podwójne wysyłanie ostatniego pytania użytkownika i ucinanie najnowszych wiadomości historii czatu AI

**Files modified:** `lib/ui/tab_verifier_assistant.dart`, `lib/services/gemini_knitting_service.dart`
**Commit:** `c1a16b6`
**Applied fix:** W `_sendChat()` przekazano do `askKnittingCoach` kopię `priorHistory` sprzed dodania bieżącego pytania, a w `GeminiKnittingService.askKnittingCoach` zmieniono `history.take(12)` na ostatnich 12 wiadomości (`history.sublist(history.length - 12)`).

### WR-11: Brak blokady podwójnego kliknięcia otwierającej zduplikowane dialogi CRUD

**Files modified:** `lib/ui/studio_shell.dart`
**Commit:** `a2e3be4`
**Applied fix:** Dodano strażnika `_isCrudDialogOpen` w blokach `try / finally` we wszystkich 4 metodach CRUD (`_createNewPattern`, `_renameCloudPattern`, `_duplicateCloudPattern`, `_deleteCloudPattern`).

### WR-12: Przycinanie `titlePl` i sprawdzanie limitów po długości UTF-16 (`substring`) zamiast `runes` / UTF-8

**Files modified:** `lib/engine/raglan_models.dart`, `lib/services/cloud_projects_service.dart`
**Commit:** `d280db2`
**Applied fix:** Dodano helper `truncateUtf16Safe` tnący po `runes` bez rozbijania par surogatów, zastosowano go w `buildBoundedCopyTitle`, `_boundedTitle` i `notes` oraz zastąpiono sprawdzanie `.length` pomiarem bajtowym `utf8.encode(...).length` dla `configJson`, `bodyJson` i `sleeveJson`.

### WR-13: Brak ograniczeń `min`/`max` w formularzu normalizacji wzoru i utrata precyzji 2 miejsc w `_NumField`

**Files modified:** `lib/ui/tab_setup.dart`
**Commit:** `c1a16b6`
**Applied fix:** Dodano jawne limity `min`/`max` zgodne z `RaglanConfig.fromJson` dla wszystkich 6 pól w `_buildOriginalPatternCard` oraz rozszerzono `_NumFieldState._fmt(double v)` do zachowania 2 miejsc po przecinku dla niezerowych setnych (np. `3,25` mm).

### WR-14: Nieobsłużone wyjątki `Clipboard.setData` w `UnauthorizedAccessPanel`

**Files modified:** `lib/ui/access_denied_panel.dart`
**Commit:** `c1a16b6`
**Applied fix:** Zabezpieczono `Clipboard.setData` blokiem `try / catch` w `_copyAdminEmail` (z bezpiecznym komunikatem `SnackBar` przy błędzie schowka) i przekierowano fallback z `_handleMailto` do `_copyAdminEmail`.

### IN-01: Nieużywany getter `RaglanConfig.progressStorageKey`

**Files modified:** `lib/engine/raglan_models.dart`
**Commit:** `d280db2`
**Applied fix:** Usunięto martwy getter `progressStorageKey` oraz nieużywany import `dart:convert`.

### IN-02: Brak przywracania pola po `blur` w `_PatternTitleField` i polach `deferCommit: false` oraz duplikacja `_NumField`/`_IntField`

**Files modified:** `lib/ui/tab_setup.dart`
**Commit:** `c1a16b6`
**Applied fix:** Dodano przywracanie wartości po utracie fokusu w `_NumFieldState`/`_IntFieldState` (dla `deferCommit: false` przy niepoprawnym zakresie) oraz w `_PatternTitleFieldState` (dla pustego tekstu po `blur`).

### IN-03: Cichy `catch (_)` w `CloudProjectsService.listProjects()` ukrywa uszkodzone dokumenty

**Files modified:** `lib/services/cloud_projects_service.dart`
**Commit:** `d280db2`
**Applied fix:** Dodano logowanie diagnostyczne `debugPrint('CloudProjectsService: pominięto uszkodzony dokument ${doc.id}');` bez danych osobowych ani treści notatek.

### IN-04: Przełączenie typu wyrobu na `GarmentType.hat` nie zeruje `_simulateKomin`

**Files modified:** `lib/ui/studio_shell.dart`
**Commit:** `a2e3be4`
**Applied fix:** Ustawiono `final komin = (simKomin ?? _simulateKomin) && next.garmentType != GarmentType.hat;` w `_requestConfigChange`.

### IN-05: Luka w pokryciu testów dla wyścigów `inFlight`, usuwania z aktywnym timerem i zamykania dialogu `D-07`

**Files modified:** `test/raglan_engine_test.dart`, `test/phase5_flows_test.dart`
**Commit:** `4a68005`
**Applied fix:** Dodano 4 testy jednostkowe (`CR-03`, `WR-02`, `WR-03`, `WR-12`) oraz 3 testy widgetowe (`CR-01`, `CR-02`, `CR-04`) wraz z asercjami anulowania/potwierdzenia dialogu `WR-08` i filtrowaniem `FakeCloudProjectsService.listProjects()` po `ownerId` (`43/43` zielonych testów).

---

_Fixed: 2026-12-26T07:10:00Z_
_Fixer: Antigravity (execution pass for 05-REVIEW.md)_
_Iteration: 1_
