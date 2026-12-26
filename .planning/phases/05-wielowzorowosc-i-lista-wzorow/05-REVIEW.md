---
phase: "05"
reviewed: 2026-12-26T06:56:33Z
depth: standard
files_reviewed: 14
files_reviewed_list:
  - lib/engine/raglan_engine.dart
  - lib/engine/raglan_models.dart
  - lib/services/cloud_projects_service.dart
  - lib/ui/access_denied_panel.dart
  - lib/ui/patterns_list_view.dart
  - lib/ui/studio_shell.dart
  - lib/ui/tab_setup.dart
  - lib/ui/tab_steps.dart
  - lib/ui/tab_verifier_assistant.dart
  - pubspec.lock
  - pubspec.yaml
  - test/phase5_flows_test.dart
  - test/raglan_engine_test.dart
  - test/widget_test.dart
findings:
  critical: 4
  warning: 14
  info: 5
  total: 23
  necessity: 1
status: issues_found
---

# Phase 05: Raport z przeglądu kodu

**Reviewed:** 2026-12-26T06:56:33Z
**Depth:** standard
**Files Reviewed:** 14
**Status:** issues_found

## Summary

Przeprowadzono przegląd kontrastywny (adversarial review) na poziomie `standard` wszystkich plików źródłowych i testowych Fazy 5 (wielowzorowość, lista wzorów, auto-save, kontrola dostępu `D-01..D-12`). Plik `pubspec.lock` został uwzględniony na liście zakresu jako lockfile (wyłączony z przeglądu linia po linii zgodnie z regułami filtrowania), a weryfikacja `git diff --stat -- firestore.rules` potwierdza brak modyfikacji `firestore.rules` (`D-01`).

Dodatkowo przeanalizowano bezpośrednio wywoływane zależności (`lib/services/auth_allowlist_service.dart`, `lib/services/gemini_knitting_service.dart`, `lib/engine/stitch_catalog.dart`, `firestore.rules`), aby zweryfikować granice zaufania i kontrakty wywołań.

**Najważniejsze ryzyka:**
1. **Wyścigi zapisu i utrata danych (`CR-01`, `WR-01`):** 6 miejsc w `StudioShell` sprawdza wyłącznie `_autoSaveTimer?.isActive`, ignorując `_activeSaveFuture` / `_pendingSaveAfterCurrent`, co może zgubić edycję lub nadpisać niewłaściwy wzór podczas wylogowania, tworzenia, otwierania lub duplikowania. `_renameCloudPattern` dodatkowo omija kolejkę zapisu.
2. **Utrata szkicu gościa przy zamknięciu dialogu `D-07` (`CR-02`):** `showGuestDraftOnSignInDialog` jest zamykalny kliknięciem w tło/Escape, a `null` jest traktowane jak odrzucenie szkicu.
3. **Brak odporności na `NaN` i błędne typy z JSON (`CR-03`):** `RaglanConfig.fromJson` i `mergePatch` przepuszczają `NaN` (awaria `UnsupportedError` w `roundHalfUp`) oraz nadpisują poprawne ustawienia wartościami domyślnymi przy błędnym typie/enumie od AI.
4. **Izolacja kont przy bezpośrednim przełączeniu `uid` (`CR-04`):** `_onAuthChanged` resetuje RAM wyłącznie przy `!auth.isSignedIn`, nie przy bezpośredniej zmianie `uid A → uid B`.
5. **Błędy domenowe i UI (`WR-02`, `WR-03`, `WR-05`, `WR-06`, `WR-08`, `WR-10`):** nieosiągalny `bind_off` czapki dla `raglanStripSts` 1–2, ujemne liczby oczek przy dziurkach dla wąskiej plisy (`bandSts < 4`), zepsute demo `shifted_marker`, niegasnący baner ukończenia po odznaczeniu rzędu, brak potwierdzenia przy `Wyzeruj postęp` oraz podwójne wysyłanie wiadomości do Gemini.

## Narrative Findings (AI reviewer)

## Critical Issues

### CR-01: Utrata niezapisanych zmian przy zmianie wzoru lub wylogowaniu w trakcie aktywnego zapisu

**File:** `lib/ui/studio_shell.dart:162, 443, 518, 535, 588, 633`
**Issue:** Wszystkie 6 punktów synchronizacji przed zmianą stanu sesji sprawdza wyłącznie `(_autoSaveTimer?.isActive ?? false)`. Gdy zapis `S1` jest już w locie (`_activeSaveFuture != null`), a timer kolejnej edycji `S2` zdążył wygasnąć i zaparkować w kolejce (`_pendingSaveAfterCurrent == true`, `studio_shell.dart:335-339`), warunek zwraca `false`. W efekcie:
- `_handleSignOut()` (`:162`) wywołuje `_authService.signOut()` bez oczekiwania na `S1`/`S2` — druga edycja przepada, a `S1` może zakończyć się `permission-denied`;
- `_createNewPattern()` (`:535`), `_openCloudPattern()` (`:588`) oraz gałąź `copyAndApply` (`:443`) nadpisują `_activeProjectId`, `_config` i `_completedBodyRows` w trakcie lotu `S1`, przez co kolejna iteracja pętli `_flushCloudSave` zapisuje już **nowy/docelowy** wzór (niepotrzebnie podbijając jego `updatedAt`) zamiast zaległych zmian poprzedniego wzoru;
- `_openPatternsList()` (`:518`) uruchamia `_refreshCloudProjects()` przed zakończeniem `S1` i wyświetla nieaktualną listę;
- `_duplicateCloudPattern()` (`:633`) nie czeka na trwający zapis przed odczytem/duplikowaniem i uruchamia zapis kopii poza kolejką.
**Fix:**
```dart
bool get _hasPendingOrActiveSave =>
    (_autoSaveTimer?.isActive ?? false) ||
    _activeSaveFuture != null ||
    _pendingSaveAfterCurrent;

Future<void> _flushBeforeTransition({bool showSnackOnError = false}) async {
  while (_hasPendingOrActiveSave) {
    if (!_cloudService.canSync) break;
    await _flushCloudSave(showSnackOnError: showSnackOnError);
  }
}
```
Zastąpić wszystkie 6 warunków `if (_cloudService.canSync && (_autoSaveTimer?.isActive ?? false))` wywołaniem `await _flushBeforeTransition(...)`. Ponadto w `_flushCloudSave` zapisywać migawkę `config`, `completedBodyRows`, `completedSleeveRows` i `notes` przed pierwszym `await`, aby zmiana stanu nie mieszała dwóch wzorów.

### CR-02: Zamknięcie dialogu `D-07` kliknięciem w tło lub Escape cicho usuwa szkic gościa

**File:** `lib/ui/patterns_list_view.dart:409-416`, `lib/ui/studio_shell.dart:245-260`
**Issue:** `showGuestDraftOnSignInDialog` nie ustawia `barrierDismissible: false` i nie blokuje systemowego `PopScope`, więc kliknięcie poza oknem lub klawisz Escape zwraca `null`. W `studio_shell.dart:257` gałąź `else` traktuje `choice == null` identycznie jak `GuestDraftChoice.discardAndOpenLast`, zerując `_hasUnsavedGuestEdits` i nadpisując cały szkic gościa (parametry oraz postęp rzędów) ostatnim wzorem z konta — bez wyraźnej zgody użytkowniczki.
**Fix:**
```dart
// lib/ui/patterns_list_view.dart
Future<GuestDraftChoice?> showGuestDraftOnSignInDialog(
  BuildContext context, {
  required String draftTitle,
  required String lastAccountTitle,
}) {
  return showDialog<GuestDraftChoice>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: AlertDialog(/* ... */),
    ),
  );
}

// lib/ui/studio_shell.dart
if (choice == GuestDraftChoice.saveAsNew) {
  await _flushCloudSave(showSnackOnError: true);
  await _refreshCloudProjects(showLoader: false);
  if (!mounted || _bootstrappedUid != uid) return;
  setState(() => _showingPatternsList = false);
} else if (choice == GuestDraftChoice.discardAndOpenLast) {
  _hasUnsavedGuestEdits = false;
  _openTargetProject(target, uid: uid);
}
```

### CR-03: Wartości `NaN` w `RaglanConfig.fromJson` i błędne typy w `mergePatch` powodują crash lub utratę konfiguracji

**File:** `lib/engine/raglan_models.dart:369-374, 438-446`
**Issue:** Metoda `fromJson` przetwarza dane spoza granicy zaufania (`configJson` z Firestore oraz JSON zwrócony przez Gemini AI). Helpery `toD` (`:370-371`) i `toI` (`:372-373`) nie sprawdzają `isFinite`:
- jeśli patch AI lub dokument zawiera `'NaN'` (lub `double.nan`), `double.nan.clamp(6.0, 50.0)` zwraca `double.nan`, a `toI(double.nan, ...)` rzuca `UnsupportedError` na `.round()`; wartość `NaN` przedostaje się również do `RaglanEngine.calculatePattern` i powoduje awarię `roundHalfUp(...).floor()`;
- `mergePatch` wpisuje wartości z `patch` do mapy `current` bez sprawdzenia typu, enumu ani listy dozwolonych kluczy AI (np. nie blokuje nadpisania `id`). Jeśli AI zwróci `{"gaugeSts": "brak"}` lub `{"garmentType": "sweater"}`, `fromJson` nie zachowa dotychczasowej wartości z `current`, lecz po cichu zresetuje ją do wartości domyślnej (`18.0`, `GarmentType.cardigan`).
**Fix:**
```dart
double toD(dynamic v, double fallback) {
  final parsed = v is num ? v.toDouble() : double.tryParse('$v');
  return (parsed != null && parsed.isFinite) ? parsed : fallback;
}

int toI(dynamic v, int fallback) {
  if (v is int) return v;
  if (v is num && v.isFinite) return v.round();
  return int.tryParse('$v') ?? fallback;
}
```
W `mergePatch` przed wywołaniem `fromJson` filtrować klucze do jawnego zestawu dozwolonych pól patcha AI (bez `id`) oraz odrzucać wpisy o niepoprawnym typie, niefiniczne (`!isFinite`) i nieznane identyfikatory enumów (`GarmentType`, `SizingMode`, `RaglanLineStyle`, `stitchCatalog`), aby zachować dotychczasową konfigurację użytkowniczki.

### CR-04: Bezpośrednia zmiana `uid` w `_onAuthChanged` nie resetuje RAM (ryzyko wycieku danych między kontami)

**File:** `lib/ui/studio_shell.dart:171-202`
**Issue:** `_onAuthChanged()` wywołuje `_resetSessionToGuestStarter()` wyłącznie w gałęzi `!auth.isSignedIn` (`:175-177`). Jeśli strumień autoryzacji wyemituje nowego użytkownika `B` bez pośredniego zdarzenia `null` (np. przełączenie konta lub odświeżenie sesji), `_config`, `_activeNotes`, `_completedBodyRows`, `_completedSleeveRows`, `_cloudProjects` oraz historia czatu i zdjęcie w `TabVerifierAssistantView` (`_sessionEpoch` bez zmiany) pozostają w pamięci. Gdy konto `B` jest puste (`list.isEmpty`, linia `229`), `_bootstrapUserPatterns` automatycznie zapisze prywatny wzór i notatki użytkownika `A` w bazie użytkownika `B`, łamiąc izolację `D-08`. Dodatkowo przy utracie uprawnień (`isAuthorized == false`) dla zalogowanego użytkownika `_autoSaveTimer` i `_cloudProjects` nie są czyszczone w `_onAuthChanged`.
**Fix:**
```dart
if (user != null) {
  if (_lastSignedInUid != null && _lastSignedInUid != user.uid) {
    _resetSessionToGuestStarter();
  }
  _lastSignedInUid = user.uid;
}
if (!auth.isAuthorized) {
  _autoSaveTimer?.cancel();
  _pendingSaveAfterCurrent = false;
  _pendingShowError = false;
  if (_cloudProjects.isNotEmpty || _isLoadingProjects) {
    setState(() {
      _cloudProjects = const [];
      _isLoadingProjects = false;
    });
  }
}
```

## Warnings

### WR-01: `_renameCloudPattern` omija serializację zapisu, a operacje asynchroniczne listy nie weryfikują aktualności sesji

**File:** `lib/ui/studio_shell.dart:264-271, 296-319, 606-630, 650-663`
**Issue:**
1. `_renameCloudPattern` (`:613`) wywołuje `_cloudService.renameProject(...)` bezpośrednio, omijając `_activeSaveFuture`, wbrew kontraktowi opisanemu w `lib/services/cloud_projects_service.dart:214-215`. Równoczesny zapis może nadpisać nowy tytuł starszą wartością albo cofnąć świeży postęp do migawki `proj`.
2. Blok `catch` w `_bootstrapUserPatterns` (`:264`) oraz `_refreshCloudProjects` (`:306, 312`) nie sprawdzają `_bootstrappedUid == uid` ani numeru kolejności żądania — spóźniona odpowiedź lub błąd z poprzedniej sesji albo starszego odświeżenia nadpisze `_cloudProjects`, `_isLoadingProjects` lub `_projectsErrorPl` w nowej sesji.
3. `_refreshCloudProjects(showLoader: false)` (`:307-310`) nie czyści starego `_projectsErrorPl = null` po udanym pobraniu listy.
4. `_renameCloudPattern` (`:617`) i `_duplicateCloudPattern` (`:657`) nie weryfikują `startedUid == _authService.state.user?.uid` po `await`.
**Fix:** Dodać licznik `int _listRequestSeq = 0;` sprawdzany po każdym `await` w `_bootstrapUserPatterns` i `_refreshCloudProjects`, czyścić `_projectsErrorPl = null` w `setState` przy udanym odświeżeniu, zapisywać `startedUid` przed `await` w akcjach CRUD oraz serializować `renameProject` / zapis kopii z `_activeSaveFuture` (czekać na zakończenie aktywnego zapisu tego samego dokumentu lub użyć wspólnej kolejki zapisu).

### WR-02: Nieosiągalny kod zakończenia czapki (`bind_off`) dla `raglanStripSts` = 1 lub 2

**File:** `lib/engine/raglan_engine.dart:568-576, 724-799`
**Issue:** Ponieważ `castOn` jest wielokrotnością `8` (`:554`), liczba oczek w klinie `wedgeInit = (castOn - 4 * stripSts) ~/ 4` ma zawsze tę samą parzystość co `stripSts`. Dla `stripSts == 1` (`w = 1`) oraz `stripSts == 2` (`w = 0`) zachodzi `finalPreCinch == 8 <= 12`, więc `extraCloseRounds == 0` i `crownRows == decRounds * 2` (liczba parzysta). Ostatnie okrążenie `cr == crownRows` zawsze wchodzi do gałęzi `if (cr <= decRounds * 2 && cr.isEven)` (`:724`) i nigdy do `else` (`:768`). Warunki `extraCloseRounds == 0 && cr == crownRows` (`:769`, `:795`) są nieosiągalnym martwym kodem — czapki z paskiem 1 lub 2 o. nigdy nie wyświetlają alertu `bind_off` ani instrukcji ściągnięcia czubka nitką.
**Fix:**
```dart
if (cr <= decRounds * 2 && cr.isEven) {
  // ... istniejąca logika K2tog / SSK i aktualizacji curWedge / curTotal ...
  if (extraCloseRounds == 0 && cr == crownRows) {
    alerts.add(
      RowAlert(
        type: 'bind_off',
        labelPl:
            'Koniec robótki: przewlecz nitkę przez pozostałe ${plSts(curTotal)} i ściągnij czubek',
      ),
    );
    instr.add(
      'Przetnij nitkę (20 cm), przewlecz dwukrotnie przez ${plSts(curTotal)} i mocno ściągnij czubek.',
    );
  }
}
```
Oraz usunąć martwe gałęzie w liniach `769-777` i `795-799`.

### WR-03: Ujemna liczba oczek (`-4 prawych`) przy generowaniu dziurek dla wąskiej plisy

**File:** `lib/engine/raglan_engine.dart:1237-1245, 1763-1779, 1860-1876, 2043-2059, 2080-2096`
**Issue:** UI (`lib/ui/tab_setup.dart:636`) i model (`lib/engine/raglan_models.dart:404`) dopuszczają `bandSts` w zakresie `0..16` przy domyślnych `buttonholeStartRow = 11`, `buttonholeSpacingRows = 20`, `buttonholeWidthSts = 2`. Warunek w linii `1237` nie sprawdza `bandSts >= bhWidth + 2`. Dla `bandSts = 0` i `bhWidth = 2` silnik wylicza `halfB = math.max(2, (0 - 2) ~/ 2) = 2`, `remB = 0 - 2 - 2 = -4`, generując instrukcję `"-4 prawych"` oraz ujemny licznik oczek `rbLive = -1` w `sectionCounts['right_band']`. Dla `bandSts = 3` daje `"-1 prawe"`.
**Fix:**
```dart
if (isCardigan &&
    bhWidth > 0 &&
    cfg.bandSts >= bhWidth + 2 &&
    cfg.buttonholeStartRow > 0 &&
    cfg.buttonholeSpacingRows > 0) {
  var bh = cfg.buttonholeStartRow;
  while (bh <= totalRows - 12) {
    buttonholeRows.add(bh);
    bh += cfg.buttonholeSpacingRows;
  }
}
```
Dodatkowo w liniach generujących opis dziurki uwzględniać `sepSts` dynamicznie zamiast wpisanego na sztywno tekstu `1 prawe/lewe przekręcone (oddzielające)`.

### WR-04: Impossible-state guard — zbędna pętla `while` w `_buildHatPattern`

**File:** `lib/engine/raglan_engine.dart:554-557`
**Category:** necessity
**Issue:** Strzeżony stan `(castOn - 4 * stripSts) % 4 != 0` nie może wystąpić: w linii `554` wartość `castOn = math.max(64, roundHalfUp(targetCircCm * stsPerCm / 8.0) * 8)` jest zawsze wielokrotnością `8` (a więc i `4`), natomiast `4 * stripSts` jest zawsze wielokrotnością `4`. Różnica dwóch wielokrotności `4` daje zawsze resztę `0` modulo `4`, więc pętla `while` w liniach `555-557` nigdy się nie wykona.
**Fix:** Usunąć pętlę `while` i zachować niezmiennik wyłącznie jako asercję deweloperską:
```dart
var castOn = math.max(64, roundHalfUp(targetCircCm * stsPerCm / 8.0) * 8);
assert((castOn - 4 * stripSts) % 4 == 0);
```

### WR-05: Przycisk „Demo: przesunięty marker” zmienia niesąsiadujące sekcje i nie wyzwala diagnozy `shifted_marker`

**File:** `lib/ui/tab_verifier_assistant.dart:112-120`, `lib/engine/raglan_engine.dart:1295-1305, 2772-2777`
**Issue:** W `sectionsMeta` dla kardiganu i swetra między `'back'` (`M5`) a `'left_sleeve'` (`M7`) leży sekcja `'raglan_3'` (`M6`). Przycisk demo ustawia `left_sleeve += 1` i `back -= 1`, ale `RaglanEngine.diagnoseRow` sprawdza przesunięty marker wyłącznie dla par sąsiednich `orderedIds[i]` i `orderedIds[i + 1]`. Kliknięcie demo wyświetla więc `missed_increase` zamiast `shifted_marker`.
**Fix:**
```dart
final k1 = _actualSections.containsKey('left_front') ? 'left_front' : keys[0];
final k2 = _actualSections.containsKey('left_band') ? 'left_band' : keys[1];
```
(albo parę sąsiadującą `'raglan_3'` / `'left_sleeve'`, aby zadziałało również dla swetra w okrążeniach bez plis).

### WR-06: Baner ukończenia całego wzoru pozostaje widoczny po odznaczeniu rzędu

**File:** `lib/ui/tab_steps.dart:81-107, 422-459`
**Issue:** `_syncOpenFocus()` ustawia `_showAllDoneBanner = false` wyłącznie wtedy, gdy **wszystkie** zbiory (`completedBodyRows` i `completedSleeveRows`) są całkowicie puste (`:82-86`) albo gdy wzrośnie `openFocusToken`. Gdy użytkowniczka otworzy ukończony wzór (`100%` → `_showAllDoneBanner = true`) i odznaczy pojedynczy rząd (np. `99%`), zielony baner *„Wszystkie rzędy tego wzoru są ukończone.”* nadal wisi nad listą mimo nieukończonego paska postępu.
**Fix:** W `_syncOpenFocus()` sprawdzać aktualny stan:
```dart
if (_showAllDoneBanner &&
    !findFirstIncompleteTarget(
      widget.pattern,
      widget.completedBodyRows,
      widget.completedSleeveRows,
    ).allDone) {
  _showAllDoneBanner = false;
}
```

### WR-07: Brak anulowania `_performAutoScroll` przy ręcznej zmianie sekcji lub filtrów

**File:** `lib/ui/tab_steps.dart:109-233, 356-360, 469-483`
**Issue:** Podczas wieloklatkowego przewijania (`jumps < 18`) przełączenie segmentu (`body` ↔ `sleeves`), zmiana filtra fazy lub zaznaczenie `Ukryj ukończone` nie unieważnia `_handledFocusToken`. W rezultacie oczekujący callback `_performAutoScroll` nadal wywołuje `_scrollController.jumpTo(...)`, wyrywając widok spod kontroli użytkowniczki.
**Fix:** Dodać oddzielny licznik `int _autoScrollGeneration = 0;`, inkrementować go przy ręcznej zmianie `_section`, `_phaseFilter` lub `_hideDone`, a w `_performAutoScroll` sprawdzać zgodność generacji oraz `(_section == _targetSection)`.

### WR-08: Przycisk „Wyzeruj postęp” natychmiast usuwa wszystkie ukończone rzędy bez potwierdzenia

**File:** `lib/ui/tab_steps.dart:387-395`, `lib/ui/studio_shell.dart:508-515`
**Issue:** Przycisk `Icons.restart_alt` sąsiaduje bezpośrednio z przyciskiem `Lista wzorów` i pojedynczym kliknięciem zeruje `_completedBodyRows` oraz `_completedSleeveRows`, uruchamiając auto-save po `350 ms`. W przeciwieństwie do usuwania wzoru czy zmiany parametru (`D-06`), brakuje dialogu potwierdzenia ani akcji `Cofnij`.
**Fix:** Przed wywołaniem `widget.onResetProgress()` pokazać `AlertDialog` z potwierdzeniem:
```dart
final confirmed = await showDialog<bool>(
  context: context,
  builder: (ctx) => AlertDialog(
    title: const Text('Wyzerować postęp rzędów?'),
    content: const Text('Wszystkie odhaczone rzędy tego wzoru zostaną odznaczone.'),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Zachowaj postęp')),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: StudioColors.crimson, foregroundColor: Colors.white),
        onPressed: () => Navigator.pop(ctx, true),
        child: const Text('Wyzeruj'),
      ),
    ],
  ),
);
if (confirmed == true) widget.onResetProgress();
```

### WR-09: Przycisk dodania zdjęcia odblokowuje się przed końcem `onApplyAiPatch` i brak walidacji rozmiaru/MIME pliku

**File:** `lib/ui/tab_verifier_assistant.dart:137-148, 171-173, 576-578`
**Issue:** W linii `171` flaga `_analyzingImage` jest ustawiana na `false` jeszcze **przed** `await widget.onApplyAiPatch(...)` (`:172`), który może otwierać modalny dialog `D-06` i czekać na zapis w chmurze. Przycisk dodania kolejnego zdjęcia staje się aktywny w trakcie stosowania pierwszego odczytu, co pozwala nałożyć dwa wywołania AI i wyścigi w `_chatHistory`/`_aiNotice`. Ponadto przed `file.readAsBytes()` (`:142`) brakuje sprawdzenia rozmiaru pliku, a nieobsługiwane rozszerzenia (np. `gif`, `heic`, `bmp`) są oznaczane jako `'image/jpeg'`.
**Fix:** Przenieść `_analyzingImage = false` do bloku `finally` obejmującego `await widget.onApplyAiPatch(...)`, dodać limit rozmiaru (np. `<= 8 * 1024 * 1024` bajtów) oraz walidację rozszerzeń (`jpg`/`jpeg`/`png`/`webp`).

### WR-10: Podwójne wysyłanie ostatniego pytania użytkownika i ucinanie najnowszych wiadomości historii czatu AI

**File:** `lib/ui/tab_verifier_assistant.dart:213-219` (współpracuje z `lib/services/gemini_knitting_service.dart:173-180`)
**Issue:** `_sendChat()` dodaje bieżące pytanie do `_chatHistory` (`:213`) przed wywołaniem `askKnittingCoach(history: _chatHistory, message: msg, ...)`. Ponieważ `askKnittingCoach` iteruje po `history.take(12)` i następnie dopisuje `Content.text(message)`, ostatnie pytanie użytkownika trafia do modelu dwukrotnie, a po przekroczeniu 12 wpisów `take(12)` wysyła najstarszą część rozmowy zamiast najnowszej.
**Fix:** Przekazać kopię historii sprzed dodania `msg`:
```dart
final priorHistory = List<KnittingChatMessage>.from(_chatHistory);
setState(() {
  _sendingChat = true;
  _aiNotice = null;
  _chatHistory.add(KnittingChatMessage(isUser: true, text: msg));
});
final reply = await widget.geminiService.askKnittingCoach(
  history: priorHistory,
  message: msg,
  pattern: widget.pattern,
);
```
W `lib/services/gemini_knitting_service.dart:173` użyć ostatnich 12 wiadomości (`history.length > 12 ? history.sublist(history.length - 12) : history`).

### WR-11: Brak blokady podwójnego kliknięcia otwierającej zduplikowane dialogi CRUD

**File:** `lib/ui/studio_shell.dart:528-533, 606-611, 632-643, 698-703`
**Issue:** `showProgressConflictDialog` ma strażnika `_isProgressDialogOpen` (`:424`), ale `_createNewPattern`, `_renameCloudPattern`, `_duplicateCloudPattern` i `_deleteCloudPattern` nie chronią przed wielokrotnym otwarciem. Szczególnie w `_duplicateCloudPattern`, gdzie przed oknem dialogowym wykonywany jest `await _flushBeforeTransition(...)`, szybkie podwójne kliknięcie otwiera dwa dialogi i może utworzyć dwie kopie lub wysłać dwa `deleteProject`.
**Fix:** Dodać `bool _isCrudDialogOpen = false;` i obejmować otwarcie dialogu w `try / finally` (identycznie jak `_isProgressDialogOpen`).

### WR-12: Przycinanie `titlePl` i sprawdzanie limitów po długości UTF-16 (`substring`) zamiast `runes` / UTF-8

**File:** `lib/engine/raglan_models.dart:493-502`, `lib/services/cloud_projects_service.dart:99-105, 203-210`, `lib/ui/patterns_list_view.dart:90, 130, 269, 304`, `lib/ui/tab_setup.dart:1378`
**Issue:** `buildBoundedCopyTitle`, `_boundedTitle` oraz `cleanNotes` tną ciągi znaków przez `substring(0, maxLen)`, co operuje na jednostkach kodu UTF-16 i może przeciąć parę surogatów (np. emoji 🧶), produkując niepoprawny napis. Ponadto limity klienta (`titlePl <= 120`, `notes <= 2000`, `configJson <= 16384`, `completed*RowsJson <= 4096`) sprawdzają `.length` (UTF-16) zamiast długości bajtowej UTF-8 — przed czym przy polskich znakach ostrzega sam komunikat błędu w `cloud_projects_service.dart:244-246` (oraz Pitfall 7 w `05-RESEARCH.md`).
**Fix:** Wydzielić helper przycinający po `runes` (bez rozbijania par surogatów) i opcjonalnie po limicie bajtów UTF-8 (`utf8.encode(chunk).length`), używać go w `buildBoundedCopyTitle` i `_boundedTitle`, a w `saveProject` weryfikować `utf8.encode(...)` dla `configJson`, `bodyJson`, `sleeveJson` i `notes` (wraz z testem emulatora dla 120 polskich liter w `titlePl`).

### WR-13: Brak ograniczeń `min`/`max` w formularzu normalizacji wzoru i utrata precyzji 2 miejsc w `_NumField`

**File:** `lib/ui/tab_setup.dart:300-335, 1164-1165, 1179-1191`
**Issue:** Pola w `_buildOriginalPatternCard` (`origGaugeSts`, `origGaugeRows`, `origNeckSts`, `origChestSts`, `origSleeveSts`, `origYokeRows`) nie przekazują parametrów `min`/`max`, więc przyjmują domyślne `0..200` / `0..999`, podczas gdy `RaglanConfig.fromJson` (`raglan_models.dart:424-429`) przycina je do `4..40`, `6..60`, `24..250`, `40..500`, `16..200`, `10..140`. Wpisane np. `0` jest po cichu przeliczane jako `4.0` w `normalizeConfig` i nadpisywane przy przeładowaniu. Dodatkowo `_NumFieldState._fmt()` zaokrągla do `1` miejsca po przecinku (`fmtDec(v, 1)`), więc rozmiary drutów `3.25` lub `3.75` mm są wyświetlane jako `3,3` / `3,8` i przy kolejnym zatwierdzeniu (`(v - widget.value).abs() > 1e-6`) mogą zostać nadpisane.
**Fix:** Dodać `min`/`max` do wszystkich 6 pól w `_buildOriginalPatternCard` zgodne z `RaglanConfig.fromJson` oraz rozszerzyć `_fmt(double v)`:
```dart
String _fmt(double v) {
  if (v == v.roundToDouble()) return v.round().toString();
  final twoDec = fmtDec(v, 2);
  return twoDec.endsWith('0') ? fmtDec(v, 1) : twoDec;
}
```

### WR-14: Nieobsłużone wyjątki `Clipboard.setData` w `UnauthorizedAccessPanel`

**File:** `lib/ui/access_denied_panel.dart:31-40, 50-59`
**Issue:** Wywołanie `launchUrl` w `_handleMailto` jest chronione przez `try/catch`, lecz `Clipboard.setData(...)` w `_copyAdminEmail` (`:32`) i w fallbacku `_handleMailto` (`:51`) nie obsługuje wyjątków (np. w kontekstach przeglądarki bez uprawnień do schowka). Dodatkowo logika kopiowania i `SnackBar` jest zduplikowana.
**Fix:**
```dart
Future<void> _copyAdminEmail(BuildContext context) async {
  var copied = false;
  try {
    await Clipboard.setData(const ClipboardData(text: kAdminEmailLower));
    copied = true;
  } catch (_) {
    copied = false;
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        copied
            ? 'Skopiowano adres e-mail: $kAdminEmailLower'
            : 'Nie udało się skopiować automatycznie — zaznacz adres: $kAdminEmailLower',
      ),
    ),
  );
}
```
W `_handleMailto` przy `if (!launched) await _copyAdminEmail(context);`.

## Info

### IN-01: Nieużywany getter `RaglanConfig.progressStorageKey`

**File:** `lib/engine/raglan_models.dart:484-488`
**Issue:** Getter `progressStorageKey` nie ma żadnego odwołania w `lib/` ani `test/` (pozostałość sprzed przejścia na identyfikator dokumentu Firestore i `pracownia_last_project_<uid>`).
**Fix:** Usunąć martwy getter `progressStorageKey` (a jeśli nie jest już potrzebny import `dart:convert`, usunąć również go).

### IN-02: Brak przywracania pola po `blur` w `_PatternTitleField` i polach `deferCommit: false` oraz duplikacja `_NumField`/`_IntField`

**File:** `lib/ui/tab_setup.dart:1167-1177, 1267-1277, 1348-1391`
**Issue:** Po wyczyszczeniu `_PatternTitleField` do pustego tekstu i opuszczeniu pola (`blur`), pole zostaje puste, mimo że `config.titlePl` i AppBar trzymają starą nazwę. Analogicznie `_NumField`/`_IntField` przy `deferCommit: false` zostawiają po `blur` wpisane niepoprawne wartości (np. `999`). Dodatkowo `_NumField` i `_IntField` powielają ok. 100 linii niemal identycznej logiki fokusu.
**Fix:** Dodać przywracanie `widget.value` w `_onFocusChange` przy utracie fokusu w `_PatternTitleField` i przy `deferCommit: false`, a opcjonalnie wydzielić wspólny helper/widget bazowy dla pól liczbowych.

### IN-03: Cichy `catch (_)` w `CloudProjectsService.listProjects()` ukrywa uszkodzone dokumenty

**File:** `lib/services/cloud_projects_service.dart:171-173`
**Issue:** Błędy parsowania dokumentu są po cichu ignorowane bez żadnej diagnostyki — jeśli konkretny dokument w Firestore ulegnie uszkodzeniu, wzór znika z listy bez komunikatu i bez śladu w logach.
**Fix:** Dodać bezpieczny log diagnostyczny (`debugPrint`, bez danych osobowych/treści notatek) oraz ewentualnie licznik pominiętych wpisów.

### IN-04: Przełączenie typu wyrobu na `GarmentType.hat` nie zeruje `_simulateKomin`

**File:** `lib/ui/studio_shell.dart:398-410`
**Issue:** Przy przełączeniu z kardiganu/swetra z aktywnym `simulateKomin == true` na czapkę `effective` dostaje `unIncreasedNeckRows: 0`, lecz flaga `_simulateKomin` pozostaje `true`. Ponowne przełączenie na kardigan/sweter po cichu przywraca symulację błędu komina (`16` rzędów).
**Fix:** Ustawić `final komin = (simKomin ?? _simulateKomin) && next.garmentType != GarmentType.hat;`.

### IN-05: Luka w pokryciu testów dla wyścigów `inFlight`, usuwania z aktywnym timerem i zamykania dialogu `D-07`

**File:** `test/phase5_flows_test.dart:587-616, 1360-1386`
**Issue:** Test `'deleting last active pattern cancels pending auto-save...'` (`:1360-1386`) opróżnia timer już w linii `1363` przy wejściu na listę wzorów (`savesBeforeDelete == 1`), więc faktycznie nie testuje anulowania aktywnego timera ani oczekiwania na `inFlight != null` (`studio_shell.dart:706-715`). Test serializacji (`:587-616`) nie sprawdza też przeplotu aktywnego zapisu z `_createNewPattern`, `_openCloudPattern`, `_renameCloudPattern` i `_handleSignOut`, co pozwoliło przeoczyć `CR-01` i `WR-01`, oraz brak testu zamykania dialogu `D-07` bez wyboru (`CR-02`).
**Fix:** Rozszerzyć `test/phase5_flows_test.dart` o scenariusze z bramką `Completer` aktywną podczas usuwania, wylogowania, zmiany wzoru i `renameProject` oraz o test `barrierDismissible: false` dla `showGuestDraftOnSignInDialog`.

---

_Reviewed: 2026-12-26T06:56:33Z_
_Reviewer: agent (gsd-code-reviewer)_
_Depth: standard_
