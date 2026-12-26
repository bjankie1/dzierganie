---
phase: 261226-bvy-ciagle-zaznaczanie-i-cofanie-rzedow-z-ro
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/engine/raglan_models.dart
  - lib/services/cloud_projects_service.dart
  - lib/ui/studio_shell.dart
  - lib/ui/tab_steps.dart
  - test/raglan_engine_test.dart
  - test/phase5_flows_test.dart
autonomous: true
requirements:
  - QUICK-261226-bvy

estimate:
  tokens: 40000
  raw_tokens: 40000
  tasks: 2
  confidence: low

must_haves:
  truths:
    - "Model postępu używa wyłącznie 2 ciągłych kursorów całkowitych (`lastCompletedBodyRow`, `lastCompletedSleeveRow`) per D-01: zaznaczenie rzędu `k > cursor` oznacza cały prefiks `1..k`, a kliknięcie ukończonego rzędu `k <= cursor` cofa kursor do `k - 1`."
    - "Dla kardiganu i swetra rękawy odblokowują się dopiero po ukończeniu rzędu podziału pod pachą (`phase == 'underarm_split'`, `splitRow`); przed `splitRow` checkboxy i kliknięcia kart rękawów są zablokowane, widoczny jest baner informacyjny z numerem `splitRow`, a kursor rękawów jest wymuszany jako `0`. Po `splitRow` korpus i rękawy można dziergać równolegle; cofnięcie korpusu poniżej `splitRow` zeruje kursor rękawów, a cofnięcie do `>= splitRow` zachowuje postęp rękawów. Dla `GarmentType.hat` `lastCompletedSleeveRow` zawsze wynosi `0`."
    - "Zgodność z niezmienionymi regułami `firestore.rules` jest zachowana 1:1 (D-01): `CloudProjectsService.saveProject` zapisuje `'[]'` dla kursora `0` lub `'[$cursor]'` dla kursora `> 0` (długość `2..4096`), a `CloudProjectsService.listProjects` odczytuje zarówno stare tablice `[1,2,3,4]`, jak i nowe `[4]` biorąc wartość `max` i przepuszczając wynik przez `clampContiguousProgress`."
    - "W `TabStepsView` opisy rzędów korpusu i rękawów renderują się przez `Text.rich` (`height: 1.5`, bez przejmowania kliknięć karty `InkWell`) wewnątrz `_InstructionStepBlock`: podział po `'\\n'`, pogrubiony nagłówek strefy `<Zone>` nad treścią kroku, rozbicie `' -> '` na osobne linie z prefiksem `'• '` i zachowaniem podświetlenia tokenów `M1R`, `M1L`, `P1`, `P2`, `M1..M8`, `DS`, `GSR`; limit `jumps` w `_performAutoScroll` wynosi `28`."
    - "`/opt/flutter/bin/flutter analyze` zwraca `0` problemów, `/opt/flutter/bin/flutter test` przechodzi w 100% (`All tests passed!`), build web bez `--dart-define` zawiera `pracownia-raglanu-db` w `build/web/firebase-config.json`, `https://pracownia-raglanu-4827.web.app` odpowiada `HTTP 200`, a `git diff -- firestore.rules` jest pusty."
  artifacts:
    - path: lib/engine/raglan_models.dart
      provides: "Helpery domenowe `underarmSplitRowNumber`, `clampContiguousProgress`, `toggleContiguousBodyRow`, `toggleContiguousSleeveRow` oraz zaktualizowana funkcja `findFirstIncompleteTarget` dla dwóch kursorów `int`"
    - path: lib/services/cloud_projects_service.dart
      provides: "`SavedCloudProject` z `lastCompletedBodyRow` i `lastCompletedSleeveRow`, statyczne helpery `encodeRowCursor` i `decodeMaxRowCursor`, kompatybilny zapis `'[]'`/`'[$cursor]'` oraz migracja starych tablic `[1,2,4]` przez `max` i `clampContiguousProgress`"
    - path: lib/ui/studio_shell.dart
      provides: "Stan `_lastCompletedBodyRow` i `_lastCompletedSleeveRow`, obsługa ciągłego zaznaczania/cofania i blokady rękawów w `_toggleBodyRow`/`_toggleSleeveRow` oraz niezmieniona kolejka zapisu `_flushCloudSave` z niemutowalnymi migawkami `int`"
    - path: lib/ui/tab_steps.dart
      provides: "Widok ciągłego postępu na `int`, baner i blokada checkboxów/kart rękawów przed `splitRow`, zaktualizowane etykiety `Semantics`, widget `_InstructionStepBlock`, `Text.rich` (`height: 1.5`) w `_HighlightedInstructionText` oraz limit `jumps >= 28` w `_performAutoScroll`"
    - path: test/raglan_engine_test.dart
      provides: "Testy jednostkowe helperów ciągłego postępu, blokady/równoległości rękawów, cofania powyżej i poniżej `splitRow`, `findFirstIncompleteTarget` na kursorach oraz `encodeRowCursor`/`decodeMaxRowCursor`"
    - path: test/phase5_flows_test.dart
      provides: "Zaktualizowane mocki i asercje na kursory `int` oraz nowe testy widgetowe ciągłego zaznaczania/cofania, blokady i odblokowania rękawów, wielowierszowego formatowania bez surowych `' -> '` i auto-scrollu do `Rząd 46`"
  key_links:
    - from: lib/ui/studio_shell.dart
      to: lib/engine/raglan_models.dart
      via: "Wywołania `clampContiguousProgress`, `toggleContiguousBodyRow` i `toggleContiguousSleeveRow` przy wczytaniu i przełączaniu rzędów"
    - from: lib/ui/studio_shell.dart
      to: lib/services/cloud_projects_service.dart
      via: "Przekazywanie `lastCompletedBodyRow` i `lastCompletedSleeveRow` do `saveProject` i odczyt z `SavedCloudProject`"
    - from: lib/ui/studio_shell.dart
      to: lib/ui/tab_steps.dart
      via: "Parametry `lastCompletedBodyRow` i `lastCompletedSleeveRow` w konstruktorze `TabStepsView`"
    - from: lib/ui/tab_steps.dart
      to: lib/engine/raglan_models.dart
      via: "Wywołania `underarmSplitRowNumber` (blokada rękawów) i `findFirstIncompleteTarget` (auto-scroll D-11)"
    - from: lib/services/cloud_projects_service.dart
      to: firestore.rules
      via: "Pola wire `completedBodyRowsJson` i `completedSleeveRowsJson` zapisywane jako `'[]'` lub `'[$cursor]'` (długość `2..4096`) bez modyfikacji reguł"
---

<objective>
Uprościć model postępu rzędów w Pracowni Raglanu do dwóch ciągłych kursorów całkowitych (`lastCompletedBodyRow`, `lastCompletedSleeveRow`) z fizyczną blokadą rękawów przed podziałem pod pachą (`underarm_split`) i równoległym dzierganiem korpusu oraz rękawów po podziale, bez żadnej zmiany `firestore.rules` (`D-01`), oraz poprawić czytelność opisów rzędów w `TabStepsView` (wielowierszowe bloki stref, rozbicie `' -> '` na wypunktowanie `'• '`, `Text.rich` z `height: 1.5`, limit auto-scrollu `28`).

Purpose: Zapewnić zgodność działania listy kroków z fizyczną kolejnością dziergania raglanu od góry (brak "dziur" w odhaczonych rzędach, bezpieczna blokada rękawów przed podziałem, równoległość po podziale) oraz wyeliminować ściśnięte, nieczytelne bloki tekstu i przechwytywanie kliknięć w opisach rzędów.
Output: Zaktualizowane pliki modelu, serwisu Firestore, powłoki i widoku kroków, rozszerzone testy jednostkowe i widgetowe oraz wdrożenie produkcyjne wyłącznie na Firebase Hosting (`pracownia-raglanu-4827`).
</objective>

<execution_context>
@~/.gemini/antigravity/gsd-core/workflows/execute-plan.md
@~/.gemini/antigravity/gsd-core/templates/summary.md
</execution_context>

<context>
@.planning/STATE.md
@lib/engine/raglan_models.dart
@lib/services/cloud_projects_service.dart
@lib/ui/studio_shell.dart
@lib/ui/tab_steps.dart
@test/raglan_engine_test.dart
@test/phase5_flows_test.dart
</context>

<tasks>

<task type="auto" tdd="true">
  <name>Task 1: Dwa ciągłe kursory postępu z blokadą rękawów po podziale, kompatybilność Firestore bez zmian reguł, czytelne bloki instrukcji w TabStepsView i testy</name>
  <files>
    lib/engine/raglan_models.dart
    lib/services/cloud_projects_service.dart
    lib/ui/studio_shell.dart
    lib/ui/tab_steps.dart
    test/raglan_engine_test.dart
    test/phase5_flows_test.dart
  </files>
  <behavior>
    - `underarmSplitRowNumber(pattern)` zwraca `rowNumber` pierwszego rzędu z `phase == 'underarm_split'` (tj. `totalYokeRows + 1`) dla `cardigan` i `pullover` z niepustą listą `sleeveRows`, a `null` dla `GarmentType.hat` lub braku rękawów.
    - `clampContiguousProgress(pattern, lastBodyRow: b, lastSleeveRow: s)` ogranicza `body` do `0..maxBodyRow`, a `sleeve` ustawia na `0`, gdy brak rękawów / `GarmentType.hat` / `splitRow == null` / `clampedBody < splitRow`, w przeciwnym razie ogranicza do `0..maxSleeveRow`.
    - `toggleContiguousBodyRow` realizuje prefiksowe zaznaczanie i cofanie: `1..4 -> tap 10 -> 1..10` (zachowuje `currentSleeve`), `1..10 -> tap 6 -> 1..5`; cofnięcie `body` poniżej `splitRow` zeruje `sleeve` do `0`, a cofnięcie do `>= splitRow` zachowuje `currentSleeve`.
    - `toggleContiguousSleeveRow` zwraca `0`, gdy `hat` / brak rękawów / `splitRow == null` / `currentBody < splitRow`; po odblokowaniu (`currentBody >= splitRow`, także przed końcem korpusu) działa ciągle (`tappedRow <= currentSleeve -> tappedRow - 1`, `tappedRow > currentSleeve -> tappedRow`).
    - `findFirstIncompleteTarget(pattern, lastCompletedBodyRow, lastCompletedSleeveRow)` zwraca pierwszy rząd korpusu z `rowNumber > clamped.body`, albo (gdy cały korpus ukończony i są rękawy) pierwsze okrążenie rękawa z `rowNumber > clamped.sleeve`, albo `allDone: true` i `rowNumber: null`.
    - `CloudProjectsService.encodeRowCursor(cursor)` zwraca `'[]'` dla `cursor <= 0` i `'[$cursor]'` dla `cursor > 0`; `CloudProjectsService.decodeMaxRowCursor(raw)` obsługuje zarówno stare tablice `[1,2,4]` (`-> 4`), jak i nowe `[4]` (`-> 4`), `[]` (`-> 0`) i niepoprawne wartości (`-> 0`), a `listProjects` przepuszcza parę przez `clampContiguousProgress`.
    - W `TabStepsView` widok sekcji rękawów przed wykonaniem `splitRow` wyświetla baner informacyjny z numerem `splitRow`, zachowuje czytelny opis okrążeń, ale blokuje checkboxy i `InkWell.onTap` (`onChanged: null`, `onTap: null`); etykiety `Semantics` jasno rozróżniają zaznaczanie prefiksu i cofanie od rzędu `k`.
    - Każda instrukcja rzędu w `_BodyRowCard` i `_SleeveRowCard` renderuje się przez `_InstructionStepBlock` i `Text.rich` (`height: 1.5`) z podziałem po `'\n'`, pogrubionym nagłówkiem `<Zone>` nad treścią kroku oraz rozbiciem `' -> '` (gdy >= 2 podkroki) na osobne linie z prefiksem `'• '` (z zachowaniem podświetlenia tokenów `M1R`, `M1L`, `P1`, `P2`, `M1..M8`, `DS`, `GSR`).
  </behavior>
  <action>
    Nie modyfikuj pliku `firestore.rules` ani `lib/ui/patterns_list_view.dart` (`patterns_list_view.dart` korzysta wyłącznie z `completedRowsCount`, `totalRowsCount`, `completedBodyCount`, `totalBodyCount`, `completedSleeveCount` i `totalSleeveCount`).

    1. **`lib/engine/raglan_models.dart` (per D-01):**
       - Bezpośrednio przed `findFirstIncompleteTarget` (linie ~565–601) dodaj cztery helpery domenowe:
         - `int? underarmSplitRowNumber(CompiledPattern pattern)`: zwróć `null`, gdy `pattern.config.garmentType == GarmentType.hat || pattern.sleeveRows.isEmpty`; w przeciwnym razie przeiteruj `pattern.rows` i zwróć `r.rowNumber` pierwszego rzędu z `r.phase == 'underarm_split'`, albo `null`.
         - `({int body, int sleeve}) clampContiguousProgress(CompiledPattern pattern, {required int lastBodyRow, required int lastSleeveRow})`: oblicz `maxBody = pattern.rows.isNotEmpty ? pattern.rows.last.rowNumber : 0`, `clampedBody = lastBodyRow.clamp(0, maxBody)`, `hasSleeves = pattern.config.garmentType != GarmentType.hat && pattern.sleeveRows.isNotEmpty`, `splitRow = underarmSplitRowNumber(pattern)`. Gdy `!hasSleeves || splitRow == null || clampedBody < splitRow`, zwróć `(body: clampedBody, sleeve: 0)`. W przeciwnym razie oblicz `maxSleeve = pattern.sleeveRows.last.rowNumber` i zwróć `(body: clampedBody, sleeve: lastSleeveRow.clamp(0, maxSleeve))`.
         - `({int body, int sleeve}) toggleContiguousBodyRow(CompiledPattern pattern, {required int currentBody, required int currentSleeve, required int tappedRow})`: najpierw wywołaj `clampContiguousProgress`, wylicz `maxBody` i `splitRow`. Gdy `tappedRow <= clamped.body` (cofnięcie), ustaw `nextBody = (tappedRow - 1).clamp(0, maxBody)` i `nextSleeve = (splitRow != null && nextBody < splitRow) ? 0 : clamped.sleeve`. Gdy `tappedRow > clamped.body` (zaznaczenie do przodu), ustaw `nextBody = tappedRow.clamp(0, maxBody)` i zachowaj `nextSleeve = clamped.sleeve`.
         - `int toggleContiguousSleeveRow(CompiledPattern pattern, {required int currentBody, required int currentSleeve, required int tappedRow})`: sprawdź `hasSleeves` i `splitRow`; gdy `!hasSleeves || splitRow == null || currentBody < splitRow`, zwróć `0` (blokada przed podziałem pod pachą). W przeciwnym razie oblicz `maxSleeve = pattern.sleeveRows.last.rowNumber`, `clampedSleeve = currentSleeve.clamp(0, maxSleeve)` i zwróć `(tappedRow - 1).clamp(0, maxSleeve)` dla `tappedRow <= clampedSleeve` albo `tappedRow.clamp(0, maxSleeve)` dla `tappedRow > clampedSleeve`.
       - Zaktualizuj sygnaturę i ciało `findFirstIncompleteTarget(CompiledPattern pattern, int lastCompletedBodyRow, int lastCompletedSleeveRow)`: najpierw przelicz `clamped = clampContiguousProgress(pattern, lastBodyRow: lastCompletedBodyRow, lastSleeveRow: lastCompletedSleeveRow)`, znajdź pierwszy rząd w `pattern.rows` z `r.rowNumber > clamped.body` (zwracając `section: 'body'`), potem (jeśli `hasSleeves`) pierwszy element w `pattern.sleeveRows` z `r.rowNumber > clamped.sleeve` (zwracając `section: 'sleeves'`), albo `(section: 'body', rowNumber: null, index: 0, allDone: true)`.

    2. **`lib/services/cloud_projects_service.dart` (per D-01, zgodność z `firestore.rules`):**
       - W `SavedCloudProject` zastąp pola `completedBodyRows` i `completedSleeveRows` (zbiory `Set<int>`) polami `final int lastCompletedBodyRow;` i `final int lastCompletedSleeveRow;`. Pozostaw pola licznikowe `completedBodyCount`, `totalBodyCount`, `completedSleeveCount`, `totalSleeveCount` oraz gettery `completedRowsCount` i `totalRowsCount` bez zmian nazw.
       - Dodaj dwie metody statyczne ułatwiające testy jednostkowe i gwarantujące spójność formatu wire:
         - `static String encodeRowCursor(int cursor)`: zwróć `'[]'`, gdy `cursor <= 0` (długość `2`), albo `'[$cursor]'`, gdy `cursor > 0` (np. `'[45]'`, długość `4` — mieści się w wymaganym przez `firestore.rules` zakresie `2..4096`).
         - `static int decodeMaxRowCursor(dynamic raw)`: jeśli `raw is List`, znajdź maksimum wśród `raw.whereType<num>().map((e) => e.toInt())`; dla pustej listy, niepoprawnego typu lub maksimum `< 0` zwróć `0`.
       - W `listProjects()` dekoduj `d['completedBodyRowsJson']` i `d['completedSleeveRowsJson']` przez `decodeMaxRowCursor`, następnie ogranicz parę przez `clampContiguousProgress(compiled, lastBodyRow: ..., lastSleeveRow: ...)`. Policz `hasSleeves = syncedConfig.garmentType != GarmentType.hat && compiled.sleeveRows.isNotEmpty`, `completedBodyCount = compiled.rows.where((r) => r.rowNumber <= clamped.body).length`, `completedSleeveCount = hasSleeves ? compiled.sleeveRows.where((r) => r.rowNumber <= clamped.sleeve).length : 0` oraz `totalSleeveCount = hasSleeves ? compiled.sleeveRows.length : 0`.
       - W `saveProject(...)` zastąp parametry zbiorowe parametrami `required int lastCompletedBodyRow` i `required int lastCompletedSleeveRow`. Zapisuj `bodyJson = encodeRowCursor(lastCompletedBodyRow)` i `sleeveJson = encodeRowCursor(lastCompletedSleeveRow)` pod niezmienionymi kluczami Firestore `'completedBodyRowsJson'` i `'completedSleeveRowsJson'`, zachowując wszystkie istniejące walidacje UTF-8 (`16384` dla `configJson`, `4096` dla obu pól postępu), `truncateUtf16Safe` i sekwencję `get -> update/set` chroniącą `createdAt`.
       - W `renameProject(...)` przekazuj `lastCompletedBodyRow: project.lastCompletedBodyRow` i `lastCompletedSleeveRow: project.lastCompletedSleeveRow`.

    3. **`lib/ui/studio_shell.dart` (per D-01):**
       - Zastąp pola stanu zbiorów polami `int _lastCompletedBodyRow = 0;` i `int _lastCompletedSleeveRow = 0;`.
       - Zaktualizuj `_hasStartedProgress` na `_lastCompletedBodyRow > 0 || _lastCompletedSleeveRow > 0`.
       - Dodaj prywatny getter `_completedRowsCount` obliczający liczbę rzędów `r.rowNumber <= _lastCompletedBodyRow` plus (gdy `garmentType != GarmentType.hat`) liczbę okrążeń rękawa z `r.rowNumber <= _lastCompletedSleeveRow`, i przekaż go do `showProgressConflictDialog`.
       - W `_resetSessionToGuestStarter`, `_requestConfigChange` (obie gałęzie: `copyAndApply` i reset), `_resetProgress`, `_createNewPattern`, `_deleteCloudPattern` zeruj oba kursory do `0`.
       - W `_applyLoadedProject` wywołaj `clampContiguousProgress(compiled, lastBodyRow: proj.lastCompletedBodyRow, lastSleeveRow: proj.lastCompletedSleeveRow)` i przypisz `_lastCompletedBodyRow = clamped.body` oraz `_lastCompletedSleeveRow = clamped.sleeve`.
       - W `_flushCloudSave` zrób niemutowalne migawki `final snapshotBodyRow = _lastCompletedBodyRow;` oraz `final snapshotSleeveRow = _lastCompletedSleeveRow;` i przekaż je do `_cloudService.saveProject`. Zachowaj niezmienioną kolejkę `_activeSaveFuture` + `_pendingSaveAfterCurrent` i guard `stillSameSession`.
       - W `_duplicateCloudPattern` przekaż `lastCompletedBodyRow: 0` i `lastCompletedSleeveRow: 0` zarówno do `saveProject`, jak i do fallbacku `SavedCloudProject(...)`.
       - W `_toggleBodyRow(int rowNum)` wywołaj `toggleContiguousBodyRow(_pattern, currentBody: _lastCompletedBodyRow, currentSleeve: _lastCompletedSleeveRow, tappedRow: rowNum)`, zaktualizuj oba kursory w `setState` i wywołaj `_scheduleAutoSave(delay: const Duration(milliseconds: 350))`.
       - W `_toggleSleeveRow(int rowNum)` wywołaj `toggleContiguousSleeveRow(_pattern, currentBody: _lastCompletedBodyRow, currentSleeve: _lastCompletedSleeveRow, tappedRow: rowNum)`; jeśli wynik `== _lastCompletedSleeveRow` (np. blokada przed podziałem), zwróć od razu bez zbędnego `setState` ani zapisu; w przeciwnym razie zapisz nową wartość i zaplanuj auto-zapis po `350 ms`.
       - W `build()` przekaż do `TabStepsView` parametry `lastCompletedBodyRow: _lastCompletedBodyRow` i `lastCompletedSleeveRow: _lastCompletedSleeveRow`.

    4. **`lib/ui/tab_steps.dart` (ciągły UX, blokada rękawów i czytelne bloki instrukcji):**
       - Zastąp pola `completedBodyRows`/`completedSleeveRows` w `TabStepsView` polami `final int lastCompletedBodyRow;` i `final int lastCompletedSleeveRow;`.
       - W `_syncOpenFocus()` sprawdzaj `widget.lastCompletedBodyRow <= 0 && widget.lastCompletedSleeveRow <= 0` i wywołuj `findFirstIncompleteTarget(widget.pattern, widget.lastCompletedBodyRow, widget.lastCompletedSleeveRow)`.
       - W `_performAutoScroll(...)` (linia ~170) zwiększ limit skoków `if (jumps >= 18) return;` do `if (jumps >= 28) return;`, aby auto-scroll `D-11` (np. do `Rząd 46`) kończył się niezawodnie przy wyższych kartach.
       - W `_jumpToNext()` filtruj `r.rowNumber > widget.lastCompletedBodyRow` dla korpusu oraz `r.rowNumber > widget.lastCompletedSleeveRow` dla rękawów.
       - W `build()` oblicz: `splitRow = underarmSplitRowNumber(widget.pattern)`, `sleevesUnlocked = hasSleeves && (splitRow == null || widget.lastCompletedBodyRow >= splitRow)`, `bodyDoneCount` (liczba `pattern.rows` z `rowNumber <= widget.lastCompletedBodyRow`), `sleeveDoneCount` (gdy `hasSleeves`, liczba `pattern.sleeveRows` z `rowNumber <= widget.lastCompletedSleeveRow`, inaczej `0`). Przekaż `bodyDoneCount + sleeveDoneCount` do `_confirmResetProgress`, a w filtrze `_hideDone` ukrywaj wiersze z `r.rowNumber <= cursor`. Status `done` dla kart korpusu i rękawów wyznaczaj analogicznie jako `r.rowNumber <= cursor`.
       - Gdy `!showBody && !sleevesUnlocked`: wyrenderuj wewnątrz nagłówkowej `Card` czytelny baner informacyjny z ikoną `Icons.lock_outline`, tłem `StudioColors.amber.withValues(alpha: 0.12)`, obramowaniem `StudioColors.amber.withValues(alpha: 0.4)` i dokładnym komunikatem: `'Rękawy dzierga się po wykonaniu podziału pod pachą (ukończ Rząd $splitRow w sekcji Karczek i korpus, aby odblokować oznaczanie okrążeń rękawów).'`. Przekaż `locked: !sleevesUnlocked` do `_SleeveRowCard`.
       - W `_BodyRowCard` zaktualizuj etykietę `Semantics` na `done ? 'Cofnij postęp od rzędu ${row.rowNumber}' : 'Oznacz rzędy do ${row.rowNumber} jako ukończone'`.
       - W `_SleeveRowCard` dodaj parametr `required this.locked`. Gdy `locked` jest `true`, utrzymaj opis czytelny, ale przekaż `onTap: null` do `InkWell` i `onChanged: null` do `Checkbox`, a etykietę `Semantics` ustaw na `'Okrążenie rękawa ${row.rowNumber} zablokowane do wykonania podziału pod pachą'`. Gdy `!locked`, ustaw etykietę `Semantics` na `done ? 'Cofnij postęp od okrążenia rękawa ${row.rowNumber}' : 'Oznacz okrążenia rękawa do ${row.rowNumber} jako ukończone'`.
       - W `_HighlightedInstructionText` (linie ~1008–1059) zamień zaznaczalny widget rich text z linii 1057 na `Text.rich`, aby kliknięcia na treści kroku trafiały do `InkWell` całej karty, oraz ustaw `height: 1.5` w `baseStyle`. Zachowaj niezmienioną logikę regexu `_tokenRe` i kolorowania tokenów `M1R`, `M1L`, `P1`, `P2`, `M1..M8`, `DS`, `GSR`.
       - Dodaj prywatny `StatelessWidget` `_InstructionStepBlock({required String rawInstruction, required bool dimmed})` i użyj go w obu kartach (`_BodyRowCard` i `_SleeveRowCard`) zamiast płaskiej pętli z `bottom: 4`. Jego zachowanie:
         - Podziel `rawInstruction` po `'\n'`, wykonaj `.trim()` na każdej linii i odrzuć puste linie; jeśli nic nie zostało, zwróć `const SizedBox.shrink()`.
         - Każdą niepustą linię opakuj w `Container` z `margin: const EdgeInsets.only(bottom: 8)`, `ClipRRect(borderRadius: BorderRadius.circular(8))` i wewnętrznym `Container` z `padding: const EdgeInsets.fromLTRB(10, 7, 10, 7)`, subtelnym tłem `theme.colorScheme.surfaceContainerHighest.withValues(alpha: dimmed ? 0.25 : 0.45)` oraz `Border(left: BorderSide(color: dimmed ? theme.colorScheme.outlineVariant : StudioColors.teal, width: 3))` — NIE łącz `borderRadius` i nierównomiernego `Border(left: ...)` w jednym `BoxDecoration`, bo Flutter rzuca wtedy asercję w runtime.
         - Sprawdź `colonIdx = line.indexOf(':')`. Jeśli `colonIdx > 0 && colonIdx <= 68 && !line.substring(0, colonIdx).contains('->')`, potraktuj część przed dwukropkiem (po `trim`) jako `<Zone>` i wyrenderuj ją jako pogrubiony nagłówek (`Text`, `fontWeight: FontWeight.w700`, `fontSize: 13`, `height: 1.3`, z kolorem `onSurfaceVariant` dla `dimmed` lub `onSurface`), dodaj `SizedBox(height: 3)`, a część po dwukropku (`trim`) ustaw jako `bodyText`. W przeciwnym razie `bodyText = line`.
         - Podziel `bodyText` po `' -> '`, przytnij i odfiltruj puste fragmenty. Jeśli są co najmniej 2 podkroki, wyrenderuj każdy jako osobny wiersz (`Row` z `crossAxisAlignment: CrossAxisAlignment.start`: prefiks `Text('• ', ...)` z `height: 1.5` oraz `Expanded(child: _HighlightedInstructionText(text: part, dimmed: dimmed))` dla równego wcięcia zawijanych linii) z odstępem `3 px` między podkrokami (`bottom: isLast ? 0 : 3`). Dla pojedynczego kroku wyrenderuj samo `_HighlightedInstructionText(text: bodyText, dimmed: dimmed)`.

    5. **Testy (`test/raglan_engine_test.dart` i `test/phase5_flows_test.dart`):**
       - W `test/raglan_engine_test.dart` zaimportuj `package:pracownia_raglanu/services/cloud_projects_service.dart`, zaktualizuj grupę `findFirstIncompleteTarget (D-11)` pod kursory `int` i dodaj nową grupę testującą: `underarmSplitRowNumber` (cardigan/pullover = `totalYokeRows + 1`, hat = `null`), zaznaczanie do przodu `1..4 -> tap 10 -> 1..10`, cofanie `1..10 -> tap 6 -> 1..5`, blokadę rękawów przed `splitRow` (`toggleContiguousSleeveRow` -> `0`, `clampContiguousProgress` -> `sleeve: 0`), równoległe rękawy po `splitRow` przy nieukończonym korpusie, zachowanie rękawów przy cofnięciu korpusu do `>= splitRow`, wyzerowanie rękawów przy cofnięciu korpusu poniżej `splitRow`, `encodeRowCursor` (`0 -> '[]'`, `45 -> '[45]'`), `decodeMaxRowCursor` (`[1,2,4] -> 4`, `[45] -> 45`, `[] -> 0`, `{} -> 0`) oraz normalizację starego dokumentu `[1,2,4]` + rękaw `[1,2]` przez `clampContiguousProgress` do `body: 4, sleeve: 0`.
       - W `test/phase5_flows_test.dart` zaktualizuj `FakeCloudProjectsService`, `_makeSavedProject` i wszystkie istniejące asercje pod `lastCompletedBodyRow` i `lastCompletedSleeveRow` (zachowując pokrycie wszystkich przepływów D-01..D-12 i CR-01..CR-04). Dodaj testy widgetowe weryfikujące: (a) ciągłe zaznaczanie i cofanie w `TabStepsView` (`tap` rzędu 10 -> kursor `10`, potem `tap` rzędu 6 -> kursor `5`), (b) blokadę rękawów przed `splitRow` (widoczny baner z numerem `splitRow`, `Checkbox.onChanged == null`, brak zmiany po kliknięciu) i odblokowanie przy `lastCompletedBodyRow == splitRow` (brak banera, klikalne okrążenie rękawa przy zachowanym kursorze korpusu), (c) renderowanie opisów bez zaznaczalnych widgetów rich text i bez surowego separatora `' -> '`, z nagłówkiem strefy i prefiksem `'• '`, oraz utrzymanie przejścia testu auto-scrollu `D-11` do `Rząd 46`.
  </action>
  <verify>
    <automated>test "$(grep -v '^//' lib/ui/tab_steps.dart | grep -c 'SelectableText\.rich' || true)" -eq 0 && /opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test</automated>
    <!-- Baseline grep: [HEAD=1 EXPECT==0] -->
  </verify>
  <done>
    Model dwóch ciągłych kursorów działa poprawnie w silniku, serwisie chmurowym (bez zmian `firestore.rules`), `StudioShell` i `TabStepsView`; blokada rękawów przed `splitRow` i równoległość po `splitRow` są egzekwowane w logice i UI; opisy rzędów renderują się czytelnie w blokach stref z `'• '` i `Text.rich` (`height: 1.5`), a `flutter analyze` zwraca `0` problemów i `flutter test` zwraca `All tests passed!`.
  </done>
</task>

<task type="auto">
  <name>Task 2: Build produkcyjny Flutter Web bez --dart-define i deploy wyłącznie na Firebase Hosting</name>
  <files>
    build/web/firebase-config.json
  </files>
  <action>
    Nie modyfikuj ani nie wdrażaj `firestore.rules`, nie wyświetlaj ani nie loguj wartości `$FIREBASE_TOKEN`, nie wykonuj `git commit` ani `git push`.

    1. Najpierw potwierdź, że `firestore.rules` jest nietknięty poleceniem `test -z "$(git diff -- firestore.rules)"`.
    2. Uruchom build produkcyjny bez żadnej flagi `--dart-define`: `/opt/flutter/bin/flutter build web --release`.
    3. Zweryfikuj, że `build/web/firebase-config.json` zawiera nazwaną bazę `pracownia-raglanu-db` (oczekiwane `>= 2` wystąpienia, baseline przed zmianą: `2`).
    4. Wdróż wyłącznie statyczny hosting na projekt `pracownia-raglanu-4827` poleceniem: `firebase deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` (CLI samodzielnie korzysta z tokenu z środowiska bez jego drukowania).
    5. Potwierdź odpowiedź `HTTP 200` na adresie produkcyjnym `https://pracownia-raglanu-4827.web.app` przez `curl -sS -o /dev/null -w '%{http_code}\n' https://pracownia-raglanu-4827.web.app`.
    6. Na końcu ponownie potwierdź `test -z "$(git diff -- firestore.rules)"`.
  </action>
  <verify>
    <automated>test -z "$(git diff -- firestore.rules)" && test "$(grep -c 'pracownia-raglanu-db' build/web/firebase-config.json)" -ge 2 && test "$(curl -sS -o /dev/null -w '%{http_code}' https://pracownia-raglanu-4827.web.app)" -eq 200</automated>
    <!-- Baseline grep pracownia-raglanu-db: [HEAD=2 EXPECT>=2 GUARD MUTATION: build/web/firebase-config.json regenerated without --dart-define] -->
  </verify>
  <done>
    Build produkcyjny Flutter Web bez `--dart-define` zakończony sukcesem z `pracownia-raglanu-db` w `build/web/firebase-config.json`, hosting wdrożony poleceniem `--only hosting` do `pracownia-raglanu-4827`, adres `https://pracownia-raglanu-4827.web.app` zwraca `HTTP 200`, a `git diff -- firestore.rules` jest pusty.
  </done>
</task>

</tasks>

<threat_model>
## Trust Boundaries

| Boundary | Description |
|----------|-------------|
| Firestore dokument (`completedBodyRowsJson`, `completedSleeveRowsJson`) -> `CloudProjectsService.listProjects` | Zewnętrzne lub historyczne (legacy) ładunki JSON z bazy danych są deserializowane w aplikacji klienta |
| `StudioShell` -> `CloudProjectsService.saveProject` -> `firestore.rules` | Klient zapisuje dokument wzoru pod rygorystycznymi niezmienionymi regułami bezpieczeństwa (`length 2..4096`) |
| `firebase deploy` -> produkcyjny projekt `pracownia-raglanu-4827` | Ryzyko przypadkowego wdrożenia/nadpisania `firestore.rules` lub wycieku sekretu `$FIREBASE_TOKEN` |

## STRIDE Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation Plan |
|-----------|----------|-----------|----------|-------------|-----------------|
| T-261226-bvy-01 | Tampering | `CloudProjectsService.listProjects` / `decodeMaxRowCursor` | medium | mitigate | Bezpieczne parsowanie JSON (ignorowanie elementów nieliczbowych i wartości `< 0`, fallback do `0`) oraz obowiązkowe ograniczenie par kursorów przez `clampContiguousProgress(compiled, ...)` (blokada rękawów przed `splitRow` i górnych granic `maxBody`/`maxSleeve`). |
| T-261226-bvy-02 | Denial of Service / Tampering | `CloudProjectsService.saveProject` / `encodeRowCursor` | medium | mitigate | `encodeRowCursor` zawsze zwraca `'[]'` (2 znaki) lub `'[$cursor]'` (np. 4 znaki), spełniając warunek długości `2..4096` w niezmienionym `firestore.rules`; zachowano też istniejącą serializację zapisów `_activeSaveFuture` oraz walidacje rozmiaru UTF-8. |
| T-261226-bvy-03 | Elevation of Privilege / Information Disclosure | `firebase deploy` / `$FIREBASE_TOKEN` | high | mitigate | Jawna flaga `--only hosting`, brak modyfikacji i brak deployu `firestore.rules` (weryfikowane `test -z "$(git diff -- firestore.rules)"`) oraz zakaz wypisywania/logowania `$FIREBASE_TOKEN`. |
| T-261226-bvy-SC | Tampering | npm/pip/cargo/pub installs | high | accept | Brak nowych zależności w `pubspec.yaml` ani instalacji pakietów w tym zadaniu; gate pakietowy nie dotyczy bieżącego zakresu. |
</threat_model>

<verification>
1. `test "$(grep -v '^//' lib/ui/tab_steps.dart | grep -c 'SelectableText\.rich' || true)" -eq 0`
2. `/opt/flutter/bin/flutter analyze` zwraca `0` problemów.
3. `/opt/flutter/bin/flutter test` przechodzi (`All tests passed!`).
4. `/opt/flutter/bin/flutter build web --release` bez `--dart-define` kończy się sukcesem, `build/web/firebase-config.json` zawiera `pracownia-raglanu-db` (`>= 2` wystąpienia).
5. `firebase deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` kończy się sukcesem, `https://pracownia-raglanu-4827.web.app` odpowiada `HTTP 200`.
6. `git diff -- firestore.rules` jest pusty, nie wykonano `git commit` ani `git push`.
</verification>

<success_criteria>
- Dwa ciągłe kursory `lastCompletedBodyRow` i `lastCompletedSleeveRow` działają spójnie w `raglan_models.dart`, `cloud_projects_service.dart`, `studio_shell.dart` i `tab_steps.dart` (`D-01`).
- Rękawy są zablokowane przed `underarm_split` (`splitRow`) z jasnym banerem w UI i działają równolegle z korpusem po `splitRow`; cofnięcie korpusu poniżej `splitRow` resetuje rękawy, a powyżej `splitRow` je zachowuje.
- Format wire Firestore (`'[]'` / `'[$cursor]'` i odczyt `max` ze starych tablic) działa bez zmian `firestore.rules`.
- Opisy rzędów w `TabStepsView` są czytelnie podzielone na bloki stref (`_InstructionStepBlock`) z nagłówkiem `<Zone>`, wypunktowaniem `'• '` zamiast `' -> '` i `Text.rich` (`height: 1.5`), a auto-scroll ma limit `28` skoków.
- Wszystkie testy i analiza statyczna przechodzą, nowa wersja działa live na `https://pracownia-raglanu-4827.web.app` (`HTTP 200`), `firestore.rules` pozostaje nietknięty.
</success_criteria>

<output>
Create `.planning/quick/261226-bvy-ciagle-zaznaczanie-i-cofanie-rzedow-z-ro/261226-bvy-SUMMARY.md` when done
</output>
