# Phase 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie - Context

**Gathered:** 2026-12-25
**Status:** Ready for planning

<domain>
## Phase Boundary

Faza 5 dostarcza pełną obsługę wielu niezależnych, nazwanych wzorów zapisywanych w Cloud Firestore (`knitting_projects`), dedykowany ekran **Lista wzorów**, automatyczne otwieranie ostatnio używanego wzoru po zalogowaniu, pełny debounced auto-save bez ręcznych przycisków zapisu, ochronę postępu rozpoczętych wzorów oraz czysty tryb gościa działający wyłącznie w pamięci RAM (`PAT-01..PAT-06`).

Wstępny prototyp Fazy 5 (`05-01-PLAN.md` / `05-01-SUMMARY.md`) został już wdrożony na `https://pracownia-raglanu-4827.web.app`. Niniejszy dokument rozstrzyga szare strefy i definiuje docelowy kontrakt dla przeplanowania Fazy 5 (`/gsd-plan-phase 5`) — z wyraźnym podziałem na elementy **potwierdzone z prototypu `05-01`** oraz **zmiany (delta) do wdrożenia**.

</domain>

<decisions>
## Implementation Decisions

### Dostęp i biała lista (`allowed_users`)
- **D-01 [Potwierdzone z prototypu `05-01`]:** Zapis i odczyt wzorów w `knitting_projects` oraz ekran **Lista wzorów** pozostają chronione białą listą `allowed_users/{emailLower}` (tak samo jak Asystent AI Gemini). Istniejące reguły `firestore.rules` (audyt **5/5**, 81/81 testów emulatora) pozostają bez zmian. — **Reversibility:** costly — otwarcie zapisu dla dowolnego konta Google wymagałoby zmiany reguł bezpieczeństwa, aktualizacji testów emulatora i ponownego audytu `firestore.rules`.
- **D-02 [Potwierdzone + doprecyzowane]:** Zalogowany użytkownik Google spoza `allowed_users` nie może jedynie zapisać ani odczytać nic z bazy — nadal może w pełni korzystać z kalkulatora, podglądu 3D/2D, instrukcji i weryfikatora w pamięci RAM (oraz wrócić do aktualnego wzoru).
- **D-03 [Delta]:** Dla zalogowanego użytkownika spoza `allowed_users` widok braku dostępu (ekran **Lista wzorów**, status w zakładce **Projekt** oraz Asystent AI — zamiast mylącego napisu „Tryb bez logowania…”) wyświetla jasną informację o braku dostępu do bazy, kontaktowy adres e-mail administratora `bartosz.jankiewicz@gmail.com` (z możliwością kontaktu mailowego, np. klikalny `mailto:bartosz.jankiewicz@gmail.com`) oraz przycisk **„Wyloguj”** (obok powrotu do aktualnego wzoru i ponownego sprawdzenia uprawnień).

### Wzór startowy, auto-save i ochrona postępu rzędów
- **D-04 [Delta]:** Usunąć sekcję **„Gotowe projekty startowe”** (3 kafelki presetów) z zakładki **Projekt** (`lib/ui/tab_setup.dart`). Jedynym wzorem startowym zapisywanym początkowo w bazie na nowym/pustym koncie jest **obecny wzór Małgosi** (kardigan turkus + moher wg beżowego swetra, od którego zaczął się projekt).
- **D-05 [Delta]:** Pełny auto-save bez żadnego przycisku „Zapisz” — u zalogowanego uprawnionego użytkownika wszystkie zmiany parametrów, nazwy i postępu rzędów zapisują się wyłącznie automatycznie w tle (debounce `800 ms` dla parametrów/nazwy, `350 ms` dla rzędów + natychmiastowy `flush` przed przejściem na listę, przełączeniem lub utworzeniem wzoru). Usunąć wszelkie ręczne przyciski zapisu, w tym baner *„Zapisz bieżący wzór w bazie”* z `lib/ui/patterns_list_view.dart`.
- **D-06 [Delta]:** Gdy wzór jest już **rozpoczęty** (`completedRowsCount > 0`), zmiana dowolnego parametru konstrukcyjnego wpływającego na przeliczenie rzędów (wymiary, próbka, typ wyrobu, ścieg, styl linii raglanu, zastosowanie odczytu z Asystenta AI `onApplyAiPatch` — z wyłączeniem samej zmiany nazwy `titlePl` i notatek `notes`) wywołuje dialog z pytaniem do użytkowniczki:
  1. **Wygeneruj nowy wzór (kopię) i nałóż zmianę na kopii** (bieżący wzór zachowuje swoje parametry i postęp, a aplikacja tworzy klon z postępem `0` i nałożoną zmianą oraz przełącza na niego),
  2. **Zastosuj zmianę w bieżącym wzorze i wyzeruj postęp rzędów**,
  3. **Anuluj** (cofnij zmianę parametru).
  Dla wzoru nierozpoczętego (`completedRowsCount == 0`) zmiany stosują się od razu bez dialogu.

### Przejście `gość → zalogowany` i wylogowanie
- **D-07 [Delta]:** W trybie bez logowania żadne dane nie zapisują się do Firebase ani do `SharedPreferences`. Gdy użytkowniczka w trybie gościa zmieniła parametry lub nazwę wzoru w pamięci (`_hasUnsavedGuestEdits == true`) i loguje się na uprawnione konto mające już zapisane wzory w bazie, aplikacja pokazuje dialog wyboru: **„Zapisz bieżący szkic jako nowy wzór”** vs **„Odrzuć szkic i otwórz ostatni wzór z konta”** (dla pustego konta bez zapisanych wzorów zapisuje bieżący wzór automatycznie).
- **D-08 [Delta]:** Kliknięcie **„Wyloguj”** resetuje ekran w pamięci RAM do domyślnego wzoru startowego z `0` odhaczonych rzędów (ochrona prywatności na wspólnym urządzeniu) oraz czyści stan listy wzorów w pamięci.

### Okno „+ Nowy wzór” i operacje na ekranie „Lista wzorów”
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

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dokumenty planowania i wymagań
- `.planning/PROJECT.md` — kontekst aplikacji, model dostępu (`allowed_users`), kluczowe decyzje architektoniczne i stack.
- `.planning/REQUIREMENTS.md` — wymagania `PAT-01..PAT-06` (Faza 5) oraz wymagania `UX-01..UX-06`, `FB-01..FB-05`, `AI-01..AI-03`.
- `.planning/ROADMAP.md` — cel i kryteria sukcesu Fazy 5 oraz granice względem faz 1–4.
- `.planning/STATE.md` — bieżący stan infrastruktury live (`pracownia-raglanu-4827`, `pracownia-raglanu-db`).

### Prototyp Fazy 5 (baza do delty — commit bazowy `8ec1912`)
- `lib/ui/studio_shell.dart` — obecna implementacja prototypu wielowzorowości, stanu sesji, auto-save i przełączania wzorów.
- `lib/ui/patterns_list_view.dart` — obecna implementacja ekranu **Lista wzorów** i dialogów tworzenia, zmiany nazwy oraz usuwania.
- `lib/ui/tab_setup.dart` — obecna zakładka **Projekt** (karta nazwy wzoru, usuwana sekcja presetów i status synchronizacji).
- `lib/ui/tab_steps.dart` — obecna zakładka **Instrukcja** (listy rzędów korpusu i rękawów).
- `lib/services/cloud_projects_service.dart` — obecny serwis CRUD i model `SavedCloudProject` dla `knitting_projects`.
- `lib/services/auth_allowlist_service.dart` — obecny serwis autoryzacji Google i białej listy `allowed_users`.
- `test/widget_test.dart` — obecne testy widgetowe i formatowania daty dla prototypu Fazy 5.

### Bezpieczeństwo i domena
- `firestore.rules` — zaudytowane reguły dostępu (5/5) dla `allowed_users/{emailLower}` i `knitting_projects/{uid}_{safeId}`; pozostają bez zmian w Fazie 5.
- `docs/badanie_wzorow_raglanowych.md` — referencyjny raport badań domeny raglanowej.

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `lib/services/cloud_projects_service.dart` — model `SavedCloudProject` (z datami `createdAt`/`updatedAt` i licznikami postępu), `CloudProjectsService.generatePatternId()`, `docIdForCurrentUser()`, `listProjects()`, `saveProject()`, `renameProject()`, `deleteProject()`, synchronizacja `titlePl` z `configJson['titlePl']`, sortowanie malejąco po `updatedAt ?? createdAt`.
- `lib/services/auth_allowlist_service.dart` — stała `kAdminEmailLower = 'bartosz.jankiewicz@gmail.com'`, stan sesji `AuthSessionState`, sprawdzanie obecności w `allowed_users/{emailLower}`, `signInWithGoogle()`, `signOut()`, `recheckAccess()`.
- `lib/ui/patterns_list_view.dart` — gotowy ekran `PatternsListView`, helper `formatPolishDateTime()`, dialogi `showCreatePatternDialog`, `showRenamePatternDialog`, `showDeletePatternConfirmDialog` (do dostosowania pod `D-03`, `D-05`, `D-09`, `D-10`).
- `lib/ui/tab_setup.dart` — karta **„Nazwa i zarządzanie wzorem”** z `_PatternTitleField` (bez skakania kursora); zawiera usuwaną sekcję `_buildPresets` (`Gotowe projekty startowe`, `D-04`) i status synchronizacji do rozróżnienia stanu „niezalogowany” vs „zalogowany bez dostępu” (`D-03`).

### Established Patterns
- `lib/ui/studio_shell.dart` — centralne zarządzanie stanem `_activeProjectId`, `_hasUnsavedGuestEdits`, `_completedBodyRows`, `_completedSleeveRows`, debounced `_autoSaveTimer` (`800 ms` parametry / `350 ms` rzędy), `_flushCloudSave()`, klucz `pracownia_last_project_<uid>` w `SharedPreferences` oraz responsywny przycisk `Lista wzorów` / `Wróć do wzoru` w `AppBar`.
- `test/widget_test.dart` — istniejące testy desktop (`1280×900`), mobile (`390×844`), formatowania daty oraz trybu gościa (do rozszerzenia pod nowe zachowania delty `D-03..D-11`).

### Integration Points
- `lib/ui/studio_shell.dart` — główne miejsce wdrożenia delty: dialog ochrony postępu przy `_recompute` / `onApplyAiPatch` (`D-06`), dialog wyboru po logowaniu z edytowanym szkicem gościa (`D-07`), reset stanu przy wylogowaniu (`D-08`), dialog nazwy i otwarcie kopii przy `_duplicateCloudPattern` (`D-10`) oraz przekierowanie do `TabStepsView` na pierwszy nieukończony rząd w `_openCloudPattern` / `_bootstrapUserPatterns` (`D-11`).
- `lib/ui/tab_steps.dart` — punkt podpięcia automatycznego przełączenia sekcji (Karczek/Korpus vs Rękawy) i przewinięcia widoku do pierwszego nieukończonego rzędu (`D-11`).
- `lib/ui/tab_verifier_assistant.dart` — sprawdzenie spójności komunikatu braku dostępu (`bartosz.jankiewicz@gmail.com` + przycisk „Wyloguj”, `D-03`) oraz przepływu `onApplyAiPatch` przez ochronę postępu (`D-06`).

</code_context>

<specifics>
## Specific Ideas

- **Jedyny wzór startowy w bazie:** „nie potrzebuję gotowych projektów startowych. W bazie ma się znaleźć jedynie obecny wzór Małgosi, od którego zaczął się projekt.”
- **Zero przycisków „Zapisz”:** „wszystkie zmiany powinny się zapisywać automatycznie - bez dodatkowego przycisku zapisz.”
- **Brak dostępu dla konta spoza listy:** „użytkownik bez dostępu nie może jedynie zapisać ani odczytać nic z bazy” oraz „powinien zobaczyć jedynie informację, że nie [ma] dostępu i może do mnie napisać maila - zostaw mój adres” + przycisk **„Wyloguj”**.
- **Otwieranie rozpoczętego wzoru:** „Jeśli został rozpoczęty otwórz zakładkę instrukcję i przenieś się do pierwszego nierozpoczętego rzędu, w innym wypadku otwórz zakładkę Projekt”.

</specifics>

<deferred>
## Deferred Ideas

- **Historia zmian wzoru i cofanie zmian:** pełna historia zmian parametrów/postępu z możliwością wycofania zmian i poruszania się po historii — zgłoszone przez użytkownika jako osobna faza projektu (poza zakresem Fazy 5).

</deferred>

---

*Phase: 05-Wielowzorowość, Lista wzorów i automatyczny zapis w bazie*
*Context gathered: 2026-12-25*
