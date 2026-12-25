# Phase 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie - Pattern Map

**Mapped:** 2026-12-25
**Files analyzed:** 16 (14 z zakresu fazy — w tym rozdzielone `firebase_bootstrap.dart` i `firebase_options.dart` — oraz 2 implikowane z `05-RESEARCH.md`; dodatkowo `firestore.rules` i `lib/ui/tab_visualizer.dart` jako referencje tylko do odczytu)
**Analogs found:** 16 / 16 (14 `exact`, 2 `role-match`; 4 specyficzne mechanizmy bez odpowiednika opisano w sekcji `No Analog Found`)

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match Quality |
|-------------------|------|-----------|----------------|---------------|
| `pubspec.yaml` | config | static-config | `pubspec.yaml` (istniejący plik) | exact |
| `lib/engine/raglan_models.dart` | model | transform | `lib/engine/raglan_models.dart` (`toJson`, `mergePatch`, `copyWith`) | exact |
| `lib/engine/raglan_engine.dart` | service | transform | `lib/engine/raglan_engine.dart` (`builtInPresets`) | exact |
| `lib/services/auth_allowlist_service.dart` | service | event-driven | `lib/services/auth_allowlist_service.dart` (`ChangeNotifier` + `authStateChanges`) | exact |
| `lib/services/cloud_projects_service.dart` | service | CRUD | `lib/services/cloud_projects_service.dart` + `lib/services/auth_allowlist_service.dart` | exact |
| `lib/services/firebase_bootstrap.dart` | config | request-response | `lib/services/firebase_bootstrap.dart` (tylko weryfikacja, bez zmian) | exact |
| `lib/firebase_options.dart` | config | static-config | `lib/firebase_options.dart` (tylko weryfikacja, bez zmian) | exact |
| `lib/ui/access_denied_panel.dart` *(nowy, implikowany D-03)* | component | event-driven | `lib/ui/patterns_list_view.dart` (linie 388-441) + `lib/ui/account_dialogs.dart` | role-match |
| `lib/ui/studio_shell.dart` | controller | event-driven / CRUD | `lib/ui/studio_shell.dart` (istniejący orkiestrator sesji i auto-save) | exact |
| `lib/ui/patterns_list_view.dart` | component | CRUD | `lib/ui/patterns_list_view.dart` (`_RenamePatternDialog`, `showDeletePatternConfirmDialog`) | exact |
| `lib/ui/tab_setup.dart` | component | transform / event-driven | `lib/ui/tab_setup.dart` (`_PatternTitleField`, `_NumField`, `_IntField`) | exact |
| `lib/ui/tab_steps.dart` | component | transform / event-driven | `lib/ui/tab_steps.dart` (`CustomScrollView` + `SliverList.builder`) | exact |
| `lib/ui/tab_verifier_assistant.dart` | component | request-response | `lib/ui/tab_verifier_assistant.dart` + `lib/ui/patterns_list_view.dart` (brama auth) | exact |
| `test/raglan_engine_test.dart` | test | transform | `test/raglan_engine_test.dart` (testy niezmienników i `builtInPresets`) | exact |
| `test/widget_test.dart` | test | event-driven | `test/widget_test.dart` (testy desktop/mobile i trybu gościa) | exact |
| `test/phase5_flows_test.dart` *(nowy)* | test | event-driven / CRUD | `test/widget_test.dart` (brak fake DI w repo — patrz `No Analog Found`) | role-match |

> **Pliki poza modyfikacją (locked references):**
> - `firestore.rules` — **nie dotykać** (decyzja `D-01`, audyt **5/5**).
> - `lib/ui/tab_visualizer.dart` — nie wymaga zmian; `onSwitchRaglanLineStyle` (linia 80) już deleguje do `StudioShell._recompute` → przyszłego `_requestConfigChange` (`D-06`).

---

## Pattern Assignments

### `pubspec.yaml` (config, static-config)

**Analog:** `pubspec.yaml` (własny plik)

**Wzorzec sekcji zależności** (linie 30-45):
```yaml
dependencies:
  flutter:
    sdk: flutter
  material_ui: ^1.1.0

  # The following adds the Cupertino Icons font to your application.
  # Use with the CupertinoIcons class for iOS style icons.
  cupertino_icons: ^1.0.8
  firebase_core: ^5.3.0
  firebase_auth: ^7.2.0
  cloud_firestore: ^7.3.0
  firebase_ai: ^5.3.0
  file_picker: ^13.6.3
  http: ^1.7.0
  shared_preferences: ^2.5.6
```
**Co zmienić:** Dodać `url_launcher: ^6.3.3` (zweryfikowane dla `D-03`, `mailto:bartosz.jankiewicz@gmail.com`) przez `/opt/flutter/bin/flutter pub add url_launcher:^6.3.3`. Nie importować bezpośrednio tranzytywnego `package:web` (`analysis_options.yaml` aktywuje `package:flutter_lints/flutter.yaml`, który wymusza `depend_on_referenced_packages`).

---

### `lib/engine/raglan_models.dart` (model, transform)

**Analog:** `lib/engine/raglan_models.dart` (linie 311-365, 435-451)

**Core pattern — operacje oparte na `toJson()`** (linie 435-445):
```dart
  /// Apply a partial JSON patch (e.g. from Gemini image extraction).
  RaglanConfig mergePatch(Map<String, dynamic> patch) {
    final current = toJson();
    for (final entry in patch.entries) {
      if (entry.value != null && current.containsKey(entry.key)) {
        current[entry.key] = entry.value;
      }
    }
    return RaglanConfig.fromJson(current);
  }
```

**Enumy i konwersja ID** (linie 3-18, 36-59):
```dart
enum GarmentType {
  cardigan('cardigan', 'Kardigan rozpinany'),
  pullover('pullover', 'Sweter w okrążeniach'),
  hat('hat', 'Czapka raglanowa');

  const GarmentType(this.id, this.labelPl);
  final String id;
  final String labelPl;
```

**Co skopiować / dodać:** Metodę `bool hasStructuralDifferenceFrom(RaglanConfig other)` wzorowaną na `mergePatch`: iterować po kluczach `toJson()` z jawnym zbiorem `_nonStructuralKeys = {'id', 'titlePl', 'yarnPrimaryColor', 'yarnMohairColor', 'mohairFuzz', 'primaryYarnName', 'secondaryYarnName', 'primarySkeinsAvailable', 'primaryMetersPerSkein', 'secondarySkeinsAvailable', 'secondaryMetersPerSkein'}` i porównywać liczby z tolerancją `(va - vb).abs() > 1e-6` (`D-06`). Dzięki użyciu `toJson()` żadne przyszłe pole konstrukcyjne nie wypadnie z ochrony postępu.

---

### `lib/engine/raglan_engine.dart` (service, transform)

**Analog:** `lib/engine/raglan_engine.dart` (linie 17-172)

**Imports pattern** (linie 1-5):
```dart
import 'dart:math' as math;

import 'raglan_models.dart';
import 'stitch_catalog.dart';
```

**Core pattern — definicje `RaglanConfig` w `builtInPresets`** (linie 17-67 — wzór startowy Małgosi):
```dart
const Map<String, RaglanConfig> builtInPresets = {
  'wife_turquoise_cardigan': RaglanConfig(
    id: 'wife_turquoise_cardigan',
    titlePl: 'Turkusowy kardigan w szachownicę 3×4 (wg beżowego swetra)',
    garmentType: GarmentType.cardigan,
    sizingMode: SizingMode.dimensions,
    raglanLineStyle: RaglanLineStyle.straightCyclic,
    gaugeSts: 18.0,
    gaugeRows: 24.0,
    needleMm: 5.0,
    ribNeedleMm: 4.0,
    mainStitch: 'checkerboard',
    motifW: 3,
    motifH: 4,
    // ...
  ),
```
**Co zachować / dodać:**
- **Nie usuwać** `cable_pullover` ani `raglan_hat` z `builtInPresets` (używane przez `test/raglan_engine_test.dart:7-18,59-75`).
- Obok `builtInPresets` dodać funkcję `createNeutralConfigForType(GarmentType type, {String? titlePl})` dla okna `+ Nowy wzór` (`D-09`) — wzorując się na polach `RaglanConfig(...)` z linii 18-171.
- Wzór startowy aplikacji i pustego konta (`D-04`): wyłącznie `builtInPresets['wife_turquoise_cardigan']!`.

---

### `lib/services/auth_allowlist_service.dart` (service, event-driven)

**Analog:** `lib/services/auth_allowlist_service.dart` (własny plik)

**Stała administratora i model stanu sesji** (linie 10, 28-47):
```dart
const String kAdminEmailLower = 'bartosz.jankiewicz@gmail.com';
```
```dart
class AuthSessionState {
  const AuthSessionState({
    required this.cloudConfigured,
    this.user,
    this.isCheckingAccess = false,
    this.isAdmin = false,
    this.isAuthorized = false,
    this.errorPl,
  });

  final bool cloudConfigured;
  final User? user;
  final bool isCheckingAccess;
  final bool isAdmin;
  final bool isAuthorized;
  final String? errorPl;

  bool get isSignedIn => user != null;
  String? get emailLower => user?.email?.trim().toLowerCase();
}
```

**Core pattern — nasłuchiwanie `authStateChanges()`** (linie 49-59, 74-80):
```dart
class AuthAllowlistService extends ChangeNotifier {
  AuthAllowlistService() {
    _init();
  }

  StreamSubscription<User?>? _authSub;
  AuthSessionState _state = AuthSessionState(
    cloudConfigured: FirebaseBootstrap.isConfigured,
  );

  AuthSessionState get state => _state;
```
**Auth/Guard pattern** (linie 89-143): admin sprawdzany po `verified && emailLower == kAdminEmailLower`, inni po `allowed_users/{emailLower}`. W stanie `isCheckingAccess: true` (linie 114-119) UI powinno pokazywać spinner, a nie błąd dostępu.
**Uwaga pod DI/testy:** Konstruktor obecnie od razu wywołuje `_init()`. W testach fake klasa powinna używać `implements AuthAllowlistService` (lub dodać opcjonalny parametr `bool autoInit = true` / konstruktor `AuthAllowlistService.test()` tylko jeśli plan wybierze `extends`).

---

### `lib/services/cloud_projects_service.dart` (service, CRUD)

**Analog:** `lib/services/cloud_projects_service.dart` (własny plik)

**Imports pattern** (linie 1-10):
```dart
import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../engine/raglan_engine.dart';
import '../engine/raglan_models.dart';
import 'auth_allowlist_service.dart';
import 'firebase_bootstrap.dart';
```

**Core pattern — guard uprawnień i generowanie ID** (linie 57-64, 74-78, 93-103):
```dart
  static String generatePatternId() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    final randHex4 = _rng
        .nextInt(0x10000)
        .toRadixString(16)
        .padLeft(4, '0');
    return 'wzor_${ts}_$randHex4';
  }

  bool get canSync =>
      _db != null &&
      authService.state.isAuthorized &&
      authService.state.user != null &&
      authService.state.emailLower != null;
```

**Error handling pattern** (linie 181-241): funkcje mutujące (`saveProject`, `renameProject`, `deleteProject`) zwracają `Future<String?>` (`null` = sukces, polski komunikat błędu = porażka), sprawdzają limity (`16384` / `4096` / `2000`) i łapią wyjątki `try { ... } catch (e) { return '...: $e'; }`.
**Sortowanie listy** (linie 173-177):
```dart
    projects.sort((a, b) {
      final ad = a.updatedAt ?? a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd = b.updatedAt ?? b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bd.compareTo(ad);
    });
```
**Luka do zabezpieczenia:** `saveProject` (linie 211-236) robi `ref.get()` → `ref.set()`/`ref.update()`. Dwa równoległe wywołania na nowym dokumencie złamią regułę niezmienności `createdAt` w `firestore.rules` — serializować po stronie `StudioShell._flushCloudSave()`.

---

### `lib/services/firebase_bootstrap.dart` i `lib/firebase_options.dart` (config, request-response / static-config)

**Analog:** istniejące pliki — **brak planowanych zmian kodu w Fazie 5** (tylko kontrola procesu budowania).

**Wzorzec fallbacku `databaseId`** (`lib/firebase_options.dart` linie 29-30):
```dart
  static String get databaseId =>
      _envDatabaseId.isNotEmpty ? _envDatabaseId : '(default)';
```

**Wzorzec priorytetu ładowania** (`lib/services/firebase_bootstrap.dart` linie 45-102): najpierw `--dart-define` (linie 46-64), potem runtime `/firebase-config.json` (linie 67-102), który w `web/firebase-config.json:8` zawiera `"databaseId": "pracownia-raglanu-db"`.
**Wniosek dla planisty:** W tasku `flutter build web --release` nie przekazywać niepełnego `--dart-define` bez `FIREBASE_DATABASE_ID=pracownia-raglanu-db` — najbezpieczniej budować bez `--dart-define`.

---

### `lib/ui/access_denied_panel.dart` *(nowy, implikowany D-03)* (component, event-driven)

**Analog:** `lib/ui/patterns_list_view.dart` (linie 388-441) + `lib/ui/studio_theme.dart` (kolory `StudioColors`)

**Imports pattern** (wg konwencji `lib/ui/account_dialogs.dart` linie 1-4):
```dart
import 'package:material_ui/material_ui.dart';

import '../services/auth_allowlist_service.dart';
import 'studio_theme.dart';
```
*(Dodatkowo: `package:flutter/services.dart` dla `Clipboard` i `package:url_launcher/url_launcher.dart` dla `mailto:`.)*

**Core pattern — stan sprawdzania vs brak dostępu do skopiowania** (`lib/ui/patterns_list_view.dart` linie 389-435):
```dart
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (authState.isCheckingAccess) ...[
                      const Center(child: CircularProgressIndicator()),
                      const SizedBox(height: 14),
                      const Text(
                        'Sprawdzam uprawnienia konta...',
                        textAlign: TextAlign.center,
                      ),
                    ] else ...[
                      const Icon(
                        Icons.hourglass_top_rounded,
                        size: 38,
                        color: StudioColors.amber,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        authState.errorPl ??
                            'To konto oczekuje na dodanie przez administratora do listy uprawnionych.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
```
**Co rozbudować względem analogu:** Jeden współdzielony komponent (pełna karta dla `PatternsListView` oraz kompaktowy wariant dla `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView`): `SelectableText(kAdminEmailLower)`, klikalny link/przycisk `mailto:` (`url_launcher` z fallbackiem `Clipboard.setData` + `SnackBar`), przycisk **„Wyloguj”** (`onSignOut`), **„Sprawdź ponownie”** (`onRecheckAccess`) oraz opcjonalny **„Wróć do aktualnego wzoru”** (`onBack`). Obsługuje też `isCheckingAccess == true` (spinner).

---

### `lib/ui/studio_shell.dart` (controller, event-driven / CRUD)

**Analog:** `lib/ui/studio_shell.dart` (własny plik)

**Imports pattern** (linie 1-17):
```dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engine/raglan_engine.dart';
import '../engine/raglan_models.dart';
import '../services/auth_allowlist_service.dart';
import '../services/cloud_projects_service.dart';
import '../services/gemini_knitting_service.dart';
import 'account_dialogs.dart';
import 'patterns_list_view.dart';
import 'studio_theme.dart';
import 'tab_setup.dart';
import 'tab_steps.dart';
import 'tab_verifier_assistant.dart';
import 'tab_visualizer.dart';
```

**DI / konstruktor do rozbudowy** (linie 19-31, 66-76):
```dart
class StudioShell extends StatefulWidget {
  const StudioShell({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;
```
Dodać opcjonalne `authService`, `cloudService`, `geminiService` (i nie wywoływać `dispose()` na wstrzykniętym `authService`, patrz linie 512-518). Zapisywać `late final Future<SharedPreferences?> _prefsFuture` zamiast nie-`await`owanego `_initPrefs()` (linie 75, 78-84).

**Debounced auto-save i `flush` pattern** (linie 216-235, 333-342):
```dart
  void _scheduleAutoSave({required Duration delay}) {
    if (_cloudService.canSync) {
      _autoSaveTimer?.cancel();
      _autoSaveTimer = Timer(delay, () {
        unawaited(_flushCloudSave(showSnackOnError: false));
      });
    } else if (!_authService.state.isSignedIn) {
      _hasUnsavedGuestEdits = true;
    }
  }
```
```dart
  Future<void> _openPatternsList() async {
    if (_cloudService.canSync && (_autoSaveTimer?.isActive ?? false)) {
      await _flushCloudSave(showSnackOnError: false);
    }
    if (!mounted) return;
    setState(() => _showingPatternsList = true);
    if (_cloudService.canSync) {
      await _refreshCloudProjects(showLoader: true);
    }
  }
```
**Co poprawić w delcie:**
- `_flushCloudSave()` (linie 227-263): serializować `_activeSaveFuture` + `_pendingSaveAfterCurrent`; sprawdzać zgodność `startedUid` i `startedProjectId` po `await`.
- `_deleteCloudPattern()` (linie 459-495): anulować `_autoSaveTimer` i poczekać na `_activeSaveFuture` przed `deleteProject`, gdy usuwany jest aktywny wzór.
- `_onAuthChanged()` (linie 92-116) + `_handleSignOut()`: śledzić `_lastSignedInUid`, resetować cały RAM (wzór Małgosi, `0` rzędów, `_cloudProjects = const []`, `_tabIndex = 0`, `_showingPatternsList = false`, `_sessionEpoch++` dla resetu czatu AI w `TabVerifierAssistantView`) przy wylogowaniu / utracie sesji (`D-08`).
- `_bootstrapUserPatterns()` (linie 118-163): najpierw `await _prefsFuture`, potem `listProjects()`; dla pustego konta auto-zapis bieżącego wzoru; dla niepustego + `_hasUnsavedGuestEdits` → dialog `D-07`; dla otwieranego wzoru inteligentny wybór zakładki `completedRowsCount > 0 ? 2 : 0` + inkrementacja `_stepsFocusToken` (`D-11`).
- `_recompute()` (linie 265-287) i `onApplyAiPatch` (linie 582-588): przekształcić w async guard `_requestConfigChange` wywołujący 3-opcyjny dialog `D-06` gdy `completedRowsCount > 0 && _config.hasStructuralDifferenceFrom(effective)`.
- `_duplicateCloudPattern()` (linie 430-457): otworzyć dialog nazwy kopii z bezpiecznym `buildBoundedCopyTitle` (`maxLen - ' (kopia)'.length`), zapisać z `0%` postępu i natychmiast otworzyć (`D-10`).
- Usunąć `_selectPreset` (linie 289-305, `D-04`) i `_saveCurrentDraftToCloud` (linie 497-505, `D-05`).

**Error handling pattern** (linie 416-419, 447-450, 468-471): `if (!mounted) return; if (err != null) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err))); return; }`.

---

### `lib/ui/patterns_list_view.dart` (component, CRUD)

**Analog:** `lib/ui/patterns_list_view.dart` (własny plik)

**Validation & Dialog pattern — do skopiowania dla dialogu nazwy kopii (`D-10`)** (linie 176-255):
```dart
Future<String?> showRenamePatternDialog(
  BuildContext context, {
  required String initialTitle,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _RenamePatternDialog(initialTitle: initialTitle),
  );
}
```
```dart
  void _submit() {
    final t = _ctrl.text.trim();
    if (t.isEmpty) {
      setState(() => _error = 'Wpisz nazwę wzoru.');
      return;
    }
    if (t.length > 120) {
      setState(() => _error = 'Nazwa może mieć maksymalnie 120 znaków.');
      return;
    }
    Navigator.of(context).pop(t);
  }
```
*(Można sparametryzować `_RenamePatternDialog` o `dialogTitle` / `fieldLabel` / `confirmLabel` zamiast duplikować klasę formularza dla `D-10`!)*

**Confirmation dialog pattern — do skopiowania dla dialogów `D-06` i `D-07`** (linie 257-282):
```dart
Future<bool> showDeletePatternConfirmDialog(
  BuildContext context, {
  required String titlePl,
}) async {
  final res = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Usunąć wzór?'),
      content: Text(
        'Wzór „$titlePl” oraz zapisany w nim postęp rzędów zostaną trwale usunięte z bazy.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: StudioColors.crimson),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Usuń'),
        ),
      ],
    ),
  );
  return res ?? false;
}
```

**Co zmienić w tym pliku:**
- Linie 14-174 (`_CreatePatternDialog`): zastąpić `_defaultTemplateTitles` i presetowe `ChoiceChip` (`'Kardigan (turkus)'`, `'Sweter warkoczowy'`, `'Czapka raglanowa'`) wyborem `NewPatternChoice` (`Kardigan`, `Sweter w okrążeniach`, `Czapka`, `Kopia bieżącego wzoru`, `D-09`). Naprawić przycinanie sufiksu `' (kopia)'` (linie 77-81 — obecnie ucina koniec z sufiksem zamiast uciąć bazę przed doklejeniem!).
- Linie 290-291, 299, 309-310, 318, 519-561: usunąć baner ręcznego zapisu *„Zapisz bieżący wzór w bazie”* i props `onSaveCurrentDraft` / `isCurrentPersistedInCloud` / `currentUnsavedTitle` (`D-05`).
- Linie 388-441: zastąpić wspólnym `UnauthorizedAccessPanel` z przyciskiem `Wyloguj` i `mailto:` (`D-03`).
- Zachować `_PatternListCard` (linie 648-806), sortowanie i pusty stan `'+ Utwórz pierwszy wzór'` (linie 581-618, `D-12`).

---

### `lib/ui/tab_setup.dart` (component, transform / event-driven)

**Analog:** `lib/ui/tab_setup.dart` (własny plik)

**Pattern — pole tekstowe bez skakania kursora** (linie 1333-1375):
```dart
class _PatternTitleFieldState extends State<_PatternTitleField> {
  late final TextEditingController _ctrl;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _PatternTitleField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && old.value != widget.value) {
      _ctrl.text = widget.value;
    }
  }
```

**Pattern — pola liczbowe do modyfikacji pod `D-06`** (linie 1244-1257, 1304-1317):
```dart
    return TextField(
      controller: _ctrl,
      focusNode: _focus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: widget.label),
      onChanged: (raw) {
        final v = double.tryParse(raw.trim().replaceAll(',', '.'));
        if (v != null && v >= widget.min && v <= widget.max) {
          widget.onChanged(v);
        }
      },
    );
```
**Co zmienić:**
- Usunąć `_PresetMeta`, `_presetMetas`, `_buildPresets`, `activePresetId`, `onSelectPreset` (linie 7-31, 36, 43, 53, 60, 79, 201-288; `D-04`).
- W `_buildPatternIdentityCard` (linie 125-199): zaktualizować opis auto-save (usunąć wzmiankę o ręcznym kliknięciu „Lista wzorów”, `D-05`) oraz rozróżnić `niezalogowany` vs `zalogowany bez dostępu` vs `sprawdzanie uprawnień` przez wspólny `UnauthorizedAccessPanel` (kompaktowy wariant z `bartosz.jankiewicz@gmail.com`, `mailto:`, `Wyloguj`, `D-03`).
- W `_NumField` / `_IntField` (linie 1197-1318): dodać opcjonalne `bool deferCommit = false` (włączane dla pól strukturalnych gdy `completedRowsCount > 0`), commit na `onSubmitted` i `!_focus.hasFocus` oraz przywracanie `_ctrl.text = _fmt(widget.value)` po odrzuceniu w dialogu `D-06`. **Nie** włączać `deferCommit`/dialogu dla suwaka `mohairFuzz` (linie 831-841), kolorów (linie 777-820) ani pól zapasu motków (linie 847-877).

---

### `lib/ui/tab_steps.dart` (component, transform / event-driven)

**Analog:** `lib/ui/tab_steps.dart` (własny plik)

**Core pattern — `CustomScrollView` + leniwy `SliverList.builder`** (linie 126-128, 302-331):
```dart
        child: CustomScrollView(
          slivers: [
            // ... SliverToBoxAdapter nagłówka ...
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                sliver: SliverList.builder(
                  itemCount: itemCount,
                  itemBuilder: (context, idx) {
                    if (showBody) {
                      final r = filteredBody[idx];
                      final done = widget.completedBodyRows.contains(
                        r.rowNumber,
                      );
                      return _BodyRowCard(
                        row: r,
                        done: done,
                        onToggle: () => widget.onToggleBodyRow(r.rowNumber),
                        onShow3D: () => widget.onShowRowIn3D(r.rowNumber),
                        onVerify: () => widget.onVerifyRow(r.rowNumber),
                      );
                    }
                    final r = filteredSleeves[idx];
                    final done = widget.completedSleeveRows.contains(
                      r.rowNumber,
                    );
                    return _SleeveRowCard(
                      row: r,
                      done: done,
                      onToggle: () => widget.onToggleSleeveRow(r.rowNumber),
                    );
                  },
                ),
              ),
          ],
        ),
```
**Co zmienić:**
- Dodać `ScrollController`, `openFocusToken` (`int`), `_handledFocusToken`, `_targetRowNumber`, `GlobalKey _targetRowKey` i dodać `super.key` do `_BodyRowCard` (linia 340) oraz `_SleeveRowCard` (linia 490) pod auto-scroll `D-11` (post-frame callback + ograniczona estymacja offsetu + `Scrollable.ensureVisible`). Nie przewijać w `build()` ani przy odhaczaniu rzędu.
- Zastąpić linię 272 (`'Tryb bez logowania — postęp nie zapisuje się w bazie'`) logiką rozróżniającą: niezalogowany / `isCheckingAccess` / zalogowany bez dostępu (kompaktowy `UnauthorizedAccessPanel`, `D-03`) / uprawniony auto-save.

---

### `lib/ui/tab_verifier_assistant.dart` (component, request-response)

**Analog:** `lib/ui/tab_verifier_assistant.dart` (własny plik)

**Core pattern — `didUpdateWidget` i `onApplyAiPatch`** (linie 29, 55-63, 148-166):
```dart
  final void Function(Map<String, dynamic> patch, String summaryPl) onApplyAiPatch;
```
```dart
  @override
  void didUpdateWidget(covariant TabVerifierAssistantView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.verifyRowNumber != widget.verifyRowNumber ||
        oldWidget.pattern.config.id != widget.pattern.config.id) {
      _syncRowCtrl();
      _actualSections.clear();
    }
  }
```
```dart
      setState(() {
        _analyzingImage = false;
        _aiNotice = 'Odczytano i zastosowano parametry: ${res.summaryPl}';
        // ... dopisuje komunikat sukcesu PRZED wywołaniem onApplyAiPatch!
      });
      widget.onApplyAiPatch(res.patch, res.summaryPl);
```

**Auth/Guard pattern** (linie 536-551):
```dart
          : !auth.isAuthorized
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  auth.errorPl ??
                      'To konto czeka na akceptację administratora.',
                  style: const TextStyle(fontSize: 13, height: 1.45),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => widget.authService.recheckAccess(),
                  child: const Text('Sprawdź ponownie'),
                ),
              ],
            )
```
**Co zmienić:**
- Zmienić `onApplyAiPatch` na `Future<bool>` (lub `Future<String?>`), aby `_pickAndAnalyzePhoto` wypisywało komunikat dopiero po decyzji z dialogu `D-06` (zastosowano / utworzono kopię / anulowano).
- Zastąpić blok `!auth.isAuthorized` (linie 536-551) przez wspólny `UnauthorizedAccessPanel` (obsłuży też brakujące `auth.isCheckingAccess`, `mailto:` i `Wyloguj` — `D-03`).
- Przekazać `activeProjectId` (zamiast samego `pattern.config.id`, które nie zmienia się dla klonu!) oraz resetować `_chatHistory`, `_pendingImageBytes`, `_pendingImageName`, `_actualSections` przez `ValueKey` sesji lub jawny `sessionEpoch` przy wylogowaniu (`D-08`).

---

### `test/raglan_engine_test.dart` (test, transform)

**Analog:** `test/raglan_engine_test.dart` (własny plik)

**Imports i pattern asercji niezmienników** (linie 1-18):
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:pracownia_raglanu/engine/raglan_engine.dart';
import 'package:pracownia_raglanu/engine/raglan_models.dart';
import 'package:pracownia_raglanu/engine/stitch_catalog.dart';

void main() {
  test('all built-in presets pass all 7 invariants', () {
    for (final entry in builtInPresets.entries) {
      final pattern = RaglanEngine.calculatePattern(entry.value);
      expect(
        pattern.invariants.allPassed,
        isTrue,
        reason:
            'Preset ${entry.key} failed invariants: ${pattern.invariants.checks.where((c) => !c.passed).map((c) => '${c.id}: ${c.detailPl}').join('; ')}',
      );
      expect(pattern.invariants.checks.length, equals(7));
    }
  });
```
**Co dodać:** testy dla `createNeutralConfigForType` (wszystkie 3 typy przechodzą `7/7` i zero `compressedNotationRe`, `D-09`), `hasStructuralDifferenceFrom` (`D-06`), `buildBoundedCopyTitle` (`D-10`, w tym polskie znaki i tytuł 120-znakowy) oraz `findFirstIncompleteTarget` (`D-11`).

---

### `test/widget_test.dart` (test, event-driven)

**Analog:** `test/widget_test.dart` (własny plik)

**Core pattern — testy viewportu desktop (`1280×900`) i mobile (`390×844`)** (linie 13-29):
```dart
  testWidgets('PracowniaRaglanuApp renders studio tabs without login wall on desktop', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PracowniaRaglanuApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Pracownia Raglanu'), findsOneWidget);
    expect(find.text('Nazwa i zarządzanie wzorem'), findsOneWidget);
    expect(find.text('Gotowe projekty startowe'), findsOneWidget);
```
**Co zaktualizować:**
- Linie 26 i 62: zamienić oczekiwanie na `'Gotowe projekty startowe'` na `findsNothing` (`D-04`).
- Linie 128: zamienić `'Czapka raglanowa'` na nową etykietę wyboru w oknie `+ Nowy wzór` (`'Czapka'`, `D-09`).

---

### `test/phase5_flows_test.dart` *(nowy)* (test, event-driven / CRUD)

**Analog:** `test/widget_test.dart` (wzorzec `testWidgets`, `tester.view.physicalSize`, `addTearDown`)

**Pattern testowy do przeniesienia z `test/widget_test.dart` (linie 16-22, 106-138):**
- Ustawiać `tester.view.physicalSize` + `devicePixelRatio = 1.0` + `addTearDown`.
- Używać `SharedPreferences.setMockInitialValues({})` (udostępniane przez `package:shared_preferences/shared_preferences.dart`, już w `pubspec.yaml:44`) do weryfikacji `PAT-02` i `PAT-06`.
- Testować `StudioShell` opakowany w `MaterialApp(theme: buildStudioTheme(Brightness.light), home: StudioShell(...))` z wstrzykniętymi fake serwisami (patrz `No Analog Found`).

---

## Shared Patterns

### Obsługa uprawnień i widoku braku dostępu (`D-01`, `D-02`, `D-03`)
**Source:** `lib/services/auth_allowlist_service.dart` (linie 10, 28-47) + `lib/ui/patterns_list_view.dart` (linie 388-441) → docelowo `lib/ui/access_denied_panel.dart`
**Apply to:** `PatternsListView`, `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView`
- Kolejność sprawdzeń: (1) `!auth.cloudConfigured` → tryb lokalny, (2) `!auth.isSignedIn` → tryb bez logowania / zachęta do logowania, (3) `auth.isCheckingAccess` → spinner, (4) `!auth.isAuthorized` → `UnauthorizedAccessPanel` z `kAdminEmailLower` (`mailto:` przez `url_launcher` + `SelectableText` + `Clipboard.setData`), przyciskiem **„Wyloguj”** (`_handleSignOut`) i **„Sprawdź ponownie”**.

### Kontrakt błędów serwisów chmurowych (`Future<String?>`)
**Source:** `lib/services/cloud_projects_service.dart` (linie 181-271) + `lib/ui/studio_shell.dart` (linie 416-419, 447-450, 468-471)
**Apply to:** wszystkie akcje CRUD w `StudioShell` (`_flushCloudSave`, `_renameCloudPattern`, `_duplicateCloudPattern`, `_deleteCloudPattern`)
- Serwis zwraca `null` przy sukcesie albo gotowy polski komunikat błędu. Caller zawsze sprawdza `if (!mounted) return;` po `await` i pokazuje `ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)))`.

### Walidacja nazwy wzoru (`1..120` znaków)
**Source:** `lib/ui/patterns_list_view.dart` (linie 83-94, 210-221) i `lib/services/cloud_projects_service.dart` (linie 99-103)
**Apply to:** `_CreatePatternDialog`, `_RenamePatternDialog`, dialog nazwy kopii (`D-10`), `_PatternTitleField`
- Po `trim()`: niepusta, `<= 120` znaków; przy doklejaniu `' (kopia)'` przycinać **bazę** do `120 - ' (kopia)'.length` przed konkatenacją.

### Motyw i stałe stylistyczne Material 3
**Source:** `lib/ui/studio_theme.dart` (linie 3-33, 81-209)
**Apply to:** wszystkie nowe widgety i dialogi (`access_denied_panel.dart`, dialogi `D-06` / `D-07` / `D-09` / `D-10`)
- Używać `StudioColors.teal`, `StudioColors.amber`, `StudioColors.crimson`, `StudioColors.lightBorder`/`darkBorder`, `SectionCard` i `Theme.of(context)`.

### Guard cyklu życia `mounted` i czyszczenie zasobów
**Source:** `lib/ui/studio_shell.dart` (linie 93, 135, 199, 244, 337, 396, 409, 446, 467, 512-518)
**Apply to:** `StudioShell`, `TabStepsView`, `TabVerifierAssistantView`, `PatternsListView`
- Po każdym `await`: `if (!mounted) return;`; w `dispose()`: zwalniać wszystkie `Timer`, `TextEditingController`, `FocusNode`, `ScrollController` (ale nie wstrzyknięty przez DI `AuthAllowlistService`).

---

## No Analog Found

Elementy bez istniejącego odpowiednika w repozytorium (planista powinien oprzeć się na sekcjach `Architecture Patterns` i `Code Examples` w `05-RESEARCH.md`):

| File | Role | Data Flow | Reason |
|------|------|-----------|--------|
| `test/phase5_flows_test.dart` (fake klasy `FakeAuthAllowlistService`, `FakeCloudProjectsService`, `FakeGeminiKnittingService` + `fakeAsync`) | test | event-driven / CRUD | W repo nie istnieją jeszcze testy z mockami/fake serwisów ani `StudioShell` z opcjonalnym DI; dotychczasowe testy sprawdzają wyłącznie czysty silnik i niezalogowany start aplikacji. |
| `lib/ui/access_denied_panel.dart` (wywołanie `url_launcher` dla `mailto:` + fallback `Clipboard`) | component | event-driven | Pakiet `url_launcher` nie jest jeszcze dodany do `pubspec.yaml` ani używany w żadnym pliku `lib/`. |
| `lib/ui/tab_steps.dart` (auto-scroll do nieukończonego rzędu w leniwym `SliverList.builder`) | component | event-driven | W projekcie nie ma jeszcze żadnego `ScrollController` z estymowanym skokiem do niezamontowanego elementu `SliverList.builder`. |
| `lib/ui/studio_shell.dart` (serializacja `_activeSaveFuture` + `_pendingSaveAfterCurrent` i 3-opcyjny dialog ochrony postępu `D-06`) | controller | CRUD / event-driven | Prototyp `8ec1912` nie ma kolejki zapisów ani dialogu ochrony postępu z 3 gałęziami (kopia / reset / anuluj). |

---

## Metadata

**Analog search scope:** `pubspec.yaml`, `analysis_options.yaml`, `web/firebase-config.json`, `lib/main.dart`, `lib/firebase_options.dart`, `lib/engine/`, `lib/services/`, `lib/ui/`, `test/` (wszystkie zweryfikowane przez `git ls-files` jako śledzone źródła)
**Files scanned:** 21
**Pattern extraction date:** 2026-12-25
