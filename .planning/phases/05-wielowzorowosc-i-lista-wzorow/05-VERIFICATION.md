---
phase: 05-wielowzorowosc-i-lista-wzorow
verified: 2026-12-26T07:16:30Z
status: passed
score: 18/18 must-haves verified
covered_files:
  - ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-01-PLAN.md"
  - ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-01-SUMMARY.md"
  - ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-02-PLAN.md"
  - ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-02-SUMMARY.md"
  - ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-03-PLAN.md"
  - ".planning/phases/05-wielowzorowosc-i-lista-wzorow/05-03-SUMMARY.md"
  - "lib/engine/raglan_engine.dart"
  - "lib/engine/raglan_models.dart"
  - "lib/services/cloud_projects_service.dart"
  - "lib/services/gemini_knitting_service.dart"
  - "lib/ui/access_denied_panel.dart"
  - "lib/ui/patterns_list_view.dart"
  - "lib/ui/studio_shell.dart"
  - "lib/ui/tab_setup.dart"
  - "lib/ui/tab_steps.dart"
  - "lib/ui/tab_verifier_assistant.dart"
  - "pubspec.yaml"
  - "test/phase5_flows_test.dart"
  - "test/raglan_engine_test.dart"
  - "test/widget_test.dart"
covered_digest: "v4:sha256:d122b9221495073a61272e1769b148070d3b837eda55344fa23c377a6342dcbe"
behavior_unverified: 0
overrides_applied: 0
---

# Faza 05: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie — Raport weryfikacji

**Cel fazy:** Obsługa wielu nazwanych wzorów zapisywanych w Cloud Firestore, ekran listy wzorów, otwieranie ostatniego wzoru na starcie oraz czysty tryb gościa bez zapisu. (Uwaga: wstępny prototyp został już wdrożony na live; faza pozostaje otwarta w `ROADMAP.md` do czasu przejścia `discuss-phase` i ewentualnej korekty wg Open GSD.)
**Zweryfikowano:** `2026-12-26T07:16:30Z`
**Status:** `passed`
**Ponowna weryfikacja:** Nie — weryfikacja początkowa (po wykonaniu `05-01`, `05-02`, `05-03`, zatwierdzeniu live smoke testu `approved` oraz zamknięciu `23/23` uwag code review w `05-REVIEW-FIX.md`)

> **Kontekst live smoke testu i ponownego deployu:** Użytkownik wykonał już ręczny smoke test na żywej aplikacji `https://pracownia-raglanu-4827.web.app` (Task 3 `checkpoint:human-verify` w `05-03-PLAN.md`: Google Sign-In, Firestore `pracownia-raglanu-db`, przeładowanie karty, konto bez uprawnień, tryb gościa, dialogi `D-06`/`D-07`/`D-09`/`D-10`, inteligentne otwieranie `D-11`, reset po `Wyloguj` `D-08`) i zatwierdził go odpowiedzią **`approved`** (`2026-12-26`). Po poprawkach code review (`23/23`, w tym `d280db2`, `c1a16b6`, `a2e3be4`, `4a68005` oraz `01b1579` — `lib/ui/tab_verifier_assistant.dart` zmodyfikowany na dysku o `07:07:16Z`) wykonano ponowny produkcyjny build Web (`build/web/main.dart.js` o `07:11:53Z`, zawiera znaczniki `d06_copy_btn`, `d07_save_draft_btn`, `access_denied_mailto_btn`, `pracownia_last_project_`, `reset_progress_confirm_btn`, `10 MB`) oraz deploy `--only hosting` (HTTP `200`). Wszystkie 12 commitów fazy (`9e49cdb..01b1579`) zostało zweryfikowanych przez `gsd-tools.cjs query verify.commits` (`all_valid: true`).

## Osiągnięcie celu

### Obserwowalne prawdy (6 kryteriów sukcesu `ROADMAP.md` + decyzje `D-01..D-12` / `must_haves` z planów `05-01..05-03`)

| # | Prawda / Kontrakt | Status | Dowód w kodzie i testach |
| --- | --- | --- | --- |
| 1 | **SC-1 / PAT-01:** Wiele niezależnych wzorów w `knitting_projects` z unikalnym ID (`wzor_<timestamp>_<hex>`), nazwą (`1..120` znaków) i pełną konfiguracją. | ✓ VERIFIED | `CloudProjectsService.generatePatternId()` (`lib/services/cloud_projects_service.dart:58-65`), `_docId` z prefiksem `${uid}_` (linie 87-92), `kMaxPatternTitleLength = 120` (`lib/engine/raglan_models.dart:1`), `truncateUtf16Safe` po `runes` i limity bajtowe UTF-8 (`cloud_projects_service.dart:204-209`). Testy: `CR-03`, `WR-12`, `D-09/D-10`, live smoke test (`approved`). |
| 2 | **SC-2 / PAT-02:** Automatyczne otwieranie ostatnio otwartego wzoru na starcie (`pracownia_last_project_<uid>`). | ✓ VERIFIED | `_lastProjectPrefKey(uid)` oraz `await _prefsFuture` przed odczytem w `_bootstrapUserPatterns` (`lib/ui/studio_shell.dart:120, 238, 265-267`). Test: `signing in without guest edits opens pracownia_last_project_<uid> via awaited _prefsFuture (Pitfall 2)` (`test/phase5_flows_test.dart:889-932`) oraz zatwierdzony live smoke test. |
| 3 | **SC-3 / PAT-03 / D-12:** Ekran **Lista wzorów** pokazuje nazwę, datę utworzenia, postęp (ukończone rzędy), datę ostatniej zmiany oraz akcje: `Otwórz`, `Zmień nazwę`, `Duplikuj`, `Usuń`; sortowanie malejące po `updatedAt ?? createdAt` bez wyszukiwarki i filtrów; pusty stan `+ Utwórz pierwszy wzór`; usunięcie aktywnego wzoru anuluje oczekujący timer zapisu. | ✓ VERIFIED | `_PatternListCard` (`lib/ui/patterns_list_view.dart:827-995`) renderuje `Utworzono`, `Ostatnia zmiana` (`formatPolishDateTime(null) => 'Przed chwilą'`), `Ukończone rzędy: ${done} z ${total}`, 4 przyciski `>= 48px`; sortowanie w `cloud_projects_service.dart:174-178`; `_deleteCloudPattern` (`studio_shell.dart:793-803`) anuluje `_autoSaveTimer`, czyści `_pendingSaveAfterCurrent` i czeka na `_activeSaveFuture`. Testy: `widget_test.dart:7-11`, `phase5_flows_test.dart:1140-1400`. |
| 4 | **SC-4 / PAT-04 / D-05:** Debounced auto-save po zmianie parametrów (`800 ms`) i odznaczeniu rzędów (`350 ms`) z natychmiastowym zapisem przy zmianie ekranu oraz brakiem banera i ręcznych przycisków zapisu; serializacja zapisów. | ✓ VERIFIED | `_scheduleAutoSave` (`800 ms` w `studio_shell.dart:474, 538`, `350 ms` w `549, 558, 567`), `_flushBeforeTransition` w przejściach sesji/ekranu (linie 164, 498, 571, 593, 644, 677, 709) i serializacja `_activeSaveFuture` + `_pendingSaveAfterCurrent` + niemodyfikowalne migawki (linie 381-445). Grep negatywny: `Zapisz bieżący wzór w bazie: 0`, `onSaveCurrentDraft: 0`, `_saveCurrentDraftToCloud: 0`. Testy: `D-04/D-05` i `CR-01` (`maxConcurrentSaves == 1`). |
| 5 | **SC-5 / PAT-06:** Pełna praca w trybie gościa w pamięci bez zapisu do bazy i pamięci lokalnej (`SharedPreferences`). | ✓ VERIFIED | `_cloudService.canSync` chroni `listProjects`, `saveProject`, `deleteProject` (`cloud_projects_service.dart:75-79, 109, 192, 270`) oraz `_rememberLastProjectForUser` (`studio_shell.dart:123`). Testy: `widget_test.dart:13-150`, `phase5_flows_test.dart:832-887` (`prefs.getKeys()` puste, `cloud.saveCalls == 0`) i live smoke test. |
| 6 | **SC-6:** Testy widgetowe/jednostkowe, build produkcyjny Web i wdrożenie live przechodzą po uzgodnieniu `05-CONTEXT.md`. | ✓ VERIFIED | `/opt/flutter/bin/flutter analyze` → `No issues found! (ran in 1.7s)`. `/opt/flutter/bin/flutter test` → `43/43: All tests passed!` (`00:47`). `build/web/firebase-config.json` zawiera `"databaseId": "pracownia-raglanu-db"`. `curl` na `https://pracownia-raglanu-4827.web.app` zwraca HTTP `200`. Live smoke test zatwierdzony (`approved`). |
| 7 | **D-01 / PAT-05:** `firestore.rules` (audyt `5/5`, `81/81` testów emulatora) pozostają nietknięte; `CloudProjectsService` wykonuje operacje wyłącznie gdy `canSync` jest spełnione. | ✓ VERIFIED | `git diff -- firestore.rules` i `git status --short firestore.rules` puste (`0` linii zmian). Wdrożenie z `05-03` użyło wyłącznie `--only hosting`. Brak zapytań w stanie `!isAuthorized` potwierdzony w `phase5_flows_test.dart:406-407, 481-482`. |
| 8 | **D-02:** Zalogowany użytkownik spoza `allowed_users` może korzystać z kalkulatora, podglądu 3D/2D, instrukcji i weryfikatora w pamięci RAM, a `UnauthorizedAccessPanel` jasno to komunikuje. | ✓ VERIFIED | `UnauthorizedAccessPanel._defaultRamNotePl` (`lib/ui/access_denied_panel.dart:28-29`). Test w `phase5_flows_test.dart:443-455` udowadnia zmianę wyliczeń (`gaugeSts: 18 -> 22`) w RAM przy `cloud.saveCalls == 0`. |
| 9 | **D-03:** `PatternsListView`, `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView` renderują `UnauthorizedAccessPanel` (dla `isCheckingAccess || !isAuthorized` po strażnikach `!cloudConfigured` / `!isSignedIn`) z `SelectableText(kAdminEmailLower)`, bezpiecznym `mailto:` (`Uri(scheme: 'mailto', path: kAdminEmailLower)`) z fallbackiem `Clipboard.setData` w `try/catch`, przyciskiem `Kopiuj adres`, `Sprawdź ponownie` i `Wyloguj`. | ✓ VERIFIED | `lib/ui/access_denied_panel.dart:31-62, 206-276`; użycie w `patterns_list_view.dart:629-636`, `tab_setup.dart:124-130`, `tab_steps.dart:577-583`, `tab_verifier_assistant.dart:599-605`. Test: `phase5_flows_test.dart:389-520` (sprawdza wszystkie 4 widoki, 4 klucze `access_denied_*`, brak `'Tryb bez logowania'`, spinner `isCheckingAccess`). |
| 10 | **D-04:** Usunięto sekcję presetów z `TabSetupView`, zachowując `builtInPresets` (3 wpisy) w `raglan_engine.dart`; wzorem startowym aplikacji i pustego konta jest wyłącznie `wife_turquoise_cardigan`. | ✓ VERIFIED | Grep negatywny: `Gotowe projekty startowe: 0`, `onSelectPreset: 0`, `_selectPreset: 0`. `builtInPresets` w `lib/engine/raglan_engine.dart:17-172` posiada wszystkie 3 wpisy. Testy: `raglan_engine_test.dart:165-170`, `widget_test.dart:26, 62`, `phase5_flows_test.dart:551, 870-885`. |
| 11 | **D-06:** `RaglanConfig.hasStructuralDifferenceFrom(other)` ignoruje metadane/kolory/`mohairFuzz`/zapas motków i wykrywa zmiany konstrukcyjne (w tym `needleMm` i `ribNeedleMm`). Dla rozpoczętego wzoru (`completedRowsCount > 0`) zmiana strukturalna lub `onApplyAiPatch` wywołuje dialog 3-opcyjny (`d06_copy_btn`, `d06_reset_btn`, `d06_cancel_btn`); `_NumField`/`_IntField` mają `deferCommit: hasStartedProgress` z pre-callback `_focus.unfocus()` i `_suppressBlurCommit`. | ✓ VERIFIED | `lib/engine/raglan_models.dart:503-533`; `lib/ui/tab_setup.dart:305-672, 1144-1358`; `lib/ui/patterns_list_view.dart:328-407`; `lib/ui/studio_shell.dart:447-541, 840-856`; `lib/ui/tab_verifier_assistant.dart:201-208`. Testy: `raglan_engine_test.dart:222-271`, `phase5_flows_test.dart:622-829` (w tym `_IntField` i `onApplyAiPatch` zwracające `null`). |
| 12 | **D-07:** Przejście gość → uprawnione zalogowane konto z istniejącymi wzorami i `_hasUnsavedGuestEdits == true` wyświetla dialog wyboru (`d07_save_draft_btn`, `d07_discard_draft_btn`) zabezpieczony przed przypadkowym zamknięciem (`barrierDismissible: false`, `PopScope(canPop: false)`); na pustym koncie zapis następuje automatycznie. | ✓ VERIFIED | `lib/ui/patterns_list_view.dart:409-478`; `lib/ui/studio_shell.dart:250-288`. Testy: `phase5_flows_test.dart:832-1022` oraz `CR-02` (`1463-1509`: Escape i kliknięcie w tło nie zamykają dialogu). |
| 13 | **D-08:** Wylogowanie, utrata sesji oraz bezpośrednia zmiana `uid` (`A → B`) resetują stan RAM do `wife_turquoise_cardigan` (`0` rzędów), czyszczą listę wzorów oraz inkrementują `_sessionEpoch` (rotacja `ValueKey` na `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView`, czyszczenie czatu AI, zdjęcia i `_actualSections`). | ✓ VERIFIED | `_resetSessionToGuestStarter`, `_handleSignOut`, `_onAuthChanged` (`lib/ui/studio_shell.dart:131-219, 884, 914, 938`). Testy: `phase5_flows_test.dart:1025-1137` i `CR-04` (`1511-1558`). |
| 14 | **D-09:** `createNeutralConfigForType` generuje neutralne konfiguracje dla `cardigan`, `pullover`, `hat` (`7/7` niezmienników, zero skróconego zapisu); okno `+ Nowy wzór` ma wyłącznie pole `Nazwa wzoru` (`1..120`) oraz 4 `ChoiceChip`: `Kardigan`, `Sweter w okrążeniach`, `Czapka`, `Kopia bieżącego wzoru`. | ✓ VERIFIED | `lib/engine/raglan_engine.dart:174-312`; `lib/ui/patterns_list_view.dart:16-194`. Testy: `raglan_engine_test.dart:172-219`, `widget_test.dart:116-149`, `phase5_flows_test.dart:1197-1219`. |
| 15 | **D-10:** `buildBoundedCopyTitle` zawsze zachowuje sufiks `' (kopia)'` w limicie `120` znaków (bez rozbijania par surogatów UTF-16). Akcja `Duplikuj` przekazuje surowy `proj.titlePl` do `showCopyPatternNameDialog`, tworzy kopię `0%` i natychmiast ją otwiera. | ✓ VERIFIED | `lib/engine/raglan_models.dart:538-563`; `lib/ui/patterns_list_view.dart:209-224`; `lib/ui/studio_shell.dart:703-777` (sufiks dodawany dokładnie raz — brak podwójnego ` (kopia) (kopia)`). Testy: `raglan_engine_test.dart:273-309, 435-447`, `phase5_flows_test.dart:1311-1343`. |
| 16 | **D-11:** `findFirstIncompleteTarget` wyznacza `'body'` / `'sleeves'` / `allDone`; otwarcie wzoru (lista i auto-start) otwiera `Instrukcja` i przewija leniwy `SliverList.builder` do pierwszego nieukończonego rzędu (lub `Projekt` dla `0%`), a przy `allDone` pokazuje baner `'Wszystkie rzędy tego wzoru są ukończone.'`. | ✓ VERIFIED | `lib/engine/raglan_models.dart:568-601`; `lib/ui/studio_shell.dart:221-229, 643-658`; `lib/ui/tab_steps.dart:82-258, 498-535` (dynamiczny pomiar kart przez `_sliverListKey` + `_autoScrollGeneration`). Testy: `raglan_engine_test.dart:311-364`, `phase5_flows_test.dart:1229-1310` (rząd `46`, rękawy, `allDone`, `0%`). |
| 17 | **Prohibitions & bezpieczeństwo (`05-01..05-03`):** Brak zmian w `firestore.rules`; brak `package:web/` w `lib/`; `mailto:` wyłącznie ze stałej `kAdminEmailLower`; brak wycieku `FIREBASE_TOKEN`; brak deployu reguł; `build/web/firebase-config.json` zawiera `pracownia-raglanu-db`. | ✓ VERIFIED | `git diff -- firestore.rules` pusty; `grep -rn "package:web/" lib/` → `NONE`; `access_denied_panel.dart:52`; `build/web/firebase-config.json` zawiera `"databaseId": "pracownia-raglanu-db"` oraz `"firestoreDatabaseId": "pracownia-raglanu-db"`; `05-SECURITY.md` (`threats_open: 0`). |
| 18 | **Poprawki code review (`05-REVIEW-FIX.md`, `23/23`):** `CR-01..CR-04`, `WR-01..WR-14`, `IN-01..IN-05`, w tym `01b1579` (`file.lengthSync()` dla limitu `10 MB` zdjęcia w `tab_verifier_assistant.dart:158-159`), walidacja `isFinite` / `mergePatch`, `bind_off` czapki, dziurki dla `bandSts=0`, dialog potwierdzenia resetu postępu (`WR-08`), `sublist(history.length - 12)` w `GeminiKnittingService`. | ✓ VERIFIED | Zweryfikowano bezpośrednio w kodzie (`raglan_models.dart:367-497`, `raglan_engine.dart:555, 745, 1231`, `gemini_knitting_service.dart:173-175`, `tab_verifier_assistant.dart:114-121, 149-177, 242-252`, `tab_steps.dart:260-304`, `studio_shell.dart:193-198, 232, 328, 372-445, 580, 661, 704, 780`, `cloud_projects_service.dart:171, 204-209`) oraz w testach `43/43`. |

**Wynik:** `18/18` prawd zweryfikowanych (`0` obecnych z niezweryfikowanym zachowaniem, `0` luk).

### Wymagane artefakty (Poziomy 1–3: istnieje, merytoryczny, podpięty)

Potwierdzone przez `gsd-tools.cjs query verify.artifacts` dla wszystkich 3 planów (`05-01`: `5/5`, `05-02`: `6/6`, `05-03`: `2/2`):

| Artefakt | Oczekiwane | Status | Szczegóły |
| --- | --- | --- | --- |
| `pubspec.yaml` | `url_launcher: ^6.3.3` | ✓ VERIFIED | Linia `45`: `url_launcher: ^6.3.3`; brak bezpośredniego importu `package:web/` w `lib/`. |
| `lib/ui/access_denied_panel.dart` | `UnauthorizedAccessPanel` (pełny + kompaktowy) | ✓ VERIFIED | `322` linie, klucze `access_denied_mailto_btn`, `access_denied_copy_email_btn`, `access_denied_signout_btn`, `access_denied_recheck_btn`, `try/catch` na `launchUrl` i `Clipboard.setData`; podpięty w 4 widokach. |
| `lib/engine/raglan_models.dart` | `kMaxPatternTitleLength`, `hasStructuralDifferenceFrom`, `truncateUtf16Safe`, `buildBoundedCopyTitle`, `findFirstIncompleteTarget`, bezpieczne `fromJson`/`mergePatch` | ✓ VERIFIED | `966` linii, wywoływany w `cloud_projects_service.dart`, `patterns_list_view.dart`, `tab_setup.dart`, `tab_steps.dart`, `studio_shell.dart`. |
| `lib/engine/raglan_engine.dart` | `createNeutralConfigForType` + zachowane `builtInPresets` (3 wpisy) + poprawki `WR-02..WR-04` | ✓ VERIFIED | `2963` linie; `builtInPresets` zachowuje `wife_turquoise_cardigan`, `cable_pullover`, `raglan_hat`; `createNeutralConfigForType` podpięty w `studio_shell.dart:597-608`. |
| `lib/services/cloud_projects_service.dart` | Utwardzony CRUD z `!canSync`, `kMaxPatternTitleLength`, limitami UTF-8 i mapowaniem `FirebaseException` | ✓ VERIFIED | `290` linii, używa `truncateUtf16Safe`, `utf8.encode(...).length`, `debugPrint` w `catch`, komentarz o serializacji w `_flushCloudSave()`. |
| `lib/services/gemini_knitting_service.dart` | `askKnittingCoach` z oknem ostatnich 12 wiadomości (`WR-10`) | ✓ VERIFIED | `218` linii; `history.sublist(history.length - 12)` w liniach `173-175`. |
| `lib/ui/patterns_list_view.dart` | Lista bez banera ręcznego zapisu, `NewPatternChoice`, dialogi `D-06`/`D-07`/`D-09`/`D-10`/`D-12`, `UnauthorizedAccessPanel` | ✓ VERIFIED | `1015` linii; brak `onSaveCurrentDraft` i banera; `barrierDismissible: false` + `PopScope(canPop: false)` na dialogu `D-07`. |
| `lib/ui/tab_setup.dart` | Zakładka `Projekt` bez presetów, `deferCommit` + `_focus.unfocus()`, limity `min`/`max` w `_buildOriginalPatternCard`, `UnauthorizedAccessPanel` | ✓ VERIFIED | `1426` linii; `deferCommit: hasStartedProgress` wyłącznie na polach strukturalnych, bez `deferCommit` na motkach/`mohairFuzz`/`_PatternTitleField`. |
| `lib/ui/tab_steps.dart` | `openFocusToken`, `_performAutoScroll` z `_sliverListKey`, `_autoScrollGeneration`, dialog potwierdzenia resetu (`WR-08`), `Semantics` `48×48px`, `UnauthorizedAccessPanel` | ✓ VERIFIED | `1060` linii; `super.key` na `_BodyRowCard` i `_SleeveRowCard`; czyszczenie `_showAllDoneBanner` (`WR-06`). |
| `lib/ui/tab_verifier_assistant.dart` | `activeProjectId`, `onSignOut`, `photoPickerOverride`, async `onApplyAiPatch`, walidacja zdjęcia `<= 10 MB` (`file.lengthSync()`), `WR-05`, `WR-09`, `WR-10`, `UnauthorizedAccessPanel` | ✓ VERIFIED | `846` linii; reset `_analyzingImage` w `finally`; `priorHistory` przekazywane do `askKnittingCoach`. |
| `lib/ui/studio_shell.dart` | Opcjonalne DI, `await _prefsFuture`, `_flushBeforeTransition`, serializowane `_flushCloudSave`, `_resetSessionToGuestStarter`, `_handleSignOut`, `_listRequestSeq`, `_isCrudDialogOpen`, `D-04..D-12` | ✓ VERIFIED | `1167` linii; `ValueKey` z `_sessionEpoch` i `_activeProjectId` na wszystkich 3 edytowalnych zakładkach. |
| `test/raglan_engine_test.dart` | Testy jednostkowe silnika, helperów `05-01` i regresji `CR-03`, `WR-02`, `WR-03`, `WR-12` | ✓ VERIFIED | `450` linii; wszystkie testy przechodzą. |
| `test/widget_test.dart` | Testy desktop/mobile/trybu gościa dopasowane do `D-04` i `D-09` | ✓ VERIFIED | `152` linie; `4/4` testy przechodzą. |
| `test/phase5_flows_test.dart` | Pełna suita przepływów `D-01..D-12`, `PAT-06` oraz regresji `CR-01`, `CR-02`, `CR-04` | ✓ VERIFIED | `1561` linii; Fake DI (`FakeUser`, `FakeAuthAllowlistService`, `FakeCloudProjectsService`, `FakeGeminiKnittingService`); wszystkie testy przechodzą. |

### Weryfikacja kluczowych połączeń (Key Links)

Potwierdzone przez `gsd-tools.cjs query verify.key-links` (`05-01`: `4/4`, `05-02`: `7/7`, `05-03`: `4/4` — łącznie `15/15`):

| Od | Do | Przez | Status | Szczegóły |
| --- | --- | --- | --- | --- |
| `lib/ui/access_denied_panel.dart` | `lib/services/auth_allowlist_service.dart` | `kAdminEmailLower`, `AuthSessionState` | ✓ WIRED | Import i użycie w `SelectableText`, `mailto:`, `Clipboard.setData`. |
| `lib/ui/access_denied_panel.dart` | `pubspec.yaml` (`url_launcher`) | `launchUrl(Uri(scheme: 'mailto', path: kAdminEmailLower))` | ✓ WIRED | `lib/ui/access_denied_panel.dart:3, 52-55`. |
| `lib/engine/raglan_engine.dart` | `lib/engine/raglan_models.dart` | `createNeutralConfigForType` zwraca `RaglanConfig` | ✓ WIRED | Obsługuje wszystkie 3 wartości `GarmentType.values`. |
| `test/raglan_engine_test.dart` | `lib/engine/raglan_engine.dart` | `compressedNotationRe` i `invariants.allPassed` | ✓ WIRED | Weryfikuje `7/7` dla korpusu i rękawów wszystkich neutralnych typów. |
| `lib/ui/studio_shell.dart` | `lib/ui/patterns_list_view.dart` | `showCreatePatternDialog`, `showCopyPatternNameDialog`, `showProgressConflictDialog`, `showGuestDraftOnSignInDialog` | ✓ WIRED | Wszystkie 4 dialogi wywoływane z `StudioShell` ze strażnikami `_isCrudDialogOpen` / `_isProgressDialogOpen`. |
| `lib/ui/studio_shell.dart` | `lib/ui/tab_steps.dart` | `openFocusToken` | ✓ WIRED | Inkrementowane w `_openTargetProject` i `_openCloudPattern` dla `completedRowsCount > 0`. |
| `lib/ui/studio_shell.dart` | `lib/ui/tab_verifier_assistant.dart` | `ValueKey('verifier_${_sessionEpoch}_$_activeProjectId')`, `activeProjectId`, `_handleApplyAiPatch` | ✓ WIRED | Linie `937-948` w `studio_shell.dart`. |
| `lib/ui/patterns_list_view.dart` | `lib/ui/access_denied_panel.dart` | `UnauthorizedAccessPanel` (`compact: false`) | ✓ WIRED | Linie `629-636`. |
| `lib/ui/tab_setup.dart` | `lib/ui/access_denied_panel.dart` | `UnauthorizedAccessPanel` (`compact: true`) | ✓ WIRED | Linie `124-130`. |
| `lib/ui/tab_steps.dart` | `lib/ui/access_denied_panel.dart` | `UnauthorizedAccessPanel` (`compact: true`) | ✓ WIRED | Linie `577-583`. |
| `lib/ui/tab_verifier_assistant.dart` | `lib/ui/access_denied_panel.dart` | `UnauthorizedAccessPanel` (`compact: true`) | ✓ WIRED | Linie `599-605`. |
| `test/phase5_flows_test.dart` | `lib/ui/studio_shell.dart` | DI `authService:`, `cloudService:`, `geminiService:` | ✓ WIRED | Wstrzyknięte fake implementacje bez live Firebase. |
| `test/phase5_flows_test.dart` | `lib/ui/access_denied_panel.dart` | klucze `access_denied_*` | ✓ WIRED | Zweryfikowane na wszystkich 4 ekranach. |
| `test/widget_test.dart` | `lib/ui/patterns_list_view.dart` | etykieta `'Czapka'` w dialogu `+ Nowy wzór` | ✓ WIRED | `test/widget_test.dart:128`. |
| `web/firebase-config.json` | `build/web/firebase-config.json` | `flutter build web --release` | ✓ WIRED | `build/web/firebase-config.json` zawiera `"databaseId": "pracownia-raglanu-db"` (`2` trafienia). |

### Śledzenie przepływu danych (Poziom 4)

| Artefakt | Zmienna / Źródło danych | Łańcuch przepływu | Produkuje realne dane | Status |
| --- | --- | --- | --- | --- |
| `StudioShell` → `PatternsListView` | `_cloudProjects` | `CloudProjectsService.listProjects()` (`db.collection('knitting_projects').where('ownerId', isEqualTo: user.uid).get()`) → `SavedCloudProject` → `_PatternListCard` | Tak | ✓ FLOWING |
| `StudioShell` → `CloudProjectsService` | `_config`, `_completedBodyRows`, `_completedSleeveRows`, `_activeNotes` | Edycja w `TabSetupView` / `TabStepsView` / `TabVerifierAssistantView` → `_requestConfigChange` / `_toggle*Row` → `_scheduleAutoSave` → migawka w `_flushCloudSave()` → `ref.set`/`ref.update` | Tak | ✓ FLOWING |
| `StudioShell` → `SharedPreferences` | `pracownia_last_project_<uid>` | `_rememberLastProjectForUser` (tylko gdy `canSync`) → `await _prefsFuture` w `_bootstrapUserPatterns` → wybór `target` | Tak | ✓ FLOWING |
| `TabVerifierAssistantView` | `onApplyAiPatch` | Zdjęcie (`<= 10 MB`, `jpg/jpeg/png/webp`) → `GeminiKnittingService.extractConfigFromImage` → `StudioShell._handleApplyAiPatch` → `mergePatch` → `_requestConfigChange` → `D-06` / aktualizacja modelu i zapis | Tak | ✓ FLOWING |

### Sprawdzenia behawioralne i statyczne (Spot-Checks)

| Zachowanie / Kontrola | Komenda | Wynik | Status |
| --- | --- | --- | --- |
| Analiza statyczna Dart/Flutter | `/opt/flutter/bin/flutter analyze` | `No issues found! (ran in 1.7s)` | ✓ PASS |
| Pełna suita testów (jednostkowe, widgetowe, przepływy i regresje) | `/opt/flutter/bin/flutter test` | `00:47 +43: All tests passed!` | ✓ PASS |
| Konfiguracja bazy w buildzie Web | `cat build/web/firebase-config.json` | Zawiera `"databaseId": "pracownia-raglanu-db"` i `"firestoreDatabaseId": "pracownia-raglanu-db"` | ✓ PASS |
| Obecność zmian Fazy 5 w skompilowanym bundle Web | `grep -c` na `build/web/main.dart.js` | `d06_copy_btn: 1`, `d07_save_draft_btn: 1`, `access_denied_mailto_btn: 1`, `pracownia_last_project_: 2`, `reset_progress_confirm_btn: 1`, `10 MB: 1` (mtime `07:11:53Z` > mtime źródeł `<= 07:07:16Z`) | ✓ PASS |
| Brak modyfikacji `firestore.rules` | `git diff -- firestore.rules && git status --short firestore.rules` | Pusty wynik (`0` linii zmian) | ✓ PASS |
| Dostępność żywej aplikacji | `curl -sS -o /dev/null -w "%{http_code}\n" https://pracownia-raglanu-4827.web.app` | `200` | ✓ PASS |
| Walidacja commitów fazy | `gsd-tools.cjs query verify.commits ...` | `all_valid: true` (`12/12` commitów: `9e49cdb..01b1579`) | ✓ PASS |
| Ręczny live smoke test (Google OAuth, `pracownia-raglanu-db`, przeładowanie, konto bez uprawnień, tryb gościa) | Task 3 `checkpoint:human-verify` (`05-03-PLAN.md`) | Zatwierdzone przez użytkownika: `approved` (`2026-12-26`) | ✓ PASS |

### Pokrycie wymagań (`REQUIREMENTS.md`)

| Wymaganie | Plan źródłowy | Opis | Status | Dowód |
| --- | --- | --- | --- | --- |
| `PAT-01` | `05-01`, `05-02`, `05-03` | Wiele niezależnych wzorów (`1..120` znaków) w `knitting_projects` z zachowaniem `firestore.rules`. | ✓ SATISFIED | `generatePatternId()`, `saveProject()`, `kMaxPatternTitleLength`, `truncateUtf16Safe`, `D-09`, `43/43` testów, live smoke test. |
| `PAT-02` | `05-01`, `05-02`, `05-03` | Automatyczne otwieranie ostatniego wzoru (`pracownia_last_project_<uid>`); auto-zapis startowego na pustym koncie. | ✓ SATISFIED | `await _prefsFuture`, `_bootstrapUserPatterns`, `_openTargetProject` (`D-11`), testy `Pitfall 2` i `empty account auto-saves starter`. |
| `PAT-03` | `05-02`, `05-03` | Ekran **Lista wzorów** z nazwą, datą utworzenia, postępem rzędów i datą ostatniej zmiany. | ✓ SATISFIED | `_PatternListCard` (`patterns_list_view.dart:827-995`), `formatPolishDateTime`, test `D-12`. |
| `PAT-04` | `05-01`, `05-02`, `05-03` | Debounced auto-save (`800 ms` / `350 ms`) i akcje: `Otwórz`, `Zmień nazwę`, `Duplikuj`, `Usuń`, `Wróć do aktualnego wzoru`. | ✓ SATISFIED | `_scheduleAutoSave`, `_flushBeforeTransition`, `_flushCloudSave`, `_renameCloudPattern`, `_duplicateCloudPattern`, `_deleteCloudPattern`, testy `D-04/D-05/D-10/D-12/CR-01`. |
| `PAT-05` | `05-01`, `05-02`, `05-03` | Dostęp do listy wzorów i zapisów w bazie wymaga Google Sign-In i obecności na `allowed_users`. | ✓ SATISFIED | Nietknięte `firestore.rules`, guardy `canSync`, `UnauthorizedAccessPanel` w 4 widokach, testy `D-01/D-02/D-03`, live smoke test. |
| `PAT-06` | `05-02`, `05-03` | Czysty tryb gościa w pamięci RAM bez zapisu do bazy ani `SharedPreferences`. | ✓ SATISFIED | Zero zapisów w trybie gościa potwierdzone w `test/widget_test.dart`, `test/phase5_flows_test.dart:832-887` i live smoke teście. |

Brak osieroconych wymagań (wszystkie `PAT-01..PAT-06` przypisane do planów `05-01..05-03`).

### Skan anty-wzorców i długu technicznego

Brak markerów `TBD`, `FIXME`, `XXX`, `TODO`, `HACK`, `PLACEHOLDER` ani stubów (`coming soon`, `not yet implemented`, `not available`) we wszystkich 10 sprawdzonych plikach źródłowych. Wyniki `return null;` występują wyłącznie jako prawidłowe wczesne wyjścia lub sygnalizatory „brak błędu / anulowano”.

| Plik | Linia | Wzorzec / Uwaga | Poziom | Wpływ |
| --- | --- | --- | --- | --- |
| `lib/ui/studio_shell.dart` | `298`, `356` | Włączenie surowego `$e` w komunikacie błędu pobierania/odświeżania listy wzorów (zgodne ze wzorcem `{opis}` w `05-UI-SPEC.md`). | ℹ️ Info | Brak wpływu na funkcjonalność i bezpieczeństwo; opcjonalnie w przyszłości można zmapować na krótszy opis bez szczegółów wyjątku. |
| `lib/ui/studio_shell.dart` | `805-813` | Brak ponownego sprawdzenia `startedUid == _authService.state.user?.uid` po `await _cloudService.deleteProject(...)`. | ℹ️ Info | Bezpieczne w praktyce, ponieważ `proj.projectId == activeDocId` po wylogowaniu lub zmianie `uid` zwraca `false` (inny prefiks `uid_`). |
| `lib/ui/tab_setup.dart` | `405`, `435` | `DropdownButtonFormField` korzysta z `initialValue` (przy anulowaniu `D-06` klucz `TabSetupView` się nie zmienia). | ℹ️ Info | Poza zakresem regresji zgłaszanych w Fazie 5; warte uwagi przy przyszłych pracach nad formularzem `TabSetupView`. |

### Wymagana weryfikacja ręczna

Brak zaległych pozycji wymagających weryfikacji przez użytkownika:
- Ręczny smoke test na żywej aplikacji `https://pracownia-raglanu-4827.web.app` (Task 3 `checkpoint:human-verify` w `05-03-PLAN.md`) obejmujący Google Sign-In, Firestore `pracownia-raglanu-db`, przeładowanie karty, konto spoza `allowed_users` (`mailto:` / kopiowanie / `Wyloguj`), tryb gościa, dialogi `D-06`/`D-07`/`D-09`/`D-10`, inteligentne otwieranie `D-11` i reset RAM `D-08` został już wykonany i zatwierdzony odpowiedzią **`approved`**.
- Brak nierozstrzygniętych prawd `behavior_unverified`.

### Podsumowanie luk

Brak luk blokujących ani ostrzeżeń. Cel Fazy 05 został osiągnięty w kodzie, potwierdzony `43/43` testami automatycznymi, czystą analizą statyczną, wdrożeniem produkcyjnym `--only hosting` (`HTTP 200`, `pracownia-raglanu-db`, nietknięte `firestore.rules`) oraz zatwierdzonym live smoke testem.

---

_Zweryfikowano: 2026-12-26T07:16:30Z_
_Weryfikator: agent (gsd-verifier)_
