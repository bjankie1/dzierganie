---
phase: 261226-akg-przenies-odczyt-parametrow-ze-zdjecia-z-
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/ui/tab_verifier_assistant.dart
  - lib/ui/tab_setup.dart
  - lib/ui/studio_shell.dart
  - test/phase5_flows_test.dart
autonomous: true
requirements:
  - QUICK-261226-akg

estimate:
  tokens: 34000
  raw_tokens: 34000
  tasks: 2
  confidence: low

must_haves:
  truths:
    - "Dla zalogowanego i autoryzowanego użytkownika przycisk 'Dodaj zdjęcie wzoru / etykiety / swetra' wraz z opcjonalną wskazówką tekstową, miniaturą 48×48 i komunikatem statusu znajduje się w zakładce Projekt (TabSetupView) bezpośrednio pod kartą 'Nazwa i zarządzanie wzorem'."
    - "Zakładka Weryfikator (TabVerifierAssistantView) nie zawiera już przycisku wgrywania zdjęcia, podglądu miniatury, zależności file_picker ani callbacku onApplyAiPatch; zachowuje wyłącznie czat z Asystentem Dziewiarskim oraz zaktualizowany podtytuł i komunikat dla gościa."
    - "Gdy użytkownik jest zalogowany bez dostępu (isSignedInWithoutAccess == true), karta _PhotoConfigImportCard w TabSetupView jest całkowicie ukryta — w TabSetupView pozostaje dokładnie jeden panel UnauthorizedAccessPanel i zero tekstów 'Tryb bez logowania'."
    - "Wszystkie zabezpieczenia zdjęcia WR-06 i WR-09 są zachowane 1:1: limit 10 MB (_maxPhotoBytes), dozwolone rozszerzenia {'jpg', 'jpeg', 'png', 'webp'}, sprawdzenie file.lengthSync() przed readAsBytes(), sprawdzenie bytes.length > _maxPhotoBytes po odczycie oraz utrzymanie _analyzingImage = true przez cały await onApplyAiPatch zwalniane w finally."
    - "Aplikacja przechodzi /opt/flutter/bin/flutter analyze (0 problemów), /opt/flutter/bin/flutter test (All tests passed!), buduje się bez --dart-define z pracownia-raglanu-db w build/web/firebase-config.json, odpowiada HTTP 200 na https://pracownia-raglanu-4827.web.app, a git diff -- firestore.rules jest pusty."
  artifacts:
    - path: lib/ui/tab_setup.dart
      provides: "Opcjonalne parametry geminiService/onApplyAiPatch/photoPickerOverride w TabSetupView oraz stanowy widget _PhotoConfigImportCard ze stanami offline/gość/autoryzowany i ukryciem dla isSignedInWithoutAccess"
    - path: lib/ui/tab_verifier_assistant.dart
      provides: "TabVerifierAssistantView bez logiki, stanu, importów i UI importu parametrów ze zdjęcia oraz z uaktualnionym podtytułem i komunikatem dla gościa"
    - path: lib/ui/studio_shell.dart
      provides: "Przekazanie geminiService i onApplyAiPatch do TabSetupView oraz usunięcie onApplyAiPatch z TabVerifierAssistantView"
    - path: test/phase5_flows_test.dart
      provides: "Zaktualizowany test anulowania patcha AI ze zdjęcia dla TabSetupView oraz test integracyjny StudioShell weryfikujący umiejscowienie przycisku zdjęcia wyłącznie w TabSetupView"
  key_links:
    - from: lib/ui/studio_shell.dart
      to: lib/ui/tab_setup.dart
      via: "Przekazanie geminiService: _geminiService i onApplyAiPatch: _handleApplyAiPatch do TabSetupView"
    - from: lib/ui/studio_shell.dart
      to: lib/ui/tab_verifier_assistant.dart
      via: "Konstruktor TabVerifierAssistantView bez argumentu onApplyAiPatch"
    - from: lib/ui/tab_setup.dart
      to: lib/services/gemini_knitting_service.dart
      via: "_PhotoConfigImportCard._pickAndAnalyzePhoto wywołuje geminiService.extractConfigFromImage z userNote z _noteCtrl"
    - from: test/phase5_flows_test.dart
      to: lib/ui/studio_shell.dart
      via: "_wrapStudio z FakeAuthAllowlistService (isAuthorized: true) sprawdzający obecność przycisku zdjęcia w TabSetupView i jego brak w TabVerifierAssistantView"
---

<objective>
Przeniesienie odczytu parametrów projektu ze zdjęcia (wzór z książki, etykieta włóczki, zmierzony sweter) z karty `Asystent Dziewiarski` w zakładce `Weryfikator` (`TabVerifierAssistantView`) do nowej karty `Uzupełnij parametry ze zdjęcia` w zakładce `Projekt` (`TabSetupView`), spięcie w `StudioShell`, aktualizacja i rozszerzenie testów w `test/phase5_flows_test.dart` oraz publikacja świeżego buildu produkcyjnego wyłącznie na Firebase Hosting (`--only hosting`).

Purpose: Logiczne umieszczenie importu parametrów wejściowych w formularzu konfiguracji projektu zamiast w narzędziu weryfikacji rzędów, bez regresji zabezpieczeń `WR-06`/`WR-09` ani asercji panelu braku dostępu.
Output: Zmodyfikowane `lib/ui/tab_verifier_assistant.dart`, `lib/ui/tab_setup.dart`, `lib/ui/studio_shell.dart`, `test/phase5_flows_test.dart`, build `build/web` i wdrożenie Firebase Hosting dla `pracownia-raglanu-4827` (bez `git commit`/`git push` i bez modyfikacji `firestore.rules`).
</objective>

<execution_context>
@~/.gemini/antigravity/gsd-core/workflows/execute-plan.md
@~/.gemini/antigravity/gsd-core/templates/summary.md
</execution_context>

<context>
@.planning/STATE.md
@lib/ui/tab_setup.dart
@lib/ui/tab_verifier_assistant.dart
@lib/ui/studio_shell.dart
@test/phase5_flows_test.dart
</context>

<tasks>

<task type="auto" tdd="true">
  <name>Task 1: Przenieś import parametrów ze zdjęcia z TabVerifierAssistantView do TabSetupView, podepnij w StudioShell i zaktualizuj testy</name>
  <files>lib/ui/tab_verifier_assistant.dart, lib/ui/tab_setup.dart, lib/ui/studio_shell.dart, test/phase5_flows_test.dart</files>
  <behavior>
    - Test 1 (zaktualizowany test anulowania patcha AI w `test/phase5_flows_test.dart`): `TabSetupView` wywołany z `geminiService`, `onApplyAiPatch` zwracającym `null` (inkrementującym licznik `applyCalls`) oraz `photoPickerOverride` po kliknięciu `'Dodaj zdjęcie wzoru / etykiety / swetra'` wywołuje `gemini.extractCalls == 1`, `applyCalls == 1`, wyświetla dokładnie `'Anulowano zastosowanie odczytu ze zdjęcia.'` i nie wyświetla tekstu `'Próbka 24 o.'`.
    - Test 2 (nowy test integracyjny `StudioShell` w `test/phase5_flows_test.dart`): dla zalogowanego i autoryzowanego użytkownika (`isAuthorized: true`) przycisk `'Dodaj zdjęcie wzoru / etykiety / swetra'` występuje w `TabSetupView` (`skipOffstage: false`, `findsOneWidget`) i nie występuje w `TabVerifierAssistantView` (`skipOffstage: false`, `findsNothing`); po przejściu na zakładkę `'Weryfikator'` widoczny jest podtytuł `'Pomoc dziewiarska krok po kroku dopasowana do bieżącego wzoru'`, a przycisk zdjęcia nadal nie występuje.
    - Test 3 (istniejący test `unauthorized signed-in user...` w `test/phase5_flows_test.dart:389-520`): przechodzi bez modyfikacji — w `TabSetupView` pozostaje dokładnie jeden `UnauthorizedAccessPanel` (po jednym wystąpieniu `kAdminEmailLower` i każdego z 4 kluczy `access_denied_*`) oraz zero tekstów `'Tryb bez logowania'`.
  </behavior>
  <action>
    Wprowadź wyłącznie poniższe zmiany w czterech plikach (nie dotykaj `firestore.rules`, nie wykonuj `git commit` ani `git push`, nie zostawiaj w `lib/ui/tab_verifier_assistant.dart` komentarzy wspominających usunięte symbole lub etykiety):

    1. `lib/ui/tab_verifier_assistant.dart`:
       - Usuń importy `dart:typed_data` i `package:file_picker/file_picker.dart` (linie 1–3).
       - Z konstruktora i pól `TabVerifierAssistantView` usuń `required this.onApplyAiPatch,` (linia 22), `this.photoPickerOverride,` (linia 24) oraz oba odpowiadające im pola `final` (linie 33–37).
       - Z `_TabVerifierAssistantViewState` usuń pola `_analyzingImage`, `_aiNotice`, `_pendingImageBytes`, `_pendingImageName` (linie 50, 52–54), stałe `_maxPhotoBytes` i `_allowedPhotoExts` oraz całą metodę `_pickAndAnalyzePhoto()` (linie 124–234). W `_sendChat()` usuń przypisanie `_aiNotice = null;` (linia 243).
       - W `_buildAssistant()` zaktualizuj `subtitle:` karty `SectionCard` (linia 555) na `'Pomoc dziewiarska krok po kroku dopasowana do bieżącego wzoru'`, a tekst dla niezalogowanego gościa (linia 576) na `'Zaloguj się kontem Google, aby zadawać pytania dziewiarskie dopasowane do Twojego bieżącego projektu.'`.
       - Usuń cały blok UI zdjęcia z gałęzi autoryzowanego użytkownika (linie 600–644): `OutlinedButton.icon` wyboru zdjęcia, warunkową miniaturę `48×48` z nazwą pliku, warunkowy `Text(_aiNotice!)` oraz zbędny `const SizedBox(height: 12),` tuż przed kontenerem historii czatu.
       - Pozostaw bez zmian `geminiService`, `authService`, `onSignOut`, `UnauthorizedAccessPanel` (linie 590–596), cały czat oraz `_buildVerifier()`.

    2. `lib/ui/tab_setup.dart`:
       - Dodaj importy: `dart:typed_data`, `package:file_picker/file_picker.dart`, `../services/gemini_knitting_service.dart`.
       - Dodaj do `TabSetupView` trzy opcjonalne parametry i pola `final`: `this.geminiService` (`GeminiKnittingService?`), `this.onApplyAiPatch` (`Future<String?> Function(Map<String, dynamic> patch, String summaryPl)?`), `this.photoPickerOverride` (`Future<({Uint8List bytes, String name, String mimeType})?> Function()?`).
       - W `TabSetupView.build` wylicz `final isSignedInWithoutAccess = authState.cloudConfigured && authState.isSignedIn && (authState.isCheckingAccess || !authState.isAuthorized);` i przekaż tę wartość do `_buildPatternIdentityCard` (unikając duplikacji warunku).
       - Wylicz `final canShowPhotoImport = !isSignedInWithoutAccess && (!authState.cloudConfigured || !authState.isSignedIn || (geminiService != null && onApplyAiPatch != null));`. Gdy `canShowPhotoImport` jest `true`, wstaw w `leftColumn` bezpośrednio pod `_buildPatternIdentityCard(...)` (przed `_buildModeAndRaglanStyle(theme)`) nowy widget `_PhotoConfigImportCard(...)` oraz odstęp `const SizedBox(height: 16)`. Gdy `isSignedInWithoutAccess` jest `true`, nie renderuj `_PhotoConfigImportCard` wcale — nigdy nie dodawaj drugiego `UnauthorizedAccessPanel` ani tekstu `'Tryb bez logowania'`.
       - Na dole pliku (w konwencji istniejących `_NumField`, `_IntField`, `_PatternTitleField`) dodaj prywatny stanowy widget `_PhotoConfigImportCard extends StatefulWidget` przyjmujący `authState`, `onRequestSignIn`, `geminiService`, `onApplyAiPatch`, `photoPickerOverride`.
       - W `_PhotoConfigImportCardState`: utrzymuj `final _noteCtrl = TextEditingController();`, `_analyzingImage = false`, `_aiNotice`, `_pendingImageBytes`, `_pendingImageName`. Zwalniaj `_noteCtrl` w `dispose()`. W `didUpdateWidget()` czyść `_noteCtrl.clear()`, `_pendingImageBytes = null`, `_pendingImageName = null` i `_aiNotice = null`, jeśli zmieni się `authState.user?.uid` lub `authState.isAuthorized` (ponadto `TabSetupView` w `StudioShell` ma `ValueKey('setup_${_sessionEpoch}_$_activeProjectId')`, więc zmiana projektu lub sesji automatycznie tworzy nową instancję karty).
       - Przenieś do `_PhotoConfigImportCardState` stałe `WR-06` 1:1 (`_maxPhotoBytes = 10 * 1024 * 1024`, `_allowedPhotoExts = {'jpg', 'jpeg', 'png', 'webp'}`) oraz metodę `_pickAndAnalyzePhoto()` ze wszystkimi zabezpieczeniami `WR-06` i `WR-09` 1:1:
         - blokada współbieżnego wywołania `if (_analyzingImage) return;`,
         - wczesne wyjście, gdy `widget.geminiService == null || widget.onApplyAiPatch == null`, i zapamiętanie `startedUid = widget.authState.user?.uid`,
         - zachowanie ścieżki `photoPickerOverride` oraz ścieżki `FilePicker.pickFile(type: FileType.image, dialogTitle: 'Wybierz zdjęcie wzoru, etykiety włóczki lub swetra')` z walidacją rozszerzenia (`'Nieobsługiwany format pliku (wybierz JPG, PNG lub WEBP).'`), sprawdzeniem `file.lengthSync()` przed `readAsBytes()` (`'Wybrane zdjęcie jest zbyt duże (maks. 10 MB).'`), sprawdzeniem `bytes.length > _maxPhotoBytes` po odczycie oraz mapowaniem `mime` (`image/png`, `image/webp`, domyślnie `image/jpeg`),
         - po każdym `await` sprawdzaj `!mounted || widget.authState.user?.uid != startedUid || !widget.authState.isAuthorized` przed aktualizacją stanu,
         - ustaw `startedAnalyzing = true` i `_analyzingImage = true` przed `extractConfigFromImage(bytes: bytes, mimeType: mime, userNote: _noteCtrl.text.trim())` oraz utrzymuj `_analyzingImage = true` przez cały `await applyPatch(res.patch, res.summaryPl)`, zwalniając wyłącznie w `finally` (gdy `startedAnalyzing && mounted`),
         - przy `res.errorPl != null` ustaw `_aiNotice = res.errorPl`; przy `outcome == null` ustaw dokładnie `_aiNotice = 'Anulowano zastosowanie odczytu ze zdjęcia.'`; przy `outcome != null` ustaw dokładnie `_aiNotice = '${res.summaryPl}\n$outcome'`; w `catch (e)` ustaw `'Nie udało się wczytać zdjęcia: $e'`.
       - Zbuduj kartę w `SectionCard(title: 'Uzupełnij parametry ze zdjęcia', subtitle: 'Wgraj zdjęcie wzoru z książki, etykiety włóczki lub zmierzonego swetra', icon: Icons.add_photo_alternate_outlined)` obsługującą 3 stany:
         1. `!widget.authState.cloudConfigured`: krótki komunikat `'Odczyt parametrów ze zdjęcia wymaga uruchomienia usług sieciowych i logowania.'`.
         2. `widget.authState.cloudConfigured && !widget.authState.isSignedIn`: opis `'Zaloguj się kontem Google, aby automatycznie odczytać próbkę, wymiary lub metraż włóczki ze zdjęcia wzoru albo etykiety.'` oraz (gdy `widget.onRequestSignIn != null`) `OutlinedButton.icon` z `minimumSize: const Size(48, 48)` i unikalną etykietą `'Zaloguj, aby wgrać zdjęcie'`.
         3. Autoryzowany użytkownik z podpiętymi `geminiService` i `onApplyAiPatch`: jednowierszowy `TextField` z `_noteCtrl` i `hintText: 'Opcjonalna wskazówka do zdjęcia (np. rozmiar M)...'` (bez `labelText`, aby nie kolidował z `_fieldByLabel`), `OutlinedButton.icon` z `minimumSize: const Size(48, 48)`, ikoną `Icons.add_photo_alternate_outlined` i etykietą `_analyzingImage ? 'Analizuję zdjęcie...' : 'Dodaj zdjęcie wzoru / etykiety / swetra'`, warunkową miniaturą `48×48` (`ClipRRect` + `Image.memory`) z nazwą pliku oraz warunkowym tekstem statusu `_aiNotice`.

    3. `lib/ui/studio_shell.dart`:
       - W wywołaniu `TabSetupView(...)` (linie 883–904) przekaż `geminiService: _geminiService,` oraz `onApplyAiPatch: _handleApplyAiPatch,`.
       - Z wywołania `TabVerifierAssistantView(...)` (linie 937–947) usuń argument `onApplyAiPatch: _handleApplyAiPatch,`.

    4. `test/phase5_flows_test.dart`:
       - Zaktualizuj test `'async AI photo patch returning null shows cancellation notice without chat success entry'` (linie 772–827), aby renderował bezpośrednio `Scaffold(body: TabSetupView(...))` z `authState: auth.state`, `config: builtInPresets['wife_turquoise_cardigan']!`, `pattern`, `simulateKomin: false`, `hasStartedProgress: false`, `canSyncCloud: true`, `isSavingCloud: false`, pustymi callbackami, `geminiService: gemini`, `onApplyAiPatch` inkrementującym `applyCalls` i zwracającym `null` oraz `photoPickerOverride`; po kliknięciu `'Dodaj zdjęcie wzoru / etykiety / swetra'` potwierdź `gemini.extractCalls == 1`, `applyCalls == 1`, `find.text('Anulowano zastosowanie odczytu ze zdjęcia.')` (`findsOneWidget`) oraz `find.textContaining('Próbka 24 o.')` (`findsNothing`).
       - W tej samej grupie `D-06` dodaj test integracyjny na `StudioShell` (`_wrapStudio`) dla zalogowanego, autoryzowanego użytkownika potwierdzający, że `'Dodaj zdjęcie wzoru / etykiety / swetra'` jest w `TabSetupView` (`skipOffstage: false`, `findsOneWidget`) i nie ma go w `TabVerifierAssistantView` (`skipOffstage: false`, `findsNothing`), a po przejściu na `'Weryfikator'` widoczny jest podtytuł `'Pomoc dziewiarska krok po kroku dopasowana do bieżącego wzoru'` bez przycisku zdjęcia.
  </action>
  <verify>
    <automated>/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test</automated>
  </verify>
  <done>
    Import parametrów ze zdjęcia działa wyłącznie w `TabSetupView` z zachowaniem wszystkich zabezpieczeń `WR-06` i `WR-09`, jest ukryty dla `isSignedInWithoutAccess`, zniknął z `TabVerifierAssistantView`, `StudioShell` przekazuje zależności do właściwej zakładki, `/opt/flutter/bin/flutter analyze` zwraca `0` problemów, a `/opt/flutter/bin/flutter test` kończy się komunikatem `All tests passed!`.
  </done>
</task>

<task type="auto">
  <name>Task 2: Zbuduj produkcyjny web bundle i wdróż wyłącznie Firebase Hosting</name>
  <files>build/web/firebase-config.json</files>
  <action>
    Po przejściu Task 1 uruchom w katalogu głównym repozytorium sekwencję buildu i wdrożenia (NIE przekazuj flag `--dart-define`, NIE modyfikuj i NIE wdrażaj `firestore.rules`, NIE wypisuj/loguj/echo wartości `$FIREBASE_TOKEN`, NIE wykonuj `git commit` ani `git push`):

    1. Wykonaj build produkcyjny: `/opt/flutter/bin/flutter build web --release`.
    2. Sprawdź, że `build/web/firebase-config.json` zawiera `pracownia-raglanu-db`.
    3. Wdróż wyłącznie Hosting na projekt `pracownia-raglanu-4827` poleceniem `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` (CLI używa poświadczeń już wyeksportowanych w środowisku).
    4. Potwierdź, że `https://pracownia-raglanu-4827.web.app` odpowiada kodem `HTTP 200`, oraz że `git diff -- firestore.rules` jest pusty.
  </action>
  <verify>
    <automated>/opt/flutter/bin/flutter build web --release && grep -q "pracownia-raglanu-db" build/web/firebase-config.json && npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive && test "$(curl -sS -o /dev/null -w '%{http_code}' https://pracownia-raglanu-4827.web.app)" = "200" && test -z "$(git diff -- firestore.rules)"</automated>
  </verify>
  <done>
    Build `build/web` powiódł się bez `--dart-define`, `build/web/firebase-config.json` zawiera `pracownia-raglanu-db`, Hosting został wdrożony wyłącznie z `--only hosting`, live URL `https://pracownia-raglanu-4827.web.app` zwraca `HTTP 200`, a `git diff -- firestore.rules` jest pusty.
  </done>
</task>

</tasks>

<threat_model>
## Trust Boundaries

| Boundary | Description |
|----------|-------------|
| Local File Picker → Gemini Multimodal API | Niezaufany plik obrazu wybrany przez użytkownika jest walidowany lokalnie przed odczytem do pamięci i wysłaniem do modelu Gemini. |
| Auth State → UI / Cloud AI Calls | Przesyłanie zdjęcia i wywołania `extractConfigFromImage` są dostępne wyłącznie dla zalogowanego, autoryzowanego użytkownika; zmiana `uid` lub utrata autoryzacji blokuje zastosowanie opóźnionego wyniku. |
| Build Pipeline → Firebase Hosting | Publikowany jest wyłącznie artefakt `build/web` bez dotykania `firestore.rules` i bez ujawniania zmiennej środowiskowej tokena. |

## STRIDE Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation Plan |
|-----------|----------|-----------|----------|-------------|-----------------|
| T-261226-akg-01 | Denial of Service / Tampering | `_PhotoConfigImportCard._pickAndAnalyzePhoto` (`lib/ui/tab_setup.dart`) | medium | mitigate | Zachowanie 1:1 zabezpieczeń `WR-06` (lista rozszerzeń `jpg/jpeg/png/webp`, sprawdzenie `file.lengthSync() > 10 MB` przed `readAsBytes()`, powtórna weryfikacja `bytes.length > 10 MB` po odczycie) oraz `WR-09` (blokada `_analyzingImage` aż do zakończenia `await onApplyAiPatch`, zwalniana w `finally`). |
| T-261226-akg-02 | Information Disclosure / Spoofing | `_PhotoConfigImportCard` (`lib/ui/tab_setup.dart`) | medium | mitigate | Ukrycie karty dla `isSignedInWithoutAccess`, wyczyszczenie `_noteCtrl`/`_pendingImageBytes`/`_aiNotice` w `didUpdateWidget` przy zmianie `uid`/`isAuthorized` oraz sprawdzenie `startedUid` i `isAuthorized` po każdym `await`, aby nie pokazać ani nie zastosować wyniku dla niewłaściwego konta. |
| T-261226-akg-03 | Information Disclosure | Task 2 deploy command | high | mitigate | Polecenie deploy nigdy nie wypisuje, nie loguje ani nie echo-uje wartości tokena środowiskowego; używa wyłącznie `--only hosting --non-interactive` przy nietkniętym `firestore.rules`. |
| T-261226-akg-SC | Tampering | npm/pip/cargo installs | high | accept | Plan nie dodaje żadnych nowych zależności npm/pub/pip/cargo; `npx -y firebase-tools@latest deploy --only hosting` jest już używanym poleceniem wdrożeniowym projektu z `.planning/STATE.md` i jest jawnie zlecone w ograniczeniach zadania. |
</threat_model>

<verification>
Po wykonaniu obu tasków potwierdź z katalogu głównego repozytorium:
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "Dodaj zdjęcie wzoru / etykiety / swetra"` → `[HEAD=0 EXPECT==1]`
- `grep -v '^//' lib/ui/tab_verifier_assistant.dart | grep -c "Dodaj zdjęcie wzoru / etykiety / swetra"` → `[HEAD=1 EXPECT==0]`
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "onApplyAiPatch"` → `[HEAD=0 EXPECT>=2]`
- `grep -v '^//' lib/ui/tab_verifier_assistant.dart | grep -c "onApplyAiPatch"` → `[HEAD=3 EXPECT==0]`
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "file_picker"` → `[HEAD=0 EXPECT==1]`
- `grep -v '^//' lib/ui/tab_verifier_assistant.dart | grep -c "file_picker"` → `[HEAD=1 EXPECT==0]`
- `grep -v '^//' lib/ui/tab_setup.dart | grep -c "UnauthorizedAccessPanel"` → `[HEAD=1 EXPECT==1]`
- `grep -v '^//' lib/ui/studio_shell.dart | grep -c "onApplyAiPatch"` → `[HEAD=1 EXPECT==1]`
- `grep -c "pracownia-raglanu-db" build/web/firebase-config.json` → `[HEAD=2 EXPECT>=1]` (w `web/firebase-config.json` na HEAD są `2` wystąpienia)
- `test -z "$(git diff -- firestore.rules)"` → exit `0`
- `git status -s` → zmodyfikowane wyłącznie `lib/ui/tab_setup.dart`, `lib/ui/tab_verifier_assistant.dart`, `lib/ui/studio_shell.dart` i `test/phase5_flows_test.dart` (bez `git commit` i `git push`).
</verification>

<success_criteria>
- Karta `Uzupełnij parametry ze zdjęcia` znajduje się w `TabSetupView` bezpośrednio pod kartą nazwy/zarządzania wzorem, jest ukryta dla `isSignedInWithoutAccess` i zachowuje 1:1 zabezpieczenia `WR-06` oraz `WR-09`.
- `TabVerifierAssistantView` nie zawiera już żadnego kodu, importu ani UI importu parametrów ze zdjęcia i wyświetla zaktualizowany podtytuł oraz komunikat dla gościa.
- `StudioShell` przekazuje `geminiService` i `onApplyAiPatch` do `TabSetupView` i nie przekazuje `onApplyAiPatch` do `TabVerifierAssistantView`.
- `/opt/flutter/bin/flutter analyze` zwraca `0` problemów, a `/opt/flutter/bin/flutter test` zwraca `All tests passed!`.
- Build produkcyjny `build/web` bez `--dart-define` zawiera `pracownia-raglanu-db`, Hosting został wdrożony przez `--only hosting`, `https://pracownia-raglanu-4827.web.app` odpowiada `HTTP 200`, `git diff -- firestore.rules` jest pusty, a zmiany nie zostały zacommitowane ani wypchnięte.
</success_criteria>

<output>
Utwórz `.planning/quick/261226-akg-przenies-odczyt-parametrow-ze-zdjecia-z-/261226-akg-SUMMARY.md` po zakończeniu (bez `git commit` i bez `git push`).
</output>
