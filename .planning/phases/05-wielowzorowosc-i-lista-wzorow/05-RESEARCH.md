# Faza 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie — Research

**Researched:** 2026-12-25
**Domain:** Flutter Web / PWA (`material_ui`, `shared_preferences`), Cloud Firestore (`pracownia-raglanu-db`), Google Auth allowlist (`allowed_users`), zarządzanie wieloma wzorami i UX ochrony postępu
**Confidence:** HIGH

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- **D-01 [Potwierdzone z prototypu `05-01`]:** Zapis i odczyt wzorów w `knitting_projects` oraz ekran **Lista wzorów** pozostają chronione białą listą `allowed_users/{emailLower}` (tak samo jak Asystent AI Gemini). Istniejące reguły `firestore.rules` (audyt **5/5**, 81/81 testów emulatora) pozostają bez zmian. — **Reversibility:** costly — otwarcie zapisu dla dowolnego konta Google wymagałoby zmiany reguł bezpieczeństwa, aktualizacji testów emulatora i ponownego audytu `firestore.rules`.
- **D-02 [Potwierdzone + doprecyzowane]:** Zalogowany użytkownik Google spoza `allowed_users` nie może jedynie zapisać ani odczytać nic z bazy — nadal może w pełni korzystać z kalkulatora, podglądu 3D/2D, instrukcji i weryfikatora w pamięci RAM (oraz wrócić do aktualnego wzoru).
- **D-03 [Delta]:** Dla zalogowanego użytkownika spoza `allowed_users` widok braku dostępu (ekran **Lista wzorów**, status w zakładce **Projekt** oraz Asystent AI — zamiast mylącego napisu „Tryb bez logowania…”) wyświetla jasną informację o braku dostępu do bazy, kontaktowy adres e-mail administratora `bartosz.jankiewicz@gmail.com` (z możliwością kontaktu mailowego, np. klikalny `mailto:bartosz.jankiewicz@gmail.com`) oraz przycisk **„Wyloguj”** (obok powrotu do aktualnego wzoru i ponownego sprawdzenia uprawnień).
- **D-04 [Delta]:** Usunąć sekcję **„Gotowe projekty startowe”** (3 kafelki presetów) z zakładki **Projekt** (`lib/ui/tab_setup.dart`). Jedynym wzorem startowym zapisywanym początkowo w bazie na nowym/pustym koncie jest **obecny wzór Małgosi** (kardigan turkus + moher wg beżowego swetra, od którego zaczął się projekt).
- **D-05 [Delta]:** Pełny auto-save bez żadnego przycisku „Zapisz” — u zalogowanego uprawnionego użytkownika wszystkie zmiany parametrów, nazwy i postępu rzędów zapisują się wyłącznie automatycznie w tle (debounce `800 ms` dla parametrów/nazwy, `350 ms` dla rzędów + natychmiastowy `flush` przed przejściem na listę, przełączeniem lub utworzeniem wzoru). Usunąć wszelkie ręczne przyciski zapisu, w tym baner *„Zapisz bieżący wzór w bazie”* z `lib/ui/patterns_list_view.dart`.
- **D-06 [Delta]:** Gdy wzór jest już **rozpoczęty** (`completedRowsCount > 0`), zmiana dowolnego parametru konstrukcyjnego wpływającego na przeliczenie rzędów (wymiary, próbka, typ wyrobu, ścieg, styl linii raglanu, zastosowanie odczytu z Asystenta AI `onApplyAiPatch` — z wyłączeniem samej zmiany nazwy `titlePl` i notatek `notes`) wywołuje dialog z pytaniem do użytkowniczki:
  1. **Wygeneruj nowy wzór (kopię) i nałóż zmianę na kopii** (bieżący wzór zachowuje swoje parametry i postęp, a aplikacja tworzy klon z postępem `0` i nałożoną zmianą oraz przełącza na niego),
  2. **Zastosuj zmianę w bieżącym wzorze i wyzeruj postęp rzędów**,
  3. **Anuluj** (cofnij zmianę parametru).
  Dla wzoru nierozpoczętego (`completedRowsCount == 0`) zmiany stosują się od razu bez dialogu.
- **D-07 [Delta]:** W trybie bez logowania żadne dane nie zapisują się do Firebase ani do `SharedPreferences`. Gdy użytkowniczka w trybie gościa zmieniła parametry lub nazwę wzoru w pamięci (`_hasUnsavedGuestEdits == true`) i loguje się na uprawnione konto mające już zapisane wzory w bazie, aplikacja pokazuje dialog wyboru: **„Zapisz bieżący szkic jako nowy wzór”** vs **„Odrzuć szkic i otwórz ostatni wzór z konta”** (dla pustego konta bez zapisanych wzorów zapisuje bieżący wzór automatycznie).
- **D-08 [Delta]:** Kliknięcie **„Wyloguj”** resetuje ekran w pamięci RAM do domyślnego wzoru startowego z `0` odhaczonych rzędów (ochrona prywatności na wspólnym urządzeniu) oraz czyści stan listy wzorów w pamięci.
- **D-09 [Delta]:** Okno **„+ Nowy wzór”** (bez dawnych gotowych projektów startowych) zawiera wyłącznie pole **Nazwa wzoru** (`1..120` znaków) oraz wybór typu wyrobu (**Kardigan** / **Sweter w okrążeniach** / **Czapka**) z neutralnymi parametrami domyślnymi albo opcję **„Kopia bieżącego wzoru”** (z postępem `0%`).
- **D-10 [Delta]:** Akcja **„Duplikuj”** na karcie wzoru na **Liście wzorów** otwiera od razu dialog nazwy kopii (domyślnie `<nazwa> (kopia)`), tworzy nowy wzór z wyzerowanym postępem rzędów (`0%`) i **natychmiast otwiera** utworzoną kopię.
- **D-11 [Delta]:** Inteligentne otwieranie wzoru (po kliknięciu **„Otwórz”** na **Liście wzorów** oraz przy automatycznym otwarciu ostatniego wzoru na starcie po zalogowaniu):
  - jeśli wzór został już **rozpoczęty** (`completedRowsCount > 0`) — otwiera zakładkę **„Instrukcja”**, ustawia właściwą sekcję (korpus lub rękawy) i **automatycznie przenosi/przewija widok do pierwszego nieukończonego rzędu**;
  - jeśli wzór **nie został rozpoczęty** (`completedRowsCount == 0`) — otwiera zakładkę **„Projekt”**.
- **D-12 [Potwierdzone z prototypu `05-01`]:** Ekran **Lista wzorów** wyświetla prostą listę posortowaną malejąco po dacie ostatniej zmiany (`updatedAt ?? createdAt`), bez paska wyszukiwania i filtrów, z kartami pokazującymi nazwę, typ wyrobu i próbkę, datę utworzenia, postęp (liczba skończonych rzędów z łącznej liczby rzędów), datę ostatniej zmiany oraz akcje (`Otwórz`, `Zmień nazwę`, `Duplikuj`, `Usuń`). Po usunięciu ostatniego wzoru z konta lista pokazuje pusty stan z przyciskiem **„+ Utwórz pierwszy wzór”**.

### the agent's Discretion
- Dobór neutralnych wartości domyślnych wymiarów/próbki dla pustego **Swetra w okrążeniach** i **Czapki** w oknie **„+ Nowy wzór”**.
- Techniczny mechanizm przewijania listy rzędów (`ScrollController`, `Scrollable.ensureVisible`, indeksowany offset itp.) w `TabStepsView` do pierwszego nieukończonego rzędu oraz obsługa przypadku, gdy wszystkie rzędy są ukończone.
- Dokładne brzmienie etykiet przycisków i pomocniczych tekstów w nowych dialogach potwierdzenia (w spójnym stylu pracowni dziewiarskiej po polsku, bez technicznego żargonu chmurowego).
- Ewentualne dostosowanie tytułu wzoru startowego Małgosi wyłącznie w danych `builtInPresets` jeśli będzie potrzebne — z zachowaniem parametrów obecnego kardiganu, od którego zaczął się projekt.

### Deferred Ideas (OUT OF SCOPE)
- **Historia zmian wzoru i cofanie zmian:** pełna historia zmian parametrów/postępu z możliwością wycofania zmian i poruszania się po historii — zgłoszone przez użytkownika jako osobna faza projektu (poza zakresem Fazy 5).
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| PAT-01 | Możliwość tworzenia wielu niezależnych wzorów z własną nazwą (`1..120` znaków) oraz pełnym zestawem parametrów zapisywanych w bazie Firebase (`knitting_projects` z istniejącymi regułami `firestore.rules`). | Prototyp ma `CloudProjectsService.generatePatternId()`, `saveProject()`, walidację `1..120` w `showCreatePatternDialog`/`showRenamePatternDialog` oraz reguły bez zmian (D-01). Delta: uproszczone okno `+ Nowy wzór` (D-09) i neutralne domyślne konfiguracje dla `cardigan`/`pullover`/`hat`, serializacja równoległych wywołań `saveProject()`. |
| PAT-02 | Na starcie aplikacji po zalogowaniu automatycznie otwiera się ostatnio otwarty wzór użytkownika (zapamiętany per UID lub najnowszy z bazy); pierwszy start na pustym koncie zapisuje wzór startowy w bazie. | Prototyp ma `pracownia_last_project_<uid>` i `_bootstrapUserPatterns()`. Delta: `await` na `SharedPreferences` przed odczytem `lastId`, sprawdzanie `listProjects()` przed auto-zapisem szkicu gościa (D-07), zapisywanie wyłącznie wzoru Małgosi na pustym koncie (D-04) oraz inteligentny wybór zakładki/sekcji/rzędu (D-11). |
| PAT-03 | Ekran **Lista wzorów** wyświetla dla każdego wzoru: nazwę, datę utworzenia, postęp (liczba skończonych rzędów z łącznej liczby rzędów) oraz datę ostatniej zmiany (zmiana parametrów lub ostatni ukończony rząd). | Zrealizowane w `lib/ui/patterns_list_view.dart` (`_PatternListCard`) i `SavedCloudProject` (`cloud_projects_service.dart`), posortowane malejąco po `updatedAt ?? createdAt` (D-12). |
| PAT-04 | Automatyczny zapis (debounce `800 ms` dla parametrów/nazwy, `350 ms` dla rzędów) oraz akcje na liście: Otwórz, Zmień nazwę, Duplikuj, Usuń i Wróć do aktualnego wzoru. | Prototyp ma timery `800 ms` / `350 ms` i `_flushCloudSave()`. Delta: usunięcie banera ręcznego zapisu i `_saveCurrentDraftToCloud()` (D-05), serializacja równoległego zapisu i anulowanie timera przed usunięciem aktywnego wzoru, dialog nazwy + natychmiastowe otwarcie przy `Duplikuj` (D-10), dialog ochrony postępu (D-06), inteligentne `Otwórz` (D-11). |
| PAT-05 | Dostęp do listy wzorów i zapisów w bazie wymaga zalogowania przez Google (i obecności na liście uprawnionych). | `firestore.rules` bez zmian (D-01), `AuthAllowlistService` i `CloudProjectsService.canSync` chronią CRUD. Delta: spójny widok braku dostępu z `bartosz.jankiewicz@gmail.com` (`mailto:` + kopiowanie) i przyciskiem `Wyloguj` w `PatternsListView`, `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView` (D-03). |
| PAT-06 | Bez logowania użytkowniczka może swobodnie tworzyć, nazywać i przeliczać wzór oraz korzystać z podglądu 3D/2D, instrukcji i weryfikatora w pamięci — nic nie zapisuje się do bazy ani do `SharedPreferences`. | Potwierdzone w `studio_shell.dart` (`_rememberLastProjectForUser` wywoływane wyłącznie przy zalogowanym UID). Delta: zachowanie czystego stanu gościa bez zapisu do `SharedPreferences`, dialog wyboru po zalogowaniu `gość → zalogowany` przy `_hasUnsavedGuestEdits == true` (D-07) oraz reset RAM po `Wyloguj` (D-08). |
</phase_requirements>

## Summary

Faza 5 posiada już działający prototyp w commicie `8ec1912` (wdrożony na `https://pracownia-raglanu-4827.web.app`), który dostarcza warstwę usług Firebase (`CloudProjectsService`, `AuthAllowlistService`, nienaruszone `firestore.rules` ocenione na 5/5), podstawowy ekran **Lista wzorów**, debounced auto-save i czysty tryb gościa. Bazowy stan kodu jest zdrowy: `/opt/flutter/bin/flutter analyze` zwraca `No issues found!`, a `/opt/flutter/bin/flutter test` przechodzi `14/14` (10 testów silnika + 4 testy widgetowe/daty).

Analiza delty względem `05-CONTEXT.md` (`D-01..D-12`) ujawniła **8 konkretnych luk/błędów w prototypie**, które plan musi zaadresować: (1) brak rozróżnienia „niezalogowany” vs „zalogowany spoza `allowed_users`” w `TabSetupView`, **`TabStepsView`** (linia 272!) oraz brak `kAdminEmailLower` (`mailto:`) i przycisku `Wyloguj` w widokach braku dostępu (`D-03`); (2) pozostałości 3 gotowych presetów w `TabSetupView` i oknie `+ Nowy wzór` (`D-04`, `D-09`); (3) baner ręcznego zapisu w `PatternsListView` i martwy `_saveCurrentDraftToCloud()` (`D-05`); (4) całkowity brak ochrony postępu `D-06` (w tym brak `hasStructuralDifferenceFrom` w `RaglanConfig`, ryzyko spamowania dialogiem z `_NumField`/`_IntField` podczas wpisywania cyfr i przedwczesnego komunikatu sukcesu w `TabVerifierAssistantView`); (5) błędna kolejność w `_bootstrapUserPatterns` — ślepe nadpisanie szkicem gościa zamiast sprawdzenia listy i dialogu `D-07`, oraz nieoczekiwanie na `_initPrefs()`; (6) brak resetu stanu RAM i historii czatu AI po `Wyloguj` (`D-08`); (7) `Duplikuj` nie otwiera dialogu nazwy ani nowej kopii (`D-10`); (8) brak automatycznego przełączenia na `Instrukcja`, wyboru sekcji i przewinięcia leniwego `SliverList.builder` do pierwszego nieukończonego rzędu (`D-11`). Ponadto znaleziono dwa race conditions w `StudioShell`/`CloudProjectsService` (równoległe `saveProject` powodujące konflikt `createdAt` w regułach Firestore oraz wskrzeszenie usuwanego wzoru przez aktywny timer) i brak opcjonalnego DI w `StudioShell`, co obecnie blokuje testy widgetowe stanów zalogowanych.

**Primary recommendation:** Zachować `firestore.rules` i `builtInPresets` bez zmian, dodać minimalne `url_launcher: ^6.3.3` (zweryfikowane na pub.dev: `flutter.dev`, `is:wasm-ready`) z fallbackiem `SelectableText` + `Clipboard`, wprowadzić helper `hasStructuralDifferenceFrom` + neutralne fabryki dla `D-09`, hybrydowe przewijanie `ScrollController` + `GlobalKey` w `TabStepsView` dla `D-11`, centralny `_handleSignOut()`, serializację zapisów w chmurze oraz opcjonalne DI w `StudioShell` do pełnego przetestowania `D-01..D-12` bez live Firebase.

## Architectural Responsibility Map

| Capability | Primary Tier | Secondary Tier | Rationale |
|------------|-------------|----------------|-----------|
| Model `RaglanConfig`, porównanie strukturalne `hasStructuralDifferenceFrom`, neutralne konfiguracje `D-09` i wzór Małgosi (`builtInPresets`) | Client Domain (`lib/engine/`) | — | Czysty, deterministyczny Dart testowalny bez Flutter UI i Firebase; `RaglanEngine` pozostaje jedynym źródłem prawdy dla obliczeń i niezmienników. |
| Stan sesji Google + weryfikacja `allowed_users/{emailLower}` | Client Service (`lib/services/auth_allowlist_service.dart`) | Firestore Rules (`firestore.rules`) | `AuthAllowlistService` dostarcza `AuthSessionState`, a `firestore.rules` egzekwują dostęp po stronie serwera (D-01). |
| CRUD wzorów w `knitting_projects/{uid}_{safeId}`, sortowanie `updatedAt ?? createdAt`, liczniki postępu | Client Service (`lib/services/cloud_projects_service.dart`) | Firestore (`pracownia-raglanu-db`) | Izolacja per `ownerId`, walidacja limitów rozmiarów i bezpieczne mapowanie błędów przed zapisem do Firestore. |
| Orkiestracja wielowzorowości (`_bootstrapUserPatterns`, debounced auto-save + serializacja, D-06, D-07, D-08, D-10, D-11) | Browser / Client UI Shell (`lib/ui/studio_shell.dart`) | `SharedPreferences` (klucz `pracownia_last_project_<uid>` wyłącznie po zalogowaniu) | `StudioShell` spina `AuthAllowlistService`, `CloudProjectsService`, `GeminiKnittingService` i wszystkie 4 zakładki + `PatternsListView`. |
| Ekran **Lista wzorów** i dialogi (`+ Nowy wzór`, `Zmień nazwę`, `Duplikuj`, `Usuń`) | Browser / Client UI (`lib/ui/patterns_list_view.dart`) | `StudioShell` (akcje async) | Czysto prezentacyjne i formularzowe komponenty otrzymujące stan i callbacki ze `StudioShell`. |
| Widok braku dostępu (`bartosz.jankiewicz@gmail.com`, `mailto:`, kopiowanie, `Wyloguj`) | Browser / Client UI (`lib/ui/access_denied_panel.dart` lub helper w `account_dialogs.dart`) | `url_launcher` + `Clipboard` | Jeden współdzielony komponent eliminuje rozjazd komunikatów między `PatternsListView`, `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView` (`D-03`). |
| Automatyczne przełączenie sekcji i przewinięcie do pierwszego nieukończonego rzędu (`D-11`) | Browser / Client UI (`lib/ui/tab_steps.dart`) | `StudioShell` (wyzwalacz `openFocusToken`) | Logika layoutu `SliverList.builder` i `ScrollController` należy wyłącznie do `TabStepsView`; `StudioShell` przekazuje tylko jednorazowe żądanie skupienia. |

## Inwentaryzacja prototypu vs delta (`PAT-01..PAT-06` i `D-01..D-12`)

### Pokrycie wymagań `PAT-01..PAT-06`

| Wymaganie | Stan w prototypie (`8ec1912`) | Delta do wdrożenia w Fazie 5 |
|-----------|-------------------------------|------------------------------|
| **PAT-01** | `CloudProjectsService.generatePatternId()`, `saveProject()`, walidacja `1..120` znaków, `firestore.rules` (5/5). `[VERIFIED: lib/services/cloud_projects_service.dart:57-64,99-103,181-241]` | Usunąć presety z okna `+ Nowy wzór`, zostawić `Nazwa wzoru` + typ (`Kardigan`/`Sweter w okrążeniach`/`Czapka`) z neutralnymi domyślnymi lub `Kopia bieżącego wzoru` (`D-09`). Serializować równoległe `saveProject()`. |
| **PAT-02** | `pracownia_last_project_<uid>` w `SharedPreferences`, `_bootstrapUserPatterns()` ładuje ostatni wzór lub zapisuje wzór startowy. `[VERIFIED: lib/ui/studio_shell.dart:86-90,118-163]` | `await` na `SharedPreferences` przed odczytem `lastId`; sprawdzenie `listProjects()` przed obsługą szkicu gościa (`D-07`); na pustym koncie zapisuje wyłącznie wzór Małgosi (lub szkic gościa); inteligentne otwarcie zakładki/rzędu (`D-11`). |
| **PAT-03** | `_PatternListCard` wyświetla nazwę, typ/próbkę, datę utworzenia, postęp (`completedRowsCount` z `totalRowsCount`), datę ostatniej zmiany; sortowanie malejące po `updatedAt ?? createdAt`. `[VERIFIED: lib/ui/patterns_list_view.dart:648-805; lib/services/cloud_projects_service.dart:173-177]` | Bez zmian merytorycznych (ew. drobna korekta kosmetyczna `Icons.add` + `'+ Nowy wzór'` tylko jeśli bez łamania testów — zalecenie: zachować etykietę `'+ Nowy wzór'` i `'+ Utwórz pierwszy wzór'`). |
| **PAT-04** | Auto-save `800 ms` / `350 ms`, `_flushCloudSave()`, akcje `Otwórz`, `Zmień nazwę`, `Duplikuj`, `Usuń`, `Wróć do aktualnego wzoru`. `[VERIFIED: lib/ui/studio_shell.dart:216-263,285,313,322,330,333-495]` | Usunąć baner ręcznego zapisu i `_saveCurrentDraftToCloud()` (`D-05`); dialog ochrony postępu (`D-06`); dialog nazwy + natychmiastowe otwarcie przy `Duplikuj` (`D-10`); inteligentne `Otwórz` (`D-11`); anulować timer przy usuwaniu aktywnego wzoru. |
| **PAT-05** | `firestore.rules` wymusza `isAuthorized()` (`allowed_users/{emailLower}` lub admin). `[VERIFIED: firestore.rules:124-134,225-253]` | Uzupełnić widok braku dostępu we wszystkich 4 miejscach (`PatternsListView`, `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView`) o `bartosz.jankiewicz@gmail.com` (`mailto:` + kopiowanie) i `Wyloguj` (`D-03`). Zero zmian w `firestore.rules` (`D-01`). |
| **PAT-06** | Niezalogowany użytkownik działa w RAM; brak zapisu do Firebase i `SharedPreferences`. `[VERIFIED: lib/ui/studio_shell.dart:88-90,216-225,247-249]` | Zachować 100% izolacji w RAM w trybie gościa; dodać dialog wyboru `gość → zalogowany` (`D-07`) oraz reset RAM + czyszczenie stanu czatu AI przy `Wyloguj` (`D-08`). |

### Pokrycie decyzji `D-01..D-12` (stan obecny vs dokładna delta)

| Decyzja | Status w `8ec1912` | Pliki dotknięte | Dokładna zmiana (delta) |
|---------|--------------------|-----------------|-------------------------|
| **D-01** | Gotowe (bez zmian) | `firestore.rules` (nie dotykać!) | Brak zmian kodu ani reguł. Nie uruchamiać `firebase deploy --only firestore:rules`. |
| **D-02** | Gotowe (wzmocnić tekst) | `patterns_list_view.dart`, `tab_setup.dart`, `tab_steps.dart`, `tab_verifier_assistant.dart` | Wyraźnie komunikować, że brak dostępu dotyczy tylko zapisu/odczytu z bazy i Asystenta AI — kalkulator, 3D/2D, instrukcja i weryfikator działają w pamięci RAM. |
| **D-03** | **Delta (luka)** | `patterns_list_view.dart:388-441`, `tab_setup.dart:125-199`, `tab_steps.dart:252-282`, `tab_verifier_assistant.dart:536-551`, `studio_shell.dart`, `pubspec.yaml`, nowy wspólny widget | W stanie `auth.isSignedIn && !auth.isAuthorized`: obsłużyć `isCheckingAccess` (spinner zamiast błędu), pokazać komunikat o braku dostępu do bazy, `bartosz.jankiewicz@gmail.com` (`mailto:` przez `url_launcher` + `SelectableText` + kopiowanie), przycisk **„Wyloguj”**, `Sprawdź ponownie` oraz (w liście) `Wróć do aktualnego wzoru`. Usunąć mylące „Tryb bez logowania…” dla zalogowanych spoza listy w `tab_setup.dart:132` i `tab_steps.dart:272`. |
| **D-04** | **Delta (luka)** | `tab_setup.dart:7-31,79,201-288`, `studio_shell.dart:41,289-305,532,539` | Usunąć `_buildPresets`, `_PresetMeta`, `_presetMetas` z `tab_setup.dart` oraz `_selectPreset` (i nieużywane `activePresetId`/`onSelectPreset`). Zostawić `builtInPresets` w `lib/engine/raglan_engine.dart` (używane przez testy silnika!), a jako jedyny wzór startowy aplikacji i pustego konta używać `builtInPresets['wife_turquoise_cardigan']!`. |
| **D-05** | **Delta (luka)** | `patterns_list_view.dart:290-291,299,309-310,318,519-561`, `studio_shell.dart:497-505,617-618,626`, `tab_setup.dart:129-131` | Usunąć baner *„Masz niezapisany bieżący wzór…”* z przyciskiem *„Zapisz bieżący wzór w bazie”*, usunąć `_saveCurrentDraftToCloud()` i zaktualizować opis w `tab_setup.dart:131` (usunąć wzmiankę o „ręcznym kliknięciu «Lista wzorów»”). Dodać serializację zapisu w `_flushCloudSave()`. |
| **D-06** | **Delta (brak)** | `raglan_models.dart`, `studio_shell.dart:265-287,540-541,554-555,582-588`, `tab_setup.dart:1197-1318`, `tab_verifier_assistant.dart:29,56-63,148-166` | Dodać `RaglanConfig.hasStructuralDifferenceFrom(other)`. Przekształcić `_recompute` w async guard chroniący `completedRowsCount > 0` dialogiem 3-opcyjnym (kopia + zmiana / zmiana + zerowanie postępu / anuluj). Przenieść zatwierdzanie `_NumField`/`_IntField` na blur/submit (i reset tekstu po `Anuluj`), poprawić `onApplyAiPatch` aby nie drukował sukcesu przed decyzją, oraz resetować `_actualSections` po zmianie `activeProjectId` (nie tylko `config.id`). |
| **D-07** | **Delta (błąd prototypu)** | `studio_shell.dart:75-84,118-163` | W `_bootstrapUserPatterns`: najpierw `await` na `SharedPreferences`, potem `list = await _cloudService.listProjects()`. Jeśli `list.isEmpty` → automatycznie zapisz bieżący `_config` (wzór Małgosi albo szkic gościa). Jeśli `list.isNotEmpty && _hasUnsavedGuestEdits` → dialog wyboru: **„Zapisz bieżący szkic jako nowy wzór”** vs **„Odrzuć szkic i otwórz ostatni wzór z konta”**. |
| **D-08** | **Delta (luka)** | `studio_shell.dart:95-106,742`, `tab_verifier_assistant.dart` | Centralna metoda `_handleSignOut()` (najpierw ewentualny `flush`, jeśli `canSync && timer active`, potem `signOut()`). Reset w RAM do `wife_turquoise_cardigan` z `0` odhaczonych rzędów, `_activeNotes = ''`, `_simulateKomin = false`, `_tabIndex = 0`, `_showingPatternsList = false`, `_vizActiveRow = 0`, `_verifyRowNumber = 27`, `_hasUnsavedGuestEdits = false`, `_cloudProjects = const []`, nowy `_activeProjectId`, oraz wyczyszczenie `_chatHistory`/`_pendingImageBytes`/`_actualSections` w asystencie (np. poprzez `Key` sesji lub sygnał resetu). Wykonać reset również gdy `_lastSeenUid != null && !auth.isSignedIn` (utrata sesji). |
| **D-09** | **Delta (luka)** | `patterns_list_view.dart:14-174`, `studio_shell.dart:344-390`, `raglan_models.dart` (lub `raglan_engine.dart`) | Przebudować `_CreatePatternDialog`: usunąć etykiety presetów (`'Kardigan (turkus)'`, `'Sweter warkoczowy'`, `'Czapka raglanowa'`). Zostawić wyłącznie pole **Nazwa wzoru** (`1..120` znaków) oraz wybór typu wyrobu (**Kardigan**, **Sweter w okrążeniach**, **Czapka**) z neutralnymi domyślnymi parametrami albo opcję **Kopia bieżącego wzoru** (postęp `0%`). Zaktualizować asercję testu w `test/widget_test.dart:128`. |
| **D-10** | **Delta (luka)** | `studio_shell.dart:430-457`, `patterns_list_view.dart:176-255` | W `_duplicateCloudPattern`: najpierw otworzyć dialog nazwy kopii (domyślnie `<base> (kopia)` bezpiecznie przycięte do `120` znaków), zapisać kopię z postępem `0%` (zachowując `notes`, resetując `unIncreasedNeckRows: 0`), odświeżyć listę i **natychmiast otworzyć** nową kopię (zamykając listę wzorów i przechodząc na zakładkę `Projekt`, zgodnie z D-11). |
| **D-11** | **Delta (brak)** | `studio_shell.dart:137-146,392-402`, `tab_steps.dart:6-337` | Dodać helper wyboru docelowej zakładki (`completedRowsCount > 0 ? 2 : 0`) dla `_openCloudPattern`, `_bootstrapUserPatterns` oraz D-07 („Odrzuć szkic…”). W `TabStepsView` dodać `openFocusToken` + `ScrollController` + `GlobalKey` per wiersz: reset filtrów (`_phaseFilter = 'all'`, `_hideDone = false`), wybór sekcji (`body` jeśli ma nieukończony rząd, else `sleeves` jeśli ma nieukończony rząd, else `body` z komunikatem o ukończeniu całości) oraz płynne przewinięcie do pierwszego nieukończonego rzędu. |
| **D-12** | Gotowe (+ race fix) | `studio_shell.dart:459-495`, `patterns_list_view.dart:581-618` | Lista posortowana malejąco po `updatedAt ?? createdAt` bez wyszukiwarki/filtrów; pusty stan z przyciskiem `'+ Utwórz pierwszy wzór'` już istnieje. Delta techniczna: anulować `_autoSaveTimer` przed usunięciem aktywnego wzoru (zapobiega odtworzeniu usuniętego dokumentu). |

## Standard Stack

### Core (już w `pubspec.yaml`)
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| `flutter` / `dart` | `3.50.0` / `3.14.0` `[VERIFIED: /opt/flutter/bin/flutter --version]` | Framework UI / Web PWA | Aktualne środowisko projektu. |
| `material_ui` | `^1.1.0` `[VERIFIED: pubspec.yaml:33]` | Komponenty Material 3 projektu | Używane we wszystkich plikach `lib/ui/`. |
| `firebase_core` | `^5.3.0` `[VERIFIED: pubspec.yaml:38]` | Bootstrap Firebase | Już skonfigurowane. |
| `firebase_auth` | `^7.2.0` `[VERIFIED: pubspec.yaml:39]` | Google Sign-In (`signInWithPopup` na Web) | Już skonfigurowane. |
| `cloud_firestore` | `^7.3.0` `[VERIFIED: pubspec.yaml:40]` | Baza `pracownia-raglanu-db` (`knitting_projects`, `allowed_users`) | Już skonfigurowane. |
| `shared_preferences` | `^2.5.6` `[VERIFIED: pubspec.yaml:44]` | Lokalny klucz `pracownia_last_project_<uid>` (wyłącznie po zalogowaniu) | Już zainstalowane; wspiera `setMockInitialValues` w testach. |

### Supporting (nowa rekomendowana zależność)
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `url_launcher` | `^6.3.3` `[CITED: pub.dev/api/packages/url_launcher]` | Klikalny link `mailto:bartosz.jankiewicz@gmail.com` w widoku braku dostępu (`D-03`) | Gdy chcemy prawdziwego `mailto:` na Web/mobile bez importowania tranzytywnego `package:web` (które łamie lint `depend_on_referenced_packages` z `flutter_lints`). |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `url_launcher: ^6.3.3` | Tylko `SelectableText` + `Clipboard.setData` | Zero nowych zależności, ale brak bezpośredniego kliknięcia otwierającego klienta poczty (`mailto:` wspomniane w `D-03`). Najlepiej połączyć oba: klikalny link `url_launcher` + `SelectableText` i przycisk kopiowania (fallback gdy brak klienta poczty w przeglądarce). |
| `url_launcher: ^6.3.3` | Bezpośredni import `package:web` (anchor `<a href="mailto:...">`) | `package:web` `1.1.2` jest w `pubspec.lock` tylko jako zależność tranzytywna; import bezpośredni wywoła lint `depend_on_referenced_packages` w `flutter analyze`, wymaga też conditional import dla VM testów. `url_launcher` jest bezpieczniejszy, prostszy i oficjalnie oznaczony `is:wasm-ready`. |
| `ScrollController` + `GlobalKey` + estymacja offsetu | `scrollable_positioned_list` | Dodatkowa zewnętrzna zależność niepotrzebna dla 90–180 kart; brak weryfikacji jej kompatybilności z Flutter `3.50.0` / Wasm. Wbudowany mechanizm jest zerodepencyjny i szybki. |

**Installation (opcjonalnie, dla `mailto:`):**
```bash
/opt/flutter/bin/flutter pub add url_launcher:^6.3.3
```

**Version verification (pub.dev API, 2026-12-25):**
- `url_launcher`: `6.3.3`, opublikowane `2026-10-02T19:30:33Z`, wymaga `sdk: '^3.11.0'`, `flutter: '>=3.41.0'` (projekt ma Dart `3.14.0`, Flutter `3.50.0` — kompatybilne).
- `url_launcher_web`: `2.4.3`, opublikowane `2026-05-05T21:41:14Z`, wymaga `web: '>=0.5.1 <2.0.0'` (w `pubspec.lock` jest `web: "1.1.2"` — brak konfliktu).

## Package Legitimacy Audit

> `gsd-tools query package-legitimacy check` obsługuje wyłącznie ekosystemy `npm|pypi|crates`, dlatego dla pakietu Dart/Flutter weryfikację przeprowadzono bezpośrednio przez oficjalne API `https://pub.dev/api/packages/...`.

| Package | Registry | Published / Age | Downloads (30d) | Publisher / Source Repo | Verdict | Disposition |
|---------|----------|-----------------|-----------------|-------------------------|---------|-------------|
| `url_launcher` (`6.3.3`) | pub.dev | `2026-10-02` (oficjalny pakiet Flutter) | `11,555,722` | `flutter.dev` / `github.com/flutter/packages/tree/main/packages/url_launcher/url_launcher` (`150/160` pkt, `platform:web`, `is:wasm-ready`) | `[OK]` | Approved (z fallbackiem `Clipboard` / `SelectableText`) |
| `url_launcher_web` (`2.4.3`, transitive) | pub.dev | `2026-05-05` | — | `flutter.dev` (zależność `url_launcher`, `web: '>=0.5.1 <2.0.0'`) | `[OK]` | Approved (transitive) |

**Packages removed due to [SLOP] verdict:** none
**Packages flagged as suspicious [SUS]:** none

## Architecture Patterns

### System Architecture Diagram

```
[Start / Guest RAM]
       │
       ▼
  StudioShell ──────────────────► TabSetupView (Projekt: nazwa, parametry, brak presetów)
   │  ▲   │   │  │                   ├── edycja titlePl / kolorów / motków ──► bez D-06
   │  │   │   │  │                   └── edycja strukturalna (commit on blur/submit) ─► guard D-06
   │  │   │   │  ├──────────────► TabVisualizerView (3D/2D, RaglanLineStyle ─► guard D-06)
   │  │   │   │  ├──────────────► TabStepsView (Instrukcja: openFocusToken ─► sekcja + auto-scroll D-11)
   │  │   │   │  └──────────────► TabVerifierAssistantView (Weryfikator + AI onApplyAiPatch ─► async guard D-06)
   │  │   │   │
   │  │   │   └──► PatternsListView (Lista wzorów: bez banera zapisu; +Nowy D-09; Duplikuj D-10; Usuń D-12)
   │  │   │
   │  │   └──► [Shared UnauthorizedAccessPanel (D-03)] ──► mailto: (url_launcher) + Clipboard + Wyloguj
   │  │
   ▼  ▼
  AuthAllowlistService ──► Google Sign-In ──► allowed_users/{emailLower}
   │  ├── unauthorized ──► RAM only (D-02) + widok D-03 (zero odczytów/zapisów bazy)
   │  ├── signOut / utrata sesji ──► flush (jeśli dirty) + reset RAM do wzoru Małgosi (D-08)
   │  └── authorized ──► _bootstrapUserPatterns(uid):
   │                       1. await SharedPreferences
   │                       2. listProjects()
   │                       3a. lista pusta ──► auto-zapis bieżącego wzoru (Małgosi lub szkic gościa)
   │                       3b. lista niepusta && _hasUnsavedGuestEdits ──► dialog D-07
   │                       3c. wybór ostatniego (lastProjectPrefKey lub list.first) ──► D-11 open
   │
   ▼
  CloudProjectsService ──► serialized _flushCloudSave() ──► knitting_projects/{uid}_{safeId}
                           (debounce 800 ms params/title, 350 ms rows + flush przed nawigacją)
```

### Pattern 1: Wykrywanie zmiany strukturalnej vs metadanych (`D-06`)
**What:** `RaglanConfig` nie nadpisuje `operator ==` ani `hashCode` `[VERIFIED: lib/engine/raglan_models.dart:83-451]`. Należy dodać jawny predykat `bool hasStructuralDifferenceFrom(RaglanConfig other)` porównujący `toJson()` z wyłączeniem kluczy czysto wizualnych/metadanych/zapasu włóczki.
**Klucze wyłączone (nie wyzwalają D-06 — zweryfikowane grepem `cfg.` w `lib/engine/raglan_engine.dart`):**
- `'id'`, `'titlePl'` (oraz zewnętrzne `_activeNotes`)
- `'yarnPrimaryColor'`, `'yarnMohairColor'`, `'mohairFuzz'` (używane wyłącznie w `Geometry3D`, `raglan_engine.dart:773-775,2371-2373`; przesuwanie suwaka `mohairFuzz` w `tab_setup.dart:831-839` nie może wywoływać dialogu!)
- `'primaryYarnName'`, `'secondaryYarnName'`, `'primarySkeinsAvailable'`, `'primaryMetersPerSkein'`, `'secondarySkeinsAvailable'`, `'secondaryMetersPerSkein'` (używane wyłącznie w estymacji motków, `raglan_engine.dart:346-349`)
**Klucze objęte ochroną (wyzwalają D-06 gdy `completedRowsCount > 0`):** wszystkie pozostałe pola `toJson()` (`garmentType`, `sizingMode`, `raglanLineStyle`, `gaugeSts`, `gaugeRows`, `needleMm`, `ribNeedleMm`, `mainStitch`, `motifW`, `motifH`, `sleeveStitch`, `bandStitch`, `neckCircCm`, `backDropCm`, `yokeDepthCm`, `chestCircCm`, `bicepCircCm`, `cuffCircCm`, `totalLengthCm`, `ribLengthCm`, `sleeveLengthCm`, `raglanStripSts`, `raglanStyle`, `bandSts`, `bandSeparatorSts`, `buttonholeStartRow`, `buttonholeSpacingRows`, `buttonholeWidthSts`, `hasCollarTab`, `hasBomberPockets`, `foldedCuff`, `unIncreasedNeckRows`, `orig*`, `hat*`).
**When to use:** Wewnątrz `StudioShell._requestConfigChange(RaglanConfig next, {bool? simKomin})` (zastępującym synchroniczne `_recompute`) dla wszystkich wywołań: `TabSetupView.onConfigChanged`, `TabSetupView.onToggleKomin`, `TabVisualizerView.onSwitchRaglanLineStyle` oraz `TabVerifierAssistantView.onApplyAiPatch`.
**Uwaga:** Dla liczb porównywać `(a - b).abs() > 1e-6`, aby uniknąć fałszywych trafień zmiennoprzecinkowych. Dodatkowo pilnować flagi `bool _isProgressDialogOpen = false;` blokującej zagnieżdżone otwieranie dialogu.

### Pattern 2: Neutralne konfiguracje startowe dla okna `+ Nowy wzór` (`D-09`) oraz zachowanie `builtInPresets` (`D-04`)
**What:** `builtInPresets` w `lib/engine/raglan_engine.dart:17-172` zawiera klucze: `'wife_turquoise_cardigan'`, `'cable_pullover'`, `'raglan_hat'`. Testy w `test/raglan_engine_test.dart:7-18,60-75` iterują po wszystkich wpisach `builtInPresets`. **Nie usuwać `cable_pullover` ani `raglan_hat` z `builtInPresets`**!
Zamiast tego dodać funkcję `RaglanConfig createNeutralConfigForType(GarmentType type, {String? titlePl})` (np. w `lib/engine/raglan_engine.dart`):
- **`GarmentType.cardigan`**: `mainStitch: 'stockinette'`, `sleeveStitch: 'stockinette'`, `bandStitch: 'garter'`, `motifW: 1`, `motifH: 1`, `gaugeSts: 18.0`, `gaugeRows: 24.0`, `needleMm: 4.5`, `ribNeedleMm: 3.5`, `neckCircCm: 50.0`, `backDropCm: 2.0`, `yokeDepthCm: 20.0`, `chestCircCm: 96.0`, `bicepCircCm: 35.0`, `cuffCircCm: 22.0`, `totalLengthCm: 50.0`, `ribLengthCm: 6.0`, `sleeveLengthCm: 46.0`, `raglanStripSts: 2`, `bandSts: 7`, `bandSeparatorSts: 1`, `buttonholeStartRow: 11`, `buttonholeSpacingRows: 20`, `buttonholeWidthSts: 2`, `hasCollarTab: false`, `hasBomberPockets: false`, `foldedCuff: false`, `primaryYarnName: 'Wełna główna'`, `secondaryYarnName: 'Moher towarzyszący'`, `yarnPrimaryColor: '#cbb59b'`.
- **`GarmentType.pullover`**: podobne neutralne wymiary (`chestCircCm: 98.0`, `yokeDepthCm: 21.0`, `totalLengthCm: 56.0`, `sleeveLengthCm: 47.0`, `bandStitch: 'rib_2x2'`, `bandSts: 0`, `bandSeparatorSts: 0`, `buttonholeStartRow: 0`, `buttonholeSpacingRows: 0`, `buttonholeWidthSts: 0`, `hasCollarTab: false`, `hasBomberPockets: false`, `foldedCuff: false`).
- **`GarmentType.hat`**: bazowane na neutralnym dżerseju gładkim ze ściągaczem `rib_2x2` (`gaugeSts: 20.0`, `gaugeRows: 28.0`, `needleMm: 4.0`, `ribNeedleMm: 3.5`, `hatHeadCircCm: 56.0`, `hatNegativeEasePct: 9.0`, `hatHeightCm: 21.0`, `hatFoldedBrim: true`, `ribLengthCm: 11.0`, `raglanStripSts: 3`, `bandSts: 0`, `bandSeparatorSts: 0`, `buttonholeStartRow: 0`, `buttonholeSpacingRows: 0`, `buttonholeWidthSts: 0`, `hasCollarTab: false`, `hasBomberPockets: false`, `foldedCuff: false`).
*(Koniecznie dodać test jednostkowy w `test/raglan_engine_test.dart` weryfikujący, że wszystkie 3 neutralne konfiguracje spełniają `invariants.allPassed == true` (`7/7 OK`) i zero skróconego zapisu — wartości nie zostały jeszcze uruchomione przez `calculatePattern`.)*

W `_CreatePatternDialog` (`lib/ui/patterns_list_view.dart`) użyć `enum NewPatternChoice { cardigan, pullover, hat, copyCurrent }` z etykietami: `'Kardigan'`, `'Sweter w okrążeniach'`, `'Czapka'`, `'Kopia bieżącego wzoru'`.

### Pattern 3: Bezpieczne auto-przewijanie `SliverList.builder` w `TabStepsView` (`D-11`)
**What:** `TabStepsView` renderuje wiersze leniwie przez `CustomScrollView` + `SliverToBoxAdapter` (nagłówek z filtrami) + `SliverList.builder` `[VERIFIED: lib/ui/tab_steps.dart:126-332]`. Ponieważ `SliverList.builder` nie buduje wierszy spoza viewportu, sam `GlobalKey` + `Scrollable.ensureVisible` **nie zadziała** dla rzędów np. #47 lub #80 (`currentContext == null`).
**Recommended solution (bez nowych pakietów):**
1. W `StudioShell` dodać `int _stepsFocusToken = 0;` (zwiększany **wyłącznie** przy otwarciu rozpoczętego wzoru: `_bootstrapUserPatterns`, `_openCloudPattern`, D-07 „Odrzuć szkic…”).
2. Przekazać do `TabStepsView` parameter `required this.openFocusToken`.
3. W `_TabStepsViewState` przechowywać `final ScrollController _scrollController = ScrollController();`, `int _handledFocusToken = 0;`, `int? _targetRowNumber;` oraz `final GlobalKey _targetRowKey = GlobalKey();` (przypisany wyłącznie do docelowej karty `_BodyRowCard` lub `_SleeveRowCard`!).
4. W `initState` oraz `didUpdateWidget`: jeśli `widget.openFocusToken != _handledFocusToken`:
   - Natychmiast ustawić `_handledFocusToken = widget.openFocusToken;` (blokuje pętle przebudów!).
   - Wyzerować `_phaseFilter = 'all'` i `_hideDone = false` (gdyby filtr wcześniej ukrywał docelowy rząd).
   - Wyznaczyć pierwszy nieukończony rząd:
     - najpierw w `widget.pattern.rows` (`!widget.completedBodyRows.contains(r.rowNumber)`),
     - jeśli wszystkie ukończone i `hasSleeves` — w `widget.pattern.sleeveRows` (`!widget.completedSleeveRows.contains(r.rowNumber)`),
     - jeśli **100% wszystkich rzędów ukończone** — ustawić `_section = 'body'`, `_targetRowNumber = null`, przewinąć na górę (`0.0`) i opcjonalnie wyświetlić subtelny baner w karcie nagłówkowej: *„Wszystkie rzędy tego wzoru są ukończone.”*.
   - Zaplanować `WidgetsBinding.instance.addPostFrameCallback((_) => _performAutoScroll(targetIdx, totalCount, attempt: 0))`.
5. W `_performAutoScroll`:
   - Przerwać jeśli `!mounted || widget.openFocusToken != _handledFocusToken`.
   - Jeśli `!_scrollController.hasClients` (np. podczas pierwszego montażu w `IndexedStack` lub zamykania `PatternsListView`) → ponowić w kolejnym post-frame callbacku (limit np. `attempt < 8`).
   - Jeśli `_targetRowKey.currentContext != null` → wywołać `Scrollable.ensureVisible(ctx, alignment: 0.12, duration: const Duration(milliseconds: 250))` i zakończyć!
   - W przeciwnym razie (wiersz poza oknem `SliverList.builder`): obliczyć szacowany offset z nagłówkiem (~`260 px` + `targetIdx * 165.0`) lub proporcji `position.maxScrollExtent`, wywołać `_scrollController.jumpTo(est.clamp(0.0, maxExtent))` i w kolejnym post-frame callbacku sprawdzić `_targetRowKey.currentContext` (a jeśli wciąż `null`, skorygować w górę/dół na podstawie `min/max` widocznego indeksu — maksymalnie 6 iteracji).
6. W `dispose()` wywołać `_scrollController.dispose()`.

### Pattern 4: Serializacja `_flushCloudSave()` i ochrona przed wyścigiem z `delete`/`signOut`
**What:** W `cloud_projects_service.dart:211-236` `saveProject` robi `ref.get()` → `ref.set()` (dla nowego dokumentu) lub `ref.update()`. Dwa nakładające się wywołania `saveProject` dla nowego `projectId` mogą oba zobaczyć `existing.exists == false` i drugie `set()` złamie `firestore.rules:244-247` (`createdAt == resource.data.createdAt` podczas implicit `update`)!
**Solution:** W `StudioShell`:
- Przechowywać `Future<void>? _activeSaveFuture;` oraz `bool _pendingSaveAfterCurrent = false;` (plus `bool _pendingShowError = false;`).
- Kiedy `_flushCloudSave()` zostaje wywołane w trakcie trwania poprzedniego zapisu → ustawić `_pendingSaveAfterCurrent = true`, `await _activeSaveFuture`, a pętla `while` wykona kolejny zapis sekwencyjnie.
- Uchwycić `final startedUid = user.uid; final startedProjectId = _activeProjectId;` przed `await` i po powrocie sprawdzić zgodność przed modyfikacją `_isCurrentPersistedInCloud` / `_hasUnsavedGuestEdits` / `_rememberLastProjectForUser`.
- W `_deleteCloudPattern(proj)`: jeśli `proj.projectId == activeDocId`, natychmiast wywołać `_autoSaveTimer?.cancel()` i poczekać na ewentualne `_activeSaveFuture` przed `deleteProject()`, żeby nie wskrzesić usuwanego dokumentu.

### Pattern 5: Współdzielony komponent `UnauthorizedAccessPanel` (`D-03`)
**What:** Zastąpić 4 rozbieżne komunikaty (`patterns_list_view.dart:388-441`, `tab_setup.dart:125-199`, `tab_steps.dart:252-282`, `tab_verifier_assistant.dart:536-551`) jednym małym widgetem (np. w `lib/ui/account_dialogs.dart` lub nowym `lib/ui/access_denied_panel.dart`).
- Gdy `auth.isCheckingAccess == true` → spinner `'Sprawdzam uprawnienia konta...'` (również w `TabVerifierAssistantView`, który obecnie mylnie pokazuje brak dostępu podczas sprawdzania!).
- Gdy `auth.isSignedIn && !auth.isAuthorized && !auth.isCheckingAccess`:
  - Wyraźna informacja o braku dostępu do bazy (oraz w trybie pełnym: że kalkulator, podgląd 3D/2D, instrukcja i weryfikator działają w pamięci RAM — `D-02`).
  - Adres `kAdminEmailLower` (`bartosz.jankiewicz@gmail.com`) jako `SelectableText` + klikalny link/przycisk `mailto:` (`url_launcher`: `launchUrl(Uri(scheme: 'mailto', path: kAdminEmailLower))`, z fallbackiem `Clipboard.setData` + SnackBar `'Skopiowano adres e-mail: $kAdminEmailLower'`, jeśli `launchUrl` zwróci `false` lub rzuci wyjątek).
  - Przycisk **„Wyloguj”** podpięty pod centralny `StudioShell._handleSignOut()` (`D-08`).
  - Przycisk **„Sprawdź ponownie”** (`recheckAccess`).
  - Opcjonalny przycisk **„Wróć do aktualnego wzoru”** (na ekranie `PatternsListView`).

### Pattern 6: Opcjonalne DI w `StudioShell` pod testy widgetowe
**What:** `StudioShell` obecnie twardo tworzy serwisy w `initState()` `[VERIFIED: lib/ui/studio_shell.dart:68-70]`. Dodanie opcjonalnych parametrów konstruktora (`authService`, `cloudService`, `geminiService` — jeśli przekazane, nie wywoływać `dispose()` na wstrzykniętym `authService` w `StudioShell.dispose()`, bo właścicielem jest caller/test!) umożliwia pełne testy widgetowe `D-03`, `D-05`, `D-06`, `D-07`, `D-08`, `D-10`, `D-11`, `D-12` bez live Firebase.

### Anti-Patterns to Avoid
- **Auto-scroll w `build()` lub na każdą zmianę `completedBodyRows`:** powoduje nieskończone skakanie listy podczas odhaczania rzędów! Używać wyłącznie jednorazowego `openFocusToken`.
- **Wywoływanie dialogu `D-06` w `_NumField.onChanged` / `_IntField.onChanged`:** w `tab_setup.dart:1250-1255,1310-1315` wpisanie np. `20` w polu `gaugeSts` (`min: 6`) najpierw przechodzi przez `12` (już `>= 6`!) i otworzyłoby dialog w połowie wpisywania! Przenieść commit dla pól strukturalnych (gdy `completedRowsCount > 0`) na `onSubmitted` lub utratę fokusu (`!_focus.hasFocus`).
- **Mylenie `config.id` z `activeProjectId` w `TabVerifierAssistantView`:** `tab_verifier_assistant.dart:59` czyści `_actualSections` tylko gdy zmieni się `verifyRowNumber` lub `pattern.config.id`. Klon z `D-06` / `D-10` zachowuje bazowe `config.id`, więc trzeba przekazać `activeProjectId` (lub kluczować sesję / resetować przy zmianie `projectId`).
- **Drukowanie „Zaktualizowałam pola projektu” w `TabVerifierAssistantView` przed potwierdzeniem `D-06`:** w `tab_verifier_assistant.dart:148-166` najpierw ustawia się `_aiNotice` i wpis w `_chatHistory`, a dopiero potem wywołuje `widget.onApplyAiPatch(...)`. Trzeba zmienić `onApplyAiPatch` na `Future<String?>` / `Future<bool>` i ustawiać finalny komunikat po wyborze użytkowniczki.
- **Bezpośredni import `package:web`:** łamie `depend_on_referenced_packages` i komplikuje testy VM. Użyć `url_launcher: ^6.3.3`.
- **Niebezpieczne przycinanie `<title> (kopia)` w `D-10` / `D-06`:** obecny kod `patterns_list_view.dart:79-80` i `studio_shell.dart:434-437` dokleja ` (kopia)` i ucina koniec — przy tytule 120-znakowym ucina sam sufiks `(kopia)`! Prawidłowo: `final suffix = ' (kopia)'; final maxBase = 120 - suffix.length;` i przyciąć `base` przed doklejeniem.
- **Usuwanie `cable_pullover` i `raglan_hat` z `builtInPresets`:** zepsuje istniejące testy `test/raglan_engine_test.dart:7-18,60-75`!

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Otwieranie `mailto:` na Web/mobile | Ręczny `js_interop` / `package:web` anchor `<a href>` | `url_launcher: ^6.3.3` + `Clipboard.setData` | Oficjalny pakiet `flutter.dev`, `is:wasm-ready`, brak błędów linta i problemów z VM testami. |
| Walidacja uprawnień i izolacja danych użytkowników | Ukrywanie przycisków po stronie klienta jako jedyna bariera | Istniejące `firestore.rules` (5/5) + `AuthAllowlistService` | `D-01`: reguły już egzekwują `isAuthorized()`, `ownerId`, prefiks `${uid}_` i ścisły schemat. |
| Formatowanie i parsowanie `RaglanConfig` do klonowania / diffu | Ręczne porównywanie 48 pól w `StudioShell` | Metoda `hasStructuralDifferenceFrom` w `RaglanConfig` oparta na `toJson()` z jawną allowlistą wykluczeń | Eliminuje ryzyko pominięcia nowego pola przy przyszłych zmianach modelu. |
| Przewijanie do rzędu w `SliverList.builder` | Zewnętrzna biblioteka `scrollable_positioned_list` | `ScrollController` + pojedynczy `GlobalKey` + `Scrollable.ensureVisible` + ograniczona estymacja offsetu | Zero nowych zależności, pełna kompatybilność z Flutter `3.50.0` / Wasm. |
| Generowanie unikalnego ID wzoru | Własny licznik sekwencyjny lub tytuł jako ID | `CloudProjectsService.generatePatternId()` (`wzor_<timestamp>_<hex>`) | Już istnieje, unika kolizji i spełnia regex `firestore.rules:92` (`^[a-zA-Z0-9_\-]+$`). |

**Key insight:** Największe ryzyka w tej fazie to nie brak nowych bibliotek, lecz interakcje stanowe w `StudioShell` (asynchroniczne `authStateChanges`, `_flushCloudSave`, `_bootstrapUserPatterns`, dialogi `D-06`/`D-07`, leniwy `SliverList.builder` i fokus pól tekstowych w `TabSetupView`).

## Common Pitfalls

### Pitfall 1: Spam dialogiem `D-06` przy edycji pól liczbowych i suwaków
**What goes wrong:** W `_NumField` / `_IntField` (`lib/ui/tab_setup.dart:1250-1255,1310-1315`) `onChanged` odpala się przy każdym znaku w zakresie `[min, max]`. Zmiana próbki `18` → `20` przechodzi przez `12` (`>= 6`), otwierając modalny dialog w połowie wpisywania.
**Why it happens:** Brak rozróżnienia między „użytkowniczka jeszcze pisze” a „zatwierdziła wartość” oraz brak mechanizmu cofnięcia tekstu w `_ctrl` po kliknięciu `Anuluj`.
**How to avoid:** Przekazać flagę `bool deferCommit` (gdy `completedRowsCount > 0`) do `_NumField`/`_IntField` — wtedy commit następuje w `onSubmitted` i przy utracie fokusu (`_focus` listener gdy `!_focus.hasFocus` i wartość się zmieniła), a jeśli callback zwróci odrzucenie (lub po utracie fokusu z `widget.value` bez zmiany), `_ctrl.text` wraca do `_fmt(widget.value)`. `mohairFuzz` (suwak) i kolory nie wyzwalają `D-06` w ogóle!
**Warning signs:** Test wpisujący `20` w polu próbki na rozpoczętym wzorze otwiera 2 dialogi albo zostawia `20` w polu mimo kliknięcia `Anuluj`.

### Pitfall 2: `SharedPreferences.getInstance()` jeszcze nie gotowe przy auto-logowaniu (`PAT-02` / `D-07`)
**What goes wrong:** `_initPrefs()` w `initState()` (`lib/ui/studio_shell.dart:75-84`) jest nie-`await`owane. Jeśli `authStateChanges` zwróci zalogowanego użytkownika szybciej niż `SharedPreferences.getInstance()`, `_prefs?.getString(...)` na linii 138 zwróci `null` i otworzy `list.first` zamiast ostatnio otwartego wzoru.
**Why it happens:** Wyścig między dwoma asynchronicznymi źródłami przy starcie aplikacji.
**How to avoid:** Zapisać `late final Future<SharedPreferences?> _prefsFuture = _loadPrefs();` i wywołać `final prefs = await _prefsFuture;` na początku `_bootstrapUserPatterns(uid)`.

### Pitfall 3: Wyścig dwóch wywołań `saveProject()` na nowym dokumencie (`PERMISSION_DENIED`)
**What goes wrong:** Reguła `firestore.rules:244-247` zabrania zmiany `createdAt` podczas `update`. Jeśli timer `800 ms` i `_flushCloudSave()` przed kliknięciem `Lista wzorów` lub `+ Nowy wzór` wykonają równoległe `ref.get()` dla nowego `projectId`, oba wejdą w `ref.set(..., createdAt: serverTimestamp())` — drugie zakończy się `PERMISSION_DENIED`.
**Why it happens:** Brak blokady/kolejki na zapisy w `StudioShell`.
**How to avoid:** Serializować `_flushCloudSave()` przez `_activeSaveFuture` + `_pendingSaveAfterCurrent` oraz zawsze anulować `_autoSaveTimer` przed `_deleteCloudPattern()` dla aktywnego wzoru.

### Pitfall 4: Utrata szkicu lub nadpisanie danych przez fałszywy reset w `_onAuthChanged` (`D-08`)
**What goes wrong:** Firebase `authStateChanges()` emituje `null` na starcie w trybie gościa. Jeśli kod resetujący RAM z `D-08` wykona się na każdym `!auth.isSignedIn` bez sprawdzenia czy wcześniej ktoś był zalogowany, mógłby skasować edycje gościa. Z kolei brak resetu przy faktycznym `Wyloguj` zostawia prywatny wzór i czat AI innej osoby na ekranie.
**Why it happens:** Brak rozróżnienia stanu „nigdy nie zalogowany” od „właśnie wylogowany / sesja wygasła”.
**How to avoid:** Śledzić `String? _lastSignedInUid;` — resetować cały stan RAM (wraz z czatem AI, zdjęciem, `_actualSections`, `_tabIndex = 0`, `_showingPatternsList = false`) w centralnym `_handleSignOut()` oraz w `_onAuthChanged` gdy `_lastSignedInUid != null && !auth.isSignedIn`.

### Pitfall 5: `TabVerifierAssistantView` miga „Brak dostępu” podczas sprawdzania uprawnień i nie czyści stanu
**What goes wrong:** `tab_verifier_assistant.dart:536` sprawdza wyłącznie `!auth.isAuthorized` (pomijając `auth.isCheckingAccess`), więc po zalogowaniu na uprawnione konto może mignąć komunikat o braku akceptacji. Po drugie, linia 59 porównuje `pattern.config.id`, które nie zmienia się dla duplikatu/klonu, zostawiając stare liczby `_actualSections`. Po trzecie, po `Wyloguj` historia czatu `_chatHistory` i podgląd zdjęcia `_pendingImageBytes` zostają w RAM (wyciek prywatności na wspólnym urządzeniu!).
**Why it happens:** Brak przekazywania `sessionEpoch`/`activeProjectId` i obsługi `isCheckingAccess`.
**How to avoid:** Dodać `ValueKey('verifier_${_sessionEpoch}_$_activeProjectId')` lub jawnie obsługiwać `isCheckingAccess` + `resetToken` + `activeProjectId` w `TabVerifierAssistantView`.

### Pitfall 6: `SliverList.builder` nie ma w drzewie widgetów rzędu #47 przy otwarciu wzoru (`D-11`)
**What goes wrong:** Wywołanie `Scrollable.ensureVisible(_targetKey.currentContext!)` tuż po `setState()` nie robi nic, bo `currentContext` jest `null` (element jeszcze nie zbudowany przez leniwy builder lub `TabStepsView` dopiero wraca z `PatternsListView`).
**Why it happens:** Architektura wirtualizacji `SliverList.builder` oraz `IndexedStack`.
**How to avoid:** Zastosować Pattern 3 (post-frame callback + `hasClients` retry + jednorazowe szacowanie offsetu do zamontowania wiersza + `ensureVisible` + `openFocusToken`).

### Pitfall 7: `titlePl` z polskimi znakami blisko 120 znaków
**What goes wrong:** Reguła `firestore.rules:179` sprawdza `val.size() <= 120`. W Dart `'ż'.length == 1`, ale jeśli reguła liczy bajty UTF-8 zamiast znaków `[ASSUMED]`, tytuł ze 120 znakami zawierający wiele polskich liter (`ą ć ę ł ń ó ś ź ż`) może zostać odrzucony przy zapisie mimo przejścia walidacji `maxLength: 120`!
**How to avoid:** Dla sufiksu `' (kopia)'` zawsze przycinać bazę przed doklejeniem (nie po doklejeniu). Dodatkowo w `CloudProjectsService` czytelnie obsłużyć błąd zapisu (niezależnie od przyczyny), a w przyszłości rozważyć limit/sprawdzenie UTF-8 bez dotykania `firestore.rules` w Fazie 5.

### Pitfall 8: `mailto:` w przeglądarce bez skonfigurowanego klienta poczty
**What goes wrong:** Na części komputerów stacjonarnych lub Chromebooków kliknięcie `mailto:` nie otwiera żadnego okna (użytkowniczka myśli, że przycisk nie działa).
**How to avoid:** Połączyć klikalny link `mailto:bartosz.jankiewicz@gmail.com` (`url_launcher`) z widocznym `SelectableText('bartosz.jankiewicz@gmail.com')` oraz przyciskiem „Kopiuj adres” (`Clipboard.setData` + SnackBar).

## Code Examples

### 1. Bezpieczne porównanie strukturalne (`lib/engine/raglan_models.dart`)
```dart
// Oparte na istniejących kluczach RaglanConfig.toJson() [lib/engine/raglan_models.dart:311-365]
static const Set<String> _nonStructuralKeys = {
  'id',
  'titlePl',
  'yarnPrimaryColor',
  'yarnMohairColor',
  'mohairFuzz',
  'primaryYarnName',
  'secondaryYarnName',
  'primarySkeinsAvailable',
  'primaryMetersPerSkein',
  'secondarySkeinsAvailable',
  'secondaryMetersPerSkein',
};

bool hasStructuralDifferenceFrom(RaglanConfig other) {
  final a = toJson();
  final b = other.toJson();
  for (final key in a.keys) {
    if (_nonStructuralKeys.contains(key)) continue;
    final va = a[key];
    final vb = b[key];
    if (va is num && vb is num) {
      if ((va - vb).abs() > 1e-6) return true;
    } else if (va != vb) {
      return true;
    }
  }
  return false;
}
```

### 2. Bezpieczne przycinanie nazwy kopii (`D-06` / `D-10`)
```dart
String buildBoundedCopyTitle(String original) {
  const suffix = ' (kopia)';
  const maxLen = 120;
  final base = original.trim().isEmpty ? 'Wzór raglanowy' : original.trim();
  final trimmedBase = base.length + suffix.length <= maxLen
      ? base
      : base.substring(0, maxLen - suffix.length).trimRight();
  return '$trimmedBase$suffix';
}
```

### 3. Klikalny `mailto:` z fallbackiem do schowka (`D-03`)
```dart
// Wymaga url_launcher: ^6.3.3 w pubspec.yaml + import 'package:flutter/services.dart';
final mailUri = Uri(scheme: 'mailto', path: kAdminEmailLower);
var launched = false;
try {
  launched = await launchUrl(mailUri);
} catch (_) {
  launched = false;
}
if (!launched) {
  await Clipboard.setData(const ClipboardData(text: kAdminEmailLower));
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Skopiowano adres e-mail: $kAdminEmailLower'),
      ),
    );
  }
}
```

### 4. Ustalenie sekcji i pierwszego nieukończonego rzędu (`D-11`)
```dart
// Zwraca (section: 'body'|'sleeves', rowNumber: int?, index: int, allDone: bool)
({String section, int? rowNumber, int index, bool allDone}) findFirstIncompleteTarget(
  CompiledPattern pattern,
  Set<int> completedBodyRows,
  Set<int> completedSleeveRows,
) {
  for (var i = 0; i < pattern.rows.length; i++) {
    final r = pattern.rows[i];
    if (!completedBodyRows.contains(r.rowNumber)) {
      return (section: 'body', rowNumber: r.rowNumber, index: i, allDone: false);
    }
  }
  final hasSleeves =
      pattern.config.garmentType != GarmentType.hat && pattern.sleeveRows.isNotEmpty;
  if (hasSleeves) {
    for (var i = 0; i < pattern.sleeveRows.length; i++) {
      final r = pattern.sleeveRows[i];
      if (!completedSleeveRows.contains(r.rowNumber)) {
        return (section: 'sleeves', rowNumber: r.rowNumber, index: i, allDone: false);
      }
    }
  }
  return (section: 'body', rowNumber: null, index: 0, allDone: true);
}
```

## State of the Art / Build i Deploy (`ROADMAP.md` SC-6)

| Obszar | Stan obecny | Zalecenie na Fazę 5 |
|--------|-------------|---------------------|
| Firebase Hosting deploy | `README.md:36`: `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` (`FIREBASE_TOKEN` jest ustawione w env). | Uwzględnić jako osobny końcowy task weryfikacji/wdrożenia **wyłącznie** `--only hosting` (nie wdrażać `firestore.rules`, bo D-01 zakazuje zmian!). Po deployu włączyć `checkpoint:human-verify` na `https://pracownia-raglanu-4827.web.app` (realny Google Sign-In, konto spoza allowlisty, auto-save, D-06/D-07/D-08/D-10/D-11). |
| Web Release Build | `web/firebase-config.json` istnieje `[VERIFIED: web/firebase-config.json:1-11]`, a `FirebaseBootstrap` wczytuje go na Web automatycznie gdy brak `--dart-define` `[VERIFIED: lib/services/firebase_bootstrap.dart:67-98]`. `STATE.md:56` wspomina build z `--dart-define` i `Wasm dry run succeeded.` | Uruchomić `/opt/flutter/bin/flutter build web --release` (opcjonalnie z `--dart-define` zgodnymi z `web/firebase-config.json`, weryfikując że `Wasm dry run` nadal przechodzi po dodaniu `url_launcher: ^6.3.3`). |
| Uwaga dot. `firebase_options.dart` | `DefaultFirebaseOptions.databaseId` domyślnie zwraca `'(default)'` `[VERIFIED: lib/firebase_options.dart:29-30]`, natomiast `web/firebase-config.json:8` zawiera `"databaseId": "pracownia-raglanu-db"`. | **Nie przekazywać niepełnego `--dart-define`** bez `FIREBASE_DATABASE_ID=pracownia-raglanu-db`! Najbezpieczniej budować bez `--dart-define` (wtedy `FirebaseBootstrap` ładuje `web/firebase-config.json` z `pracownia-raglanu-db`) albo przekazać komplet wszystkich 6 zmiennych. |

## Assumptions Log

| # | Claim | Section | Risk if Wrong |
|---|-------|---------|---------------|
| A1 | W regułach Firestore `string.size()` może liczyć bajty UTF-8 lub znaki (nie sprawdzono oficjalnej dokumentacji Firestore Rules w tej sesji). | Common Pitfalls #7 | Jeśli liczy bajty UTF-8, tytuł 100+ znaków z wieloma polskimi znakami mógłby przekroczyć limit 120 i dostać `PERMISSION_DENIED` przy zapisie; standardowe tytuły (`< 60` znaków) są w pełni bezpieczne. |
| A2 | Neutralne wartości domyślne zaproponowane dla `GarmentType.cardigan`, `pullover`, `hat` w `Pattern 2` przejdą wszystkie 7 niezmienników `RaglanEngine` bez poprawek. | Architecture Patterns (Pattern 2) | Plan musi dodać test jednostkowy w `test/raglan_engine_test.dart` zanim uzna te stałe za gotowe; ewentualna drobna korekta wymiaru/wysokości. |
| A3 | `npx -y firebase-tools@latest` pobierze się poprawnie w tym środowisku przy finalnym deployu (zweryfikowano obecność `npx` i `FIREBASE_TOKEN`, nie pobierano paczki podczas researchu). | Environment Availability / State of the Art | Jeśli sieć npm jest niedostępna przy deployu, deploy wymaga uruchomienia poza sandboxem lub przez CI/użytkownika. |
| A4 | Wartość bazowa estymacji wysokości karty rzędu (~`165.0 px`) w `TabStepsView` wystarczy do szybkiego trafienia `SliverList.builder` w 1–3 skokach. | Architecture Patterns (Pattern 3) | Pętla korekcyjna (do 6 kroków) na podstawie faktycznie zamontowanego wiersza gwarantuje dotarcie nawet dla dłuższych/krótszych kart na mobile `390×844`. |

## Open Questions (RESOLVED)

1. **Czy podczas `D-06` zmiana `needleMm` / `ribNeedleMm` powinna pytać o zerowanie postępu?**
   - *Co wiemy:* Obie wartości pojawiają się w tekstach instrukcji (`raglan_engine.dart:503,537,1989,2220`), więc zgodnie z literalnym brzmieniem `D-06` („wpływającego na przeliczenie rzędów”) i konserwatywnym podejściem zostały włączone do zbioru strukturalnego.
   - *RESOLVED:* Tak — `needleMm` oraz `ribNeedleMm` pozostają w zbiorze strukturalnym `hasStructuralDifferenceFrom` w `05-01-PLAN.md` (zmiana rozmiaru drutów oznacza inną próbkę).
2. **Co z `notes` w modelu UI?**
   - *Co wiemy:* `SavedCloudProject.notes` istnieje i zapisuje się w Firestore (`cloud_projects_service.dart:201,220,232`), a `StudioShell._activeNotes` jest przekazywane przy zapisie/duplikacji — ale żaden formularz UI obecnie nie edytuje `notes`.
   - *RESOLVED:* Nie dodajemy nowego pola `notes` w UI w Fazie 5 (poza zakresem `D-01..D-12`); `_activeNotes` jest zachowywane przy zapisie, aktualizacji i klonowaniu (`05-02-PLAN.md`).
3. **Czy `flutter build web --release` i `firebase deploy --only hosting` mają być częścią automatycznego wykonania fazy?**
   - *Co wiemy:* `ROADMAP.md:75` (SC-6) jawnie wymienia testy, build produkcyjny Web i wdrożenie live po uzgodnieniu `05-CONTEXT.md`. `FIREBASE_TOKEN` jest ustawione.
   - *RESOLVED:* Tak — `05-03-PLAN.md` (Wave 3) zawiera `flutter build web --release` (z `pracownia-raglanu-db`) oraz `npx -y firebase-tools@latest deploy --only hosting` (bez `firestore.rules`), zakończony `checkpoint:human-verify` na `https://pracownia-raglanu-4827.web.app`.

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Flutter SDK | Analiza, testy, build Web | ✓ | `3.50.0` (`/opt/flutter/bin/flutter`) | — |
| Dart SDK | Testy i kompilacja | ✓ | `3.14.0` (`/opt/flutter/bin/dart`) | — |
| Node / npm / npx | `firebase-tools` deploy hosting (`SC-6`) | ✓ | na PATH (`/opt/nvm/current/bin/npx`) | — |
| Global `firebase` CLI | Deploy hosting | ✗ | brak globalnej binarki | `npx -y firebase-tools@latest` (udokumentowane w `README.md:36`) |
| `FIREBASE_TOKEN` | Deploy hosting (nie-interaktywny) | ✓ | `SET` (wartość ukryta) | — |
| Dostęp do `pub.dev` | Dodanie `url_launcher: ^6.3.3` (`D-03`) | ✓ | zweryfikowano API `pub.dev` | `SelectableText` + `Clipboard.setData` |
| Emulator Firestore / live auth | Testy E2E logowania Google | ✗ (w unit/widget test) | — | Fake serwisy przez opcjonalne DI w `StudioShell` + ręczny `checkpoint:human-verify` na live |

**Missing dependencies with no fallback:** brak.
**Missing dependencies with fallback:** brak globalnego `firebase` (fallback: `npx -y firebase-tools@latest`).

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | `flutter_test` (SDK Flutter `3.50.0` / Dart `3.14.0`) |
| Config file | `analysis_options.yaml` (`include: package:flutter_lints/flutter.yaml`) |
| Quick run command | `/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test test/widget_test.dart` |
| Full suite command | `/opt/flutter/bin/flutter test` |
| Baseline status | `flutter analyze`: **No issues found!** · `flutter test`: **14/14 passed** (10 silnik ~2 s + 4 widget ~14 s) |

### Phase Requirements → Test Map

| Req / Decision | Behavior | Test Type | Automated Command | File Exists? |
|----------------|----------|-----------|-------------------|-------------|
| PAT-01 / D-04, D-09 | Wzór Małgosi przechodzi 7/7; 3 neutralne domyślne (`cardigan`/`pullover`/`hat`) przechodzą 7/7 i zero skróconego zapisu; brak sekcji „Gotowe projekty startowe” w `TabSetupView`; uproszczone okno `+ Nowy wzór` (bez dawnych presetów, + `Kopia bieżącego wzoru`) | unit + widget | `/opt/flutter/bin/flutter test test/raglan_engine_test.dart test/widget_test.dart` | ✅ rozszerzyć oba pliki |
| PAT-01 / D-06 | `hasStructuralDifferenceFrom` ignoruje `id`, `titlePl`, kolory, `mohairFuzz`, zapas motków, a wykrywa wymiary/próbkę/ścieg/typ/linię raglanu/guziki/komin | unit | `/opt/flutter/bin/flutter test test/raglan_engine_test.dart` | ❌ Wave 0 (dodać test) |
| PAT-01 / D-06 | Dialog 3-opcyjny na rozpoczętym wzorze (`completedRowsCount > 0`): (1) kopia + zmiana, (2) reset postępu, (3) anuluj (cofnięcie pola); brak dialogu przy zmianie `titlePl`, `mohairFuzz` lub na wzorze nierozpoczętym; async `onApplyAiPatch` | widget (DI fake) | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ❌ Wave 0 |
| PAT-02 / D-07 | Po zalogowaniu na puste konto auto-zapisuje wzór Małgosi (lub szkic gościa); na niepuste konto bez zmian otwiera `pracownia_last_project_<uid>`; ze zmianami gościa pokazuje dialog wyboru (zapisz szkic vs odrzuć i otwórz ostatni) | widget (DI fake + mock `SharedPreferences`) | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ❌ Wave 0 |
| PAT-02 / D-11 | Otwarcie wzoru z `completedRowsCount == 0` przechodzi do `Projekt`; z `completedRowsCount > 0` przechodzi do `Instrukcja`, wybiera sekcję (`body` lub `sleeves`) i przewija do pierwszego nieukończonego rzędu; przypadek 100% ukończonych | widget (DI fake) | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ❌ Wave 0 |
| PAT-03, PAT-04 / D-05, D-10, D-12 | Brak banera ręcznego zapisu; debounce `800 ms` (parametry/nazwa) / `350 ms` (rzędy) + natychmiastowy `flush` przed przejściem na listę / przełączeniem / utworzeniem; `Duplikuj` otwiera dialog nazwy (`<base> (kopia)` ≤120) i od razu otwiera kopię z `0%`; pusty stan po usunięciu ostatniego wzoru; anulowanie timera przed usunięciem aktywnego wzoru | widget (DI fake + fakeAsync) | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ❌ Wave 0 |
| PAT-05 / D-01, D-02, D-03 | Zalogowany spoza `allowed_users` widzi brak dostępu z `bartosz.jankiewicz@gmail.com` i przyciskiem `Wyloguj` na `PatternsListView`, `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView` (nie widzi „Tryb bez logowania…”); nadal może korzystać z kalkulatora/3D/2D/instrukcji; `firestore.rules` niezmienione (git diff pusty) | widget (DI fake) + diff check | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ❌ Wave 0 |
| PAT-06 / D-08 | Tryb gościa nie wywołuje `saveProject` ani nie zapisuje do `SharedPreferences`; kliknięcie `Wyloguj` resetuje RAM do wzoru Małgosi (`0` odhaczonych rzędów), czyści listę wzorów oraz stan asystenta AI | widget (DI fake + mock `SharedPreferences`) | `/opt/flutter/bin/flutter test test/widget_test.dart test/phase5_flows_test.dart` | ✅/❌ Wave 0 |
| SC-6 (Build + Live) | `flutter build web --release` (`Wasm dry run`) + `firebase deploy --only hosting` (bez reguł) + smoke test logowania Google w przeglądarce | build + manual-only | `/opt/flutter/bin/flutter build web --release` | ✅ (manual verification dla live OAuth/Firestore) |

### Sampling Rate
- **Per task commit:** `/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test test/widget_test.dart`
- **Per wave merge:** `/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test`
- **Phase gate:** Full suite green + `flutter build web --release` + live Hosting deploy & `checkpoint:human-verify` przed `/gsd-verify-work`

### Wave 0 Gaps
- [ ] Aktualizacja `test/widget_test.dart` — linie `26` i `62` (`Gotowe projekty startowe`) oraz `128` (`Czapka raglanowa`) muszą zostać dopasowane do `D-04` i `D-09`.
- [ ] Opcjonalne DI w `StudioShell` (`authService`, `cloudService`, `geminiService`) — niezbędne do uruchomienia testów `test/phase5_flows_test.dart` bez live Firebase.
- [ ] `test/phase5_flows_test.dart` + lekkie fake klasy (`FakeAuthAllowlistService`, `FakeCloudProjectsService`, `FakeGeminiKnittingService`) pokrywające `D-03`, `D-05`, `D-06`, `D-07`, `D-08`, `D-10`, `D-11`, `D-12` oraz `PAT-06` (`SharedPreferences.setMockInitialValues({})`).
- [ ] Nowe testy jednostkowe w `test/raglan_engine_test.dart` — `hasStructuralDifferenceFrom` (`D-06`), `buildBoundedCopyTitle` (`D-10`), 3 neutralne konfiguracje domyślne (`D-09`) i `findFirstIncompleteTarget` (`D-11`).

## Security Domain

> `security_enforcement: true` w `.planning/config.json` (`security_asvs_level: 1`, `security_block_on: "high"`).

### Applicable ASVS Categories

| ASVS Category | Applies | Standard Control |
|---------------|---------|-----------------|
| V2 Authentication | yes | Firebase Auth Google Sign-In (`signInWithPopup` na Web) + `email_verified == true` sprawdzane w `AuthAllowlistService` i `firestore.rules`. |
| V3 Session Management | yes | `Wyloguj` (`D-08`) czyści pamięć RAM (aktywny wzór, postęp, lista wzorów, historia czatu AI i załączone zdjęcie) chroniąc prywatność na wspólnym urządzeniu. |
| V4 Access Control | yes | Biała lista `allowed_users/{emailLower}` + prefiks `${uid}_` w `knitting_projects` (`firestore.rules`, audyt **5/5**, bez zmian per `D-01`). |
| V5 Input Validation | yes | Walidacja długości nazwy `1..120` znaków (po `trim()`), bezpieczne ID `wzor_<ts>_<hex>`, limity rozmiarów JSON (`16384` / `4096` / `2000`) w `CloudProjectsService` i `firestore.rules`. |
| V6 Cryptography | no | Brak własnej kryptografii; tokeny obsługiwane przez Firebase SDK. |

### Known Threat Patterns for Flutter Web + Firestore

| Pattern | STRIDE | Standard Mitigation |
|---------|--------|---------------------|
| Wyciek danych po wylogowaniu na wspólnym urządzeniu | Information Disclosure | Pełny reset RAM w `_handleSignOut()` i na utracie sesji (`D-08`), w tym wyczyszczenie `_chatHistory`, `_pendingImageBytes` i `_actualSections` w `TabVerifierAssistantView`. |
| Nieuprawniony zapis/odczyt konta spoza allowlisty | Elevation of Privilege | `firestore.rules` (default deny + `isAuthorized()` + `ownerId == request.auth.uid`) pozostaje nienaruszone (`D-01`); UI pokazuje `D-03` i nie wysyła zapytań do `knitting_projects`. |
| Wstrzyknięcie niebezpiecznego URI w `mailto:` | Tampering / Injection | `Uri(scheme: 'mailto', path: kAdminEmailLower)` korzysta wyłącznie ze stałej `kAdminEmailLower = 'bartosz.jankiewicz@gmail.com'` (zero danych użytkownika). |
| Race condition wskrzeszająca usunięty dokument lub łamiąca `createdAt` | Tampering / Integrity | Serializacja `_flushCloudSave()` i anulowanie `_autoSaveTimer` przed `deleteProject()`. |

## Sources

### Primary (HIGH confidence)
- Kod źródłowy repozytorium (czytany w tej sesji):
  - `lib/ui/studio_shell.dart:1-810`
  - `lib/ui/patterns_list_view.dart:1-826`
  - `lib/ui/tab_setup.dart:1-1378`
  - `lib/ui/tab_steps.dart:1-705`
  - `lib/ui/tab_verifier_assistant.dart:1-792`
  - `lib/services/auth_allowlist_service.dart:1-281`
  - `lib/services/cloud_projects_service.dart:1-273`
  - `lib/services/gemini_knitting_service.dart:1-215`
  - `lib/services/firebase_bootstrap.dart:1-113`
  - `lib/engine/raglan_models.dart:1-816`
  - `lib/engine/raglan_engine.dart:1-260` + `grep` wystąpień `cfg.` w całym pliku
  - `firestore.rules:1-264`
  - `pubspec.yaml:1-98`, `pubspec.lock` (wpisy `web` i `flutter_web_plugins`), `analysis_options.yaml:1-34`
  - `web/firebase-config.json:1-11`, `lib/firebase_options.dart:1-48`
  - `test/widget_test.dart:1-152`, `test/raglan_engine_test.dart:1-164`
  - `.planning/phases/05-wielowzorowosc-i-lista-wzorow/05-CONTEXT.md:1-119`
- Środowisko wykonania: `/opt/flutter/bin/flutter --version` (`3.50.0` / Dart `3.14.0`), bazowe `flutter analyze` (0 problemów) i `flutter test` (14/14 zaliczone).
- Oficjalne API rejestru pub.dev (`curl`): `https://pub.dev/api/packages/url_launcher`, `/publisher`, `/score`, `https://pub.dev/api/packages/url_launcher_web`.

### Secondary (MEDIUM confidence)
- `README.md:30-39` oraz `.planning/STATE.md:37-58` — parametry projektu live `pracownia-raglanu-4827`, komenda deployu `npx -y firebase-tools@latest deploy --only hosting`.

### Tertiary (LOW confidence)
- Reguła Firestore `string.size()` jako bajty UTF-8 — oznaczona jako `[ASSUMED]` w `Assumptions Log` (`A1`).

## Metadata

**Confidence breakdown:**
- Standard stack & packages: **HIGH** — wszystkie wersje i kompatybilność zweryfikowane w plikach repo oraz przez API `pub.dev`.
- Architecture & delta vs prototype: **HIGH** — przeczytano wszystkie kluczowe pliki źródłowe i testy linia po linii.
- Pitfalls & edge cases: **HIGH** — realne luki wykryte bezpośrednio w kodzie (`_NumField`, `SharedPreferences` race, `saveProject` concurrency, `TabStepsView` lazy sliver, `TabVerifierAssistantView` state leak, `config.id` vs `projectId`, `firebase_options.dart` `databaseId`).

**Research date:** 2026-12-25
**Valid until:** 2027-01-24 (30 dni — stabilny stack Flutter/Firebase; brak szybko zmieniających się API zewnętrznych).
