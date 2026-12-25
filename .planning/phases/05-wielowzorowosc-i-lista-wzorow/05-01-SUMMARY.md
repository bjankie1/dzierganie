# SUMMARY.md — Faza 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie

## Zrealizowane zmiany
- **Model i usługa synchronizacji ([cloud_projects_service.dart](file:///home/antigravity/pracownia_raglanu/lib/services/cloud_projects_service.dart)):**
  - `SavedCloudProject` rozszerzony o `createdAt`, `updatedAt`, `completedBodyCount`, `totalBodyCount`, `completedSleeveCount`, `totalSleeveCount`, `completedRowsCount` oraz `totalRowsCount`.
  - Dodane `CloudProjectsService.generatePatternId()` (`wzor_<timestamp>_<hex4>`), `docIdForCurrentUser(rawProjectId)` i `renameProject(...)`.
  - Pełna zgodność `titlePl` pomiędzy polem nadrzędnym a `configJson['titlePl']`, filtrowanie ukończonych rzędów względem faktycznie wyliczonych rzędów projektu, sortowanie malejąco po `updatedAt ?? createdAt`.
  - Bez żadnych zmian w [firestore.rules](file:///home/antigravity/pracownia_raglanu/firestore.rules) (ruleset `2691530c-93f5-4cfe-b3b4-8c9357b673d0` na `pracownia-raglanu-db`).
- **Dedykowany ekran „Lista wzorów” ([patterns_list_view.dart](file:///home/antigravity/pracownia_raglanu/lib/ui/patterns_list_view.dart)):**
  - Dla niezalogowanego użytkownika wyświetla czytelny komunikat wymagający logowania Google oraz przycisk **„Wróć do aktualnego wzoru”**.
  - Dla zalogowanego użytkownika pokazuje karty wszystkich wzorów: nazwę, typ wyrobu i próbkę, **datę utworzenia** (`dd.MM.yyyy, HH:mm`), **postęp (liczba skończonych rzędów / łączna liczba rzędów + pasek postępu)**, **datę ostatniej zmiany** oraz akcje **Otwórz**, **Zmień nazwę**, **Duplikuj**, **Usuń**, a także oznaczenie **„Ostatnio otwarty”**.
  - Dialogi tworzenia nowego wzoru (z wyborem bazy lub duplikacją bieżącego), zmiany nazwy oraz potwierdzenia usunięcia.
- **Usunięcie starego okna ([account_dialogs.dart](file:///home/antigravity/pracownia_raglanu/lib/ui/account_dialogs.dart)):**
  - Usunięto `showSavedProjectsDialog`, pozostawiając czyste `showAdminAllowlistDialog`.
- **Edycja nazwy i zarządzanie wzorami ([tab_setup.dart](file:///home/antigravity/pracownia_raglanu/lib/ui/tab_setup.dart), [tab_steps.dart](file:///home/antigravity/pracownia_raglanu/lib/ui/tab_steps.dart), [studio_shell.dart](file:///home/antigravity/pracownia_raglanu/lib/ui/studio_shell.dart)):**
  - Nowa karta **„Nazwa i zarządzanie wzorem”** z polem `_PatternTitleField` (bez skakania kursora), przyciskami **„+ Nowy wzór”** i **„Lista wzorów”** oraz statusem synchronizacji.
  - Automatyczny zapis (debounce `800 ms` dla parametrów/nazwy, `350 ms` dla postępu rzędów) i wymuszenie zapisu (`flush`) przed przejściem na listę, przełączeniem wzoru lub duplikacją.
  - Na starcie po zalogowaniu otwiera się ostatnio otwarty wzór użytkownika (`pracownia_last_project_<uid>` w `SharedPreferences` wyłącznie jako wskaźnik ID dla zalogowanego konta) lub najnowszy z bazy; puste konto zapisuje wzór startowy raz.
  - W trybie bez logowania **nic** nie zapisuje się do Firebase ani do `SharedPreferences` (można swobodnie tworzyć, nazywać i przeliczać wzory w pamięci).
  - Responsywny przycisk **„Lista wzorów” / „Wróć do wzoru”** w `AppBar` (`TextButton.icon` na `>= 640px`, `IconButton` na `< 640px`).

## Weryfikacja i wdrożenie (2026-12-25)
- `flutter analyze`: **0 problemów** (`7,8 s`)
- `flutter test`: **14/14 zaliczone** (10 testów silnika + formatowanie daty + desktop `1280×900` + mobile `390×844` + test gościa: zmiana nazwy, bramka logowania na liście wzorów, powrót i utworzenie nowego wzoru z `0` skończonych rzędów)
- `flutter build web --release`: **sukces** (`106,2 s`, `Wasm dry run succeeded.`)
- `firebase deploy --only hosting --project pracownia-raglanu-4827 --non-interactive`: **sukces** (`HTTP/2 200` na `https://pracownia-raglanu-4827.web.app`, `last-modified: Fri, 25 Dec 2026 19:41:24 GMT`)
