---
phase: "05"
slug: "wielowzorowosc-i-lista-wzorow"
status: draft
shadcn_initialized: false
preset: none
created: "2026-12-25"
---

# Phase 05 — UI Design Contract

> Wizualny i interakcyjny kontrakt Fazy 5 (**Wielowzorowość, Lista wzorów i automatyczny zapis w bazie**). Opracowany na podstawie istniejącego kodu (`lib/ui/studio_theme.dart`, `lib/ui/patterns_list_view.dart`, `lib/ui/tab_setup.dart`, `lib/ui/tab_steps.dart`, `lib/ui/tab_verifier_assistant.dart`, `lib/ui/studio_shell.dart`), decyzji użytkownika `D-01..D-12` (`05-CONTEXT.md`), `05-RESEARCH.md`, `05-PATTERNS.md` oraz planów `05-01-PLAN.md` i `05-02-PLAN.md`. Reguły `firestore.rules` (audyt **5/5**) pozostają nienaruszone (`D-01`).

---

## Design System

| Property | Value |
|----------|-------|
| Tool | none (aplikacja Flutter Web/PWA — brak shadcn) |
| Preset | not applicable |
| Component library | `material_ui` `1.14.0` (Flutter `3.50.0`, `useMaterial3: true`) + własne widgety w `lib/ui/` |
| Icon library | Material Icons (`uses-material-design: true` w `pubspec.yaml`; pomocniczo `cupertino_icons` `1.0.9` w `pubspec.lock`) |
| Font | Domyślny font systemowy Flutter Material 3 (`Roboto` / systemowy `sans-serif`; brak niestandardowego `fontFamily` w `buildStudioTheme`) |

> **Nowa zależność UI/UX (audyt `05-RESEARCH.md`):** `url_launcher: ^6.3.3` (wydawca `flutter.dev`, `is:wasm-ready`, `url_launcher_web: 2.4.3`) wyłącznie dla bezpiecznego linku `Uri(scheme: 'mailto', path: kAdminEmailLower)` w `UnauthorizedAccessPanel` (`D-03`) z fallbackiem `Clipboard.setData`.

---

## Component Inventory

Enumerated by `ls lib/ui/*.dart | wc -l` — 8 components — material_ui@1.14.0 — 2026-12-25.

> Wersja `material_ui@1.14.0` odczytana z `pubspec.lock` (nie z zakresu `^1.1.0` w `pubspec.yaml`). Liczba `8` obejmuje istniejące pliki Dart w `lib/ui/` (`account_dialogs.dart`, `patterns_list_view.dart`, `studio_shell.dart`, `studio_theme.dart`, `tab_setup.dart`, `tab_steps.dart`, `tab_verifier_assistant.dart`, `tab_visualizer.dart`). Nowy plik planowany w `05-01` (`lib/ui/access_denied_panel.dart`) nie istnieje jeszcze na dysku i jest oznaczony poniżej jako planowany. Tabela jest **niewyczerpującą** listą głównych komponentów fazowych — wykonawca może używać dowolnego standardowego widgetu Material 3 z `package:material_ui/material_ui.dart`.

| Component | Import path | Notes |
|-----------|-------------|-------|
| `SectionCard` | `lib/ui/studio_theme.dart` | Podstawowa karta sekcji (`BorderRadius.circular(16)`, `elevation: 0`, padding `16px`, ikona `20px` w kolorze `scheme.primary`). |
| `StudioColors`, `buildStudioTheme` | `lib/ui/studio_theme.dart` | Źródło prawdy dla palety jasnej/ciemnej, obramowań i stylu `CardThemeData` / `InputDecorationTheme` / `AppBarTheme`. |
| `StudioShell` | `lib/ui/studio_shell.dart` | Główny szkielet nawigacji (`AppBar`, `NavigationRail` / `NavigationBar`), orkiestrator sesji, debounced auto-save, `D-06`, `D-07`, `D-08`, `D-10`, `D-11`. |
| `PatternsListView` | `lib/ui/patterns_list_view.dart` | Ekran **Lista wzorów** (bez wyszukiwarki, filtrów i banera ręcznego zapisu `D-05`), `_PatternListCard`, pusty stan (`D-12`). |
| `showCreatePatternDialog`, `showRenamePatternDialog`, `showCopyPatternNameDialog`, `showDeletePatternConfirmDialog`, `showProgressConflictDialog`, `showGuestDraftOnSignInDialog` | `lib/ui/patterns_list_view.dart` | Dialogi modalne `AlertDialog` dla `D-06`, `D-07`, `D-09`, `D-10`, `D-12` (część dodawana w `05-02`). |
| `TabSetupView` (`_PatternTitleField`, `_NumField`, `_IntField`) | `lib/ui/tab_setup.dart` | Zakładka **Projekt** bez siatki presetów (`D-04`), z `deferCommit` dla strukturalnych pól liczbowych (`D-06`) i kompaktowym panelem `D-03`. |
| `TabStepsView` (`_BodyRowCard`, `_SleeveRowCard`) | `lib/ui/tab_steps.dart` | Zakładka **Instrukcja** (`CustomScrollView` + `SliverList.builder`), `openFocusToken` + auto-scroll do pierwszego nieukończonego rzędu (`D-11`), baner ukończenia całości, panel `D-03`. |
| `TabVerifierAssistantView` | `lib/ui/tab_verifier_assistant.dart` | Zakładka **Weryfikator** i Asystent AI; async `onApplyAiPatch` pod `D-06`, `activeProjectId` + reset `_sessionEpoch` (`D-08`), panel `D-03`. |
| `TabVisualizerView` | `lib/ui/tab_visualizer.dart` | Bez zmian wizualnych w Fazie 5; zmiana `RaglanLineStyle` deleguje do `StudioShell._requestConfigChange` (`D-06`). |
| `showAdminAllowlistDialog` | `lib/ui/account_dialogs.dart` | Dialog administratora (`allowed_users`), bez zmian kontraktu w Fazie 5. |
| `UnauthorizedAccessPanel` *(planowany w `05-01`)* | `lib/ui/access_denied_panel.dart` | Współdzielony widok stanu sprawdzania uprawnień (`isCheckingAccess`) i braku dostępu (`D-02`, `D-03`) w wariancie pełnym (`compact: false`) i kompaktowym (`compact: true`). |

---

## Spacing Scale

Declared values (wyłącznie wielokrotności `4px` dla nowych elementów Fazy 5):

| Token | Value | Usage |
|-------|-------|-------|
| `xs` | `4px` | Odstępy tytuł–podtytuł karty (`SizedBox(height: 4)`), drobne przerwy między elementami meta |
| `sm` | `8px` | Odstępy między przyciskami, `ChoiceChip`/`FilterChip` w `Wrap`, ikona–tekst |
| `md` | `16px` | Domyślny padding `SectionCard` i `_PatternListCard`, marginesy ekranu, odstępy między kartami w `TabSetupView` |
| `lg` | `24px` | Padding wewnętrzny kart stanu gościa / `UnauthorizedAccessPanel` (`compact: false`) / pustego stanu, dolny margines list `SliverPadding` |
| `xl` | `32px` | Większe przerwy między grupami sekcji i bufor nad dolnym brzegiem widoku |
| `2xl` | `48px` | Minimalny rozmiar celu dotykowego (`UX-02`: min. `48px` wysokości przycisków, `48×48px` dla `IconButton`) oraz miniatura zdjęcia w asystencie (`48×48px`) |
| `3xl` | `64px` | Odstępy na poziomie strony / rezerwa przewijania |

**Exceptions & istniejące wartości pomocnicze (spójne z `lib/ui/studio_theme.dart`):**
- Minimalne cele dotykowe **`48px`** (`UX-02`): wszystkie przyciski i kontrolki w `UnauthorizedAccessPanel`, dialogach `D-06`/`D-07`/`D-09`/`D-10`, akcjach kart na **Liście wzorów**, `IconButton` w `AppBar` oraz checkboxy/przyciski rzędów w `TabStepsView` zapewniają pole dotykowe `>= 48px` wysokości (i `>= 48×48px` dla przycisków wyłącznie ikonowych).
- Niemodyfikowane stałe legacy z istniejącego motywu (`lib/ui/studio_theme.dart`): `InputDecorationTheme.contentPadding` = `12px`, `SizedBox(height: 12)` między nagłówkiem `SectionCard` a treścią, zaokrąglenie kart `16px`, pól wejściowych `12px`, logo w `AppBar` `10px`, pigułek/odznak i paska postępu `999px`, wysokość `LinearProgressIndicator` `8px`.
- Stałe legacy (`12px` oraz drobne odstępy prototypu `6px`, `10px`, `14px`, `18px`, `20px`, `28px`) są ograniczone wyłącznie do niemodyfikowanego kodu dziedziczonego z `lib/ui/studio_theme.dart` oraz istniejących kart prototypu; wszystkie nowe komponenty i dialogi Fazy 5 używają wyłącznie skali `4/8/16/24/32/48/64px`.

### Responsive Breakpoints & Layout Rules

| Breakpoint | Source | Zachowanie układu |
|------------|--------|-------------------|
| `< 640px` (`isCompactBar`) | `lib/ui/studio_shell.dart:524` | Kompaktowy `AppBar`: przycisk `Lista wzorów` / `Wróć do wzoru` (`Key('appbar_patterns_list_btn')`) renderuje się jako `IconButton` (`48×48px`) z tooltipem. Wszystkie paski akcji, `ChoiceChip` i przyciski w dialogach oraz `UnauthorizedAccessPanel` używają `Wrap` — zero poziomego `RenderFlex overflow` na szerokości `390px` (`390×844`). |
| `< 768px` (telefon / wąskie okno) | `lib/ui/studio_shell.dart:523`, `UX-02` | Dolna nawigacja `NavigationBar` z 4 zakładkami (`Projekt`, `Podgląd 3D`, `Instrukcja`, `Weryfikator`), ukrywana gdy otwarty jest ekran **Lista wzorów** (`_showingPatternsList == true`). |
| `>= 768px` (tablet / desktop) | `lib/ui/studio_shell.dart:523` | Lewa szyna `NavigationRail` (`labelType: NavigationRailLabelType.all`) oddzielona `VerticalDivider(width: 1)` zamiast dolnego `NavigationBar`. |
| `>= 1020px` (`TabSetupView`) | `lib/ui/tab_setup.dart:72` | Układ dwukolumnowy (`flex: 7` lewa kolumna formularza, `flex: 4` prawa kolumna podsumowania na żywo, `maxWidth: 1320px`). Poniżej `1020px` pojedyncza kolumna: podsumowanie na górze, formularz pod spodem. |
| Kontenery pomocnicze | `patterns_list_view.dart`, `tab_steps.dart`, `tab_visualizer.dart`, `tab_verifier_assistant.dart` | Lista wzorów: `maxWidth: 1080px`; karta logowania gościa: `540px`; pełny `UnauthorizedAccessPanel`: `520px`; `TabStepsView`: `1080px`; `TabVisualizerView`: breakpoint `>= 1040px` (`maxWidth: 1380px`); `TabVerifierAssistantView`: breakpoint `>= 1060px` (`maxWidth: 1360px`). |
| Szerokości dialogów modalnych | `patterns_list_view.dart`, `account_dialogs.dart` | `_CreatePatternDialog`: `width: 460px`; `_RenamePatternDialog` / `showCopyPatternNameDialog`: `width: 420px`; dialogi `D-06` / `D-07`: `maxWidth: 460px` z `SingleChildScrollView` i `Wrap` / pionowym stosem akcji na `< 640px`. |

---

## Typography

Kontrakt dla nowych i modyfikowanych elementów Fazy 5 (**4 rozmiary, 2 wagi** zgodne z `ThemeData.useMaterial3: true` w `lib/ui/studio_theme.dart`):

| Role | Size | Weight | Line Height | Usage |
|------|------|--------|-------------|-------|
| Label | `12px` | `700` | `1.3` | Odznaka `Ostatnio otwarty`, licznik wzorów, etykiety `%` postępu, status auto-save, daty `Utworzono` / `Ostatnia zmiana`, etykiety pomocnicze `labelMedium` / `bodySmall` |
| Body | `14px` | `400` | `1.5` | Treść dialogów `D-06`/`D-07`/`D-09`/`D-10`, komunikaty `UnauthorizedAccessPanel`, opis pustego stanu i trybu gościa, pola tekstowe |
| Heading | `16px` | `700` | `1.2` | `titleMedium` w `SectionCard`, tytuły kart `_PatternListCard`, tytuły dialogów modalnych i nagłówka `UnauthorizedAccessPanel` (`compact: false`) |
| Display | `24px` | `700` | `1.2` | `headlineSmall` — główny nagłówek ekranu `Moje wzory` w `PatternsListView` |

> **Zgodność z istniejącym prototypem:** Nowe widgety i dialogi Fazy 5 (`UnauthorizedAccessPanel`, dialogi `D-06`/`D-07`/`D-09`/`D-10`, baner ukończenia całości) ściśle trzymają się kontraktu 4 rozmiarów (`12/14/16/24px`) i 2 wag (`400`/`700`). Historyczne nadpisania w `lib/ui/studio_shell.dart` i `lib/ui/patterns_list_view.dart` (`w500`, `w600`, `w800`, `11px`, `12.5px`, `13px`, `16.5px`, `height: 1.45`) pozostają bez zmian, aby uniknąć zbędnych przeróbek istniejącego kodu.

---

## Color

Dokładne wartości szesnastkowe z `lib/ui/studio_theme.dart` (`StudioColors` + `buildStudioTheme`) dla obu motywów (**jasnego i ciemnego**):

### Podział 60 / 30 / 10 (Light & Dark Theme)

| Role | Light Value | Dark Value | Usage |
|------|-------------|------------|-------|
| **Dominant (60%)** | `StudioColors.lightBg` `#F7F3EC` | `StudioColors.darkBg` `#10161F` | Tło `Scaffold`, tło zewnętrzne ekranów (oraz `background_color` w `web/manifest.json`) |
| **Secondary (30%)** | `StudioColors.lightSurface` `#FFFFFF` (ramka `lightBorder` `#E5DDD1`, pole `#FCF9F4`) | `StudioColors.darkSurface` `#182230` (ramka `darkBorder` `#2A3647`, pole `#121923`) | Karty `Card`/`SectionCard`, `AppBar`, dialogi `AlertDialog`, kontener kompaktowego `UnauthorizedAccessPanel`, wypełnienie pól `InputDecorationTheme` |
| **Accent (10%)** | `StudioColors.teal` `#1D8A8A` (ciemniejszy tekst linków: `tealDark` `#146666`) | `#4CC3C3` (`scheme.primary` w `buildStudioTheme(Brightness.dark)`) | Ściśle ograniczona lista elementów poniżej |
| **Destructive** | `StudioColors.crimson` `#D64545` | `StudioColors.crimson` `#D64545` | Wyłącznie akcje nieodwracalne / zerujące postęp oraz komunikaty błędów |

### Paleta semantyczna (`StudioColors` — stałe z `lib/ui/studio_theme.dart`)

| Token | Hex | Rola w Fazie 5 |
|-------|-----|----------------|
| `StudioColors.teal` | `#1D8A8A` | Główny akcent motywu jasnego (`theme_color` w `web/manifest.json`), logo, aktywne obramowania |
| `StudioColors.tealDark` | `#146666` | Ciemniejszy wariant akcentu do drobnych tekstów/linków na jasnym tle (wyższy kontrast AA) |
| `StudioColors.terracotta` | `#D6684E` | `ColorScheme.secondary` (np. alerty `crown_start`, akcent pomocniczy 3D — nieużywany jako przycisk Fazy 5) |
| `StudioColors.amber` | `#D97706` | Ikona stanu braku dostępu / oczekiwania na uprawnienia w `UnauthorizedAccessPanel` (`Icons.hourglass_top_rounded` / `Icons.block_rounded`) |
| `StudioColors.sage` | `#2A7F62` | Alerty domenowe ukończenia / potwierdzenia (`bind_off`, `cast_on`) |
| `StudioColors.slate` | `#365985` | Neutralny kolor domenowy (np. `sleeve_rest`) |
| `StudioColors.crimson` | `#D64545` | Przyciski destrukcyjne (`Usuń wzór` / karta: `Usuń`, `Zastosuj i wyzeruj postęp`) i teksty błędów |

**Accent reserved for:** (nigdy „wszystkie elementy interaktywne”!)
1. Logo pracowni w `AppBar` (`Container` `34×34px` z ikoną `Icons.checkroom`).
2. Obramowanie aktywnego wzoru (`Ostatnio otwarty`, grubość `1.8px`) i pigułka licznika wzorów obok nagłówka `Moje wzory` (`alpha: 0.14`).
3. Główne CTA ekranowe i dialogowe: `+ Nowy wzór`, `+ Utwórz pierwszy wzór`, `Utwórz wzór`, `Zapisz nazwę`, `Utwórz i otwórz kopię`, `Zaloguj przez Google`, `Sprawdź ponownie`, `Utwórz kopię i nałóż zmianę`.
4. Ikona w nagłówku `SectionCard`, obramowanie aktywnego fokusu pól (`1.6px`), pasek postępu `LinearProgressIndicator` (`minHeight: 8px`).
5. Wskaźnik aktywnej synchronizacji auto-save (`Icons.cloud_done_outlined` / `Icons.sync` w `TabSetupView` i `TabStepsView`) oraz baner ukończenia całości (`Wszystkie rzędy tego wzoru są ukończone.`).
6. Klikalny link / przycisk `mailto:` (`Key('access_denied_mailto_btn')`) w `UnauthorizedAccessPanel`.

**Uwagi kontrastu WCAG (zweryfikowane numerycznie):**
- `StudioColors.teal` `#1D8A8A` na `#FFFFFF`: `4.15:1` (spełnia AA dla dużego tekstu i komponentów UI `>= 3:1`); dla drobnego tekstu linków `12–14px` w motywie jasnym zalecany `StudioColors.tealDark` `#146666` (`6.73:1` na `#FFFFFF`, `6.08:1` na `#F7F3EC`).
- Dark `primary` `#4CC3C3` na `darkSurface` `#182230`: `7.56:1`, na `darkBg` `#10161F`: `8.56:1`.
- `StudioColors.amber` `#D97706` na `#FFFFFF`: `3.19:1` — używać **wyłącznie do ikon** (nie do drobnego tekstu na jasnym tle); na `darkSurface` `#182230`: `5.03:1`.
- `StudioColors.crimson` `#D64545` na `#FFFFFF`: `4.38:1` (biały tekst na tle `FilledButton` także `4.38:1`); na `darkSurface` `#182230`: `3.66:1` — na przyciskach destrukcyjnych stosować białą etykietę na tle `crimson` (`FilledButton.styleFrom(backgroundColor: StudioColors.crimson, foregroundColor: Colors.white)`).

---

## Copywriting Contract

W 100% po polsku (`UX-01`), ciepły i rzeczowy ton pracowni dziewiarskiej, bez technicznego żargonu chmurowego (np. nie używać w UI nazw kolekcji `knitting_projects` ani `allowed_users`).

### Kluczowe elementy szablonowe

| Element | Copy |
|---------|------|
| Primary CTA | `+ Nowy wzór` (ekran **Lista wzorów** i karta nazwy w **Projekt**) / `+ Utwórz pierwszy wzór` (pusty stan) |
| Empty state heading | `Nie masz jeszcze żadnych zapisanych wzorów` |
| Empty state body | `Utwórz swój pierwszy wzór przyciskiem „+ Utwórz pierwszy wzór”, aby zapisywać parametry i postęp rzędów automatycznie na tym koncie.` |
| Error state | `Nie udało się pobrać listy wzorów: {opis}. Odśwież listę lub sprawdź połączenie.` / `Nie udało się odświeżyć listy wzorów: {opis}. Sprawdź połączenie z internetem i kliknij „Odśwież listę”.` / Błąd uprawnień `permission-denied` z `CloudProjectsService`: `Nie można zapisać wzoru. Sprawdź, czy nazwa nie przekracza limitu długości (szczególnie przy polskich znakach), skróć ją lub skontaktuj się z administratorem (bartosz.jankiewicz@gmail.com).` |
| Destructive confirmation | **Usunięcie wzoru:** tytuł `Usunąć wzór?`, treść `Wzór „{titlePl}” oraz zapisany w nim postęp rzędów zostaną trwale usunięte z bazy.`, akcje: `Zachowaj wzór` / `Usuń wzór` (`StudioColors.crimson`; patrz nota zgodności poniżej dla starszej etykiety `Usuń`). **Zerowanie postępu (`D-06`):** `Zastosuj i wyzeruj postęp` (`StudioColors.crimson`). |

### Pełna tabela tekstów dla decyzji `D-03..D-12`

| Decyzja / Kontekst | Element / Klucz widgetu | Dokładny tekst PL |
|--------------------|-------------------------|-------------------|
| **D-03** (sprawdzanie) | Spinner `UnauthorizedAccessPanel` (`isCheckingAccess`) | `Sprawdzam uprawnienia konta...` |
| **D-03 / D-02** (brak dostępu) | Nagłówek (`compact: false`) | `Brak dostępu do bazy wzorów` |
| **D-03 / D-02** (brak dostępu) | Domyślna treść (gdy `authState.errorPl == null`) | `To konto Google nie znajduje się na liście uprawnionych do zapisu i odczytu w bazie. Kalkulator, podgląd 3D/2D, instrukcja krok po kroku i weryfikator oczek nadal działają w pamięci RAM — zablokowane są wyłącznie zapis i odczyt wzorów w bazie oraz Asystent AI.` |
| **D-03** (kontakt) | `SelectableText` + `Key('access_denied_mailto_btn')` | `bartosz.jankiewicz@gmail.com` / `Napisz do administratora (bartosz.jankiewicz@gmail.com)` |
| **D-03** (fallback schowka) | `Key('access_denied_copy_email_btn')` + `SnackBar` | `Kopiuj adres` / `Skopiowano adres e-mail: bartosz.jankiewicz@gmail.com` |
| **D-03** (akcje) | `Key('access_denied_signout_btn')`, `Key('access_denied_recheck_btn')`, `onBack` | `Wyloguj` / `Sprawdź ponownie` / `Wróć do aktualnego wzoru` |
| **D-04** (usunięcie presetów) | Sekcja `Gotowe projekty startowe` w `TabSetupView` | **USUNIĘTA** — jedyny wzór startowy aplikacji i pustego konta to `wife_turquoise_cardigan` (`Turkusowy kardigan w szachownicę 3×4 (wg beżowego swetra)`). |
| **D-05** (pełny auto-save) | Baner `Zapisz bieżący wzór w bazie` w `PatternsListView` | **USUNIĘTY** — brak jakichkolwiek ręcznych przycisków zapisu w całej aplikacji. |
| **D-05** (status `TabSetupView`) | Zapisywanie / uprawniony / gość | `Zapisywanie zmian w bazie...` / `Wszystkie parametry i postęp zapisują się automatycznie w bazie.` / `Tryb bez logowania — możesz swobodnie tworzyć wzór, ale nic nie zapisuje się do bazy.` |
| **D-05 / PAT-06** (status `TabStepsView`) | Zapisywanie / uprawniony / gość | `Zapisywanie zmian...` / `Postęp zapisywany automatycznie w bazie` / `Tryb bez logowania — postęp nie zapisuje się w bazie` |
| **D-06** (ochrona postępu) | `showProgressConflictDialog` (`completedRowsCount > 0`) | Tytuł: `Wzór ma już zapisany postęp` / Treść: `Ten wzór ma już ukończone rzędy ({completedRowsCount}). Zmiana parametru konstrukcyjnego wpłynie na obliczenia i kolejność rzędów. Wybierz, jak chcesz kontynuować:` |
| **D-06** (kopia) | `Key('d06_copy_btn')` + wynik | `Utwórz kopię i nałóż zmianę` → `Utworzono kopię „{copyTitle}” i nałożono zmianę.` |
| **D-06** (reset) | `Key('d06_reset_btn')` + wynik (`StudioColors.crimson`) | `Zastosuj i wyzeruj postęp` → `Zastosowano zmianę i wyzerowano postęp rzędów.` |
| **D-06** (zachowanie postępu / AI) | `Key('d06_cancel_btn')` + anulowany patch AI | `Zachowaj obecny wzór i postęp` (przywraca poprzednią wartość w polu) / `Anulowano zastosowanie odczytu ze zdjęcia.` |
| **D-07** (szkic gościa po logowaniu) | `showGuestDraftOnSignInDialog` (`_hasUnsavedGuestEdits == true` i niepuste konto) | Tytuł: `Masz niezapisany szkic z trybu gościa` / Treść: `Przed zalogowaniem zmieniono wzór „{draftTitle}”. Na Twoim koncie czeka już ostatni zapisany wzór „{lastAccountTitle}”. Wybierz, co chcesz otworzyć:` |
| **D-07** (zapisz szkic) | `Key('d07_save_draft_btn')` | `Zapisz bieżący szkic jako nowy wzór` |
| **D-07** (odrzuć szkic) | `Key('d07_discard_draft_btn')` | `Odrzuć szkic i otwórz ostatni wzór z konta` |
| **D-08** (wylogowanie) | Menu konta w `AppBar` i `UnauthorizedAccessPanel` | `Wyloguj` (czyści RAM do wzoru startowego `0` rzędów, listę wzorów, czat AI i podgląd zdjęcia) |
| **D-09** (nowy wzór) | `showCreatePatternDialog` (`Nowy wzór`) | Pole: `Nazwa wzoru` (`1..120` znaków); błędy: `Wpisz nazwę wzoru.` / `Nazwa może mieć maksymalnie 120 znaków.`; wybór `ChoiceChip`: `Kardigan` (`Nowy kardigan raglanowy`), `Sweter w okrążeniach` (`Nowy sweter w okrążeniach`), `Czapka` (`Nowa czapka raglanowa`), `Kopia bieżącego wzoru` (`buildBoundedCopyTitle(currentPatternTitle)`); akcje: `Wróć do listy` / `Utwórz wzór`. |
| **D-10** (duplikowanie) | `showCopyPatternNameDialog` | Tytuł: `Duplikuj wzór`; pole: `Nazwa kopii wzoru` (domyślnie `buildBoundedCopyTitle(initialTitle)`, zawsze zachowany sufiks ` (kopia)` w limicie `120` znaków); akcje: `Wróć bez kopiowania` / `Utwórz i otwórz kopię`. |
| **D-11** (wszystko ukończone) | Baner w nagłówku `TabStepsView` (`allDone == true`) | `Wszystkie rzędy tego wzoru są ukończone.` |
| **D-12** (lista wzorów) | Nagłówek, karta i akcje `PatternsListView` | `Moje wzory` + licznik, `+ Nowy wzór`, `Wróć do aktualnego wzoru`, tooltip `Odśwież listę`, odznaka `Ostatnio otwarty`, `Utworzono: {data}`, `Ostatnia zmiana: {data}` (fallback `Przed chwilą`), `Ukończone rzędy: {done} z {total}`, akcje: `Otwórz`, `Zmień nazwę`, `Duplikuj`, `Usuń`. |
| **D-12** (zmiana nazwy) | `showRenamePatternDialog` | Tytuł: `Zmień nazwę wzoru`; pole: `Nowa nazwa wzoru`; akcje: `Zachowaj obecną nazwę` / `Zapisz nazwę`. |
| **PAT-05 / PAT-06** (gość na liście) | Karta w `PatternsListView` (`!isSignedIn \|\| !cloudConfigured`) | Tytuł: `Lista wzorów — wymagane logowanie` / Treść: `Aby przeglądać i zapisywać wiele wzorów na swoim koncie, zaloguj się przez Google. Bez logowania kalkulator i instrukcja działają lokalnie w pamięci RAM bez zapisu.` / Akcje: `Zaloguj przez Google` / `Wróć do aktualnego wzoru`. |

> **Nota zgodności z `05-01-PLAN.md`, `05-02-PLAN.md` i istniejącym kodem:** Klucze widgetowe (`appbar_patterns_list_btn`, `access_denied_*`, `d06_copy_btn`, `d06_reset_btn`, `d06_cancel_btn`, `d07_save_draft_btn`, `d07_discard_draft_btn`) pozostają w pełni niezmienione. Plan `05-02-PLAN.md:159` zawiera jeszcze roboczą etykietę `'Anuluj'` dla `Key('d06_cancel_btn')`, a plany `05-01`/`05-02`/`05-03` oraz obecne `lib/ui/patterns_list_view.dart` i `lib/ui/studio_shell.dart` używają krótkich etykiet `'Otwórz'`, `'Duplikuj'`, `'Usuń'`, `'Wyloguj'` oraz napisu `'Postęp: {done} skończonych rzędów (z {total} rz.)'`. Asercje testowe w `05-03-PLAN.md` pozostają zgodne dzięki oparciu o stałe klucze widgetowe (`d06_cancel_btn` itd.) oraz zachowaniu krótkich etykiet kart/menu (`'Otwórz'`, `'Duplikuj'`, `'Wyloguj'`), natomiast w oknie potwierdzenia usunięcia (`Usuń wzór`), dialogu `D-06` (`Zachowaj obecny wzór i postęp`) i liczniku postępu (`Ukończone rzędy: {done} z {total}` — unikając błędu odmiany `1 skończonych rzędów`) stosować należy powyższe doprecyzowane teksty PL.

### Kontrakt `UnauthorizedAccessPanel` (`D-02`, `D-03`)

Współdzielony komponent `lib/ui/access_denied_panel.dart` zastępuje rozbieżne komunikaty w **4 miejscach**: `PatternsListView` (`compact: false`, z przyciskiem `onBack: 'Wróć do aktualnego wzoru'`), `TabSetupView` (`compact: true`), `TabStepsView` (`compact: true`) oraz `TabVerifierAssistantView` (`compact: true`).

1. **Kolejność strażników (obowiązkowa):**
   - `!authState.cloudConfigured` → komunikat o trybie lokalnym (nigdy `UnauthorizedAccessPanel`).
   - `!authState.isSignedIn` → komunikat trybu bez logowania / zachęta do logowania Google (nigdy `UnauthorizedAccessPanel`).
   - `authState.isCheckingAccess == true` → wyśrodkowany `CircularProgressIndicator` + `Sprawdzam uprawnienia konta...` (bez migania komunikatu błędu).
   - `authState.isSignedIn && !authState.isAuthorized && !authState.isCheckingAccess` → widok braku dostępu `UnauthorizedAccessPanel`.
2. **Zakaz mylącej kopii:** W stanie `isSignedIn && !isAuthorized` **nie wolno** wyświetlać napisu `'Tryb bez logowania…'` w żadnej z 4 powierzchni.
3. **Bezpieczeństwo `mailto:` (`T-05-01`):** `Uri(scheme: 'mailto', path: kAdminEmailLower)` konstruowane wyłącznie ze stałej `kAdminEmailLower = 'bartosz.jankiewicz@gmail.com'` (zero danych użytkownika). Jeśli `launchUrl` zwróci `false` lub rzuci wyjątek (np. brak klienta poczty), automatycznie kopiuje adres przez `Clipboard.setData` i wyświetla `SnackBar` `'Skopiowano adres e-mail: bartosz.jankiewicz@gmail.com'`.
4. **Elementy i klucze widgetowe (wymagane przez `05-03-PLAN.md`):**
   - `SelectableText('bartosz.jankiewicz@gmail.com')`
   - `Key('access_denied_mailto_btn')`: `'Napisz do administratora (bartosz.jankiewicz@gmail.com)'`
   - `Key('access_denied_copy_email_btn')`: `'Kopiuj adres'`
   - `Key('access_denied_signout_btn')`: `'Wyloguj'` (podpięty pod centralny `StudioShell._handleSignOut()`)
   - `Key('access_denied_recheck_btn')`: `'Sprawdź ponownie'`
   - Opcjonalnie w `PatternsListView`: `'Wróć do aktualnego wzoru'`
   - Wszystkie przyciski w `Wrap` z minimalnym polem dotykowym `>= 48px` (`UX-02`), bez przepełnienia przy `390px`.
5. **Dostępność funkcji w RAM (`D-02`):** Panel jasno informuje, że kalkulator, podgląd 3D/2D, instrukcja krok po kroku oraz weryfikator oczek pozostają w pełni dostępne w pamięci RAM — zablokowany jest wyłącznie odczyt/zapis w bazie oraz Asystent AI.

---

## Visuals

### Punkt skupienia i hierarchia wizualna

| Widok / Komponent | Punkt skupienia (Focal Point) | Hierarchia i układ |
|-------------------|-------------------------------|--------------------|
| `PatternsListView` | Nagłówek `Moje wzory` + przycisk `+ Nowy wzór`, a pod nim aktywna karta wzoru | Poziom 1: `Display` (`24px`, `700`) `Moje wzory` z pigułką licznika (`alpha: 0.14`) i głównym CTA `+ Nowy wzór` (oraz `IconButton` `Odśwież listę`). Poziom 2: wyróżniona karta aktywnego wzoru (`teal`/`#4CC3C3` `1.8px` + odznaka `Ostatnio otwarty`). Poziom 3: pozostałe karty posortowane malejąco po `updatedAt ?? createdAt` z paskiem postępu `8px` i akcjami w `Wrap`. W stanie pustym punktem skupienia jest pojedyncza wyśrodkowana karta z przyciskiem `+ Utwórz pierwszy wzór`. Bez wyszukiwarki, filtrów i banera ręcznego zapisu (`D-05`). |
| `TabSetupView` | Karta nazwy ze statusem auto-save i panel podsumowania wymiarów na żywo | Układ `>= 1020px`: lewa kolumna (`flex: 7`) — parametry konstrukcyjne bez siatki presetów (`D-04`); prawa kolumna (`flex: 4`) — podsumowanie oczek i wymiarów aktualizowane na żywo. Układ `< 1020px`: podsumowanie na górze jako natychmiastowy punkt skupienia, formularz pod spodem. W stanie braku dostępu kompaktowy `UnauthorizedAccessPanel` pojawia się nad formularzem, nie blokując kalkulatora w pamięci RAM (`D-02`). |
| `UnauthorizedAccessPanel` | Ikona stanu w kolorze `StudioColors.amber` + nagłówek `Brak dostępu do bazy wzorów` + kontakt `mailto:` | Wariant pełny (`compact: false`, `maxWidth: 520px`, `PatternsListView`): wyśrodkowana karta z ikoną `Icons.block_rounded` / `Icons.hourglass_top_rounded` (wyłącznie ikona w `amber`, nie drobny tekst), nagłówkiem `16px/700`, treścią o działaniu funkcji w RAM, wyróżnionym `SelectableText('bartosz.jankiewicz@gmail.com')` + `Key('access_denied_mailto_btn')` i grupą akcji w `Wrap` (`Kopiuj adres`, `Sprawdź ponownie`, `Wyloguj`, opcjonalnie `Wróć do aktualnego wzoru`). Wariant kompaktowy (`compact: true`, 3 zakładki): pojedyncza ramka nad treścią zakładki z tym samym zestawem kluczy `access_denied_*`. |

### Dostępność (`tooltip` i `Semantics`)

- **Przyciski ikonowe w `AppBar` (`lib/ui/studio_shell.dart`):** `Key('appbar_patterns_list_btn')` na `< 640px` renderuje się jako `IconButton` `48×48px` z `tooltip: _showingPatternsList ? 'Wróć do wzoru' : 'Lista wzorów'`; przełącznik motywu ma `tooltip: 'Tryb jasny'` / `'Tryb ciemny'`; przycisk panelu administratora ma `tooltip: 'Lista uprawnionych kont'`; `PopupMenuButton` konta ma `tooltip: auth.user?.email ?? 'Konto'`. Pomocnicze przyciski ikonowe w widokach (`PatternsListView`: `tooltip: 'Odśwież listę'`, `TabStepsView`: `tooltip: 'Wyzeruj postęp'`) zachowują opisowy `tooltip` i pole dotykowe `>= 48×48px`.
- **Checkboxy rzędów w `TabStepsView` (`_BodyRowCard`, `_SleeveRowCard`):** istniejące kontrolki `Checkbox` w `SizedBox(width: 28, height: 28)` nie mają jawnego `Semantics`. Kontrakt dostępności wymaga fallbacku etykiety czytnika ekranu: `Semantics(label: 'Oznacz rząd ${row.rowNumber} korpusu jako ukończony', checked: done)` (lub odpowiednio `'Oznacz okrążenie rękawa ${row.rowNumber} jako ukończone'`) oraz docelowego obszaru dotykowego `>= 48×48px` (`UX-02`).

---

## UI Considerations

> Pokrycie konkretnych stanów UI Fazy 5. Teksty błędów i pustych stanów zdefiniowano w `## Copywriting Contract` — poniżej opisano zachowanie stanowe i odwołania.

Applicable state considerations resolved: 10 covered, 3 backstop, 0 unresolved

| Category | Element(s) | Status | Resolution / Reason |
|----------|------------|--------|---------------------|
| `guest-mode` | `PatternsListView`, `TabSetupView`, `TabStepsView`, `TabVerifierAssistantView` (`PAT-06`) | ✅ covered | Niezalogowany użytkownik widzi komunikaty trybu bez logowania z `Copywriting Contract`, korzysta z kalkulatora/3D/instrukcji/weryfikatora w RAM i generuje **0** zapisów do Firestore oraz `SharedPreferences`. |
| `loading` (`checking-access`) | `UnauthorizedAccessPanel` we wszystkich 4 widokach (`D-03`) | ✅ covered | Gdy `authState.isCheckingAccess == true`, wyświetla `CircularProgressIndicator` i `'Sprawdzam uprawnienia konta...'` bez migania błędu uprawnień (w tym w `TabVerifierAssistantView`). |
| `error` (`unauthorized-signed-in`) | `UnauthorizedAccessPanel` we wszystkich 4 widokach (`D-02`, `D-03`) | ✅ covered | Gdy `isSignedIn && !isAuthorized && !isCheckingAccess`, wyświetla brak dostępu, `bartosz.jankiewicz@gmail.com` (`SelectableText`, `mailto:` + fallback `Clipboard`), `Wyloguj` i `Sprawdź ponownie`; brak mylącego napisu `'Tryb bez logowania'`; `listCalls == 0`, `saveCalls == 0`; kalkulator nadal działa w RAM. |
| `empty` | `PatternsListView` (`projects.isEmpty`, `D-12`) | ✅ covered | Pusta lista (w tym po usunięciu ostatniego wzoru) renderuje kartę pustego stanu z nagłówkiem i przyciskiem `+ Utwórz pierwszy wzór` z `Copywriting Contract`, a usunięcie aktywnego wzoru anuluje oczekujący timer zapisu. |
| `populated` (`one-many`) | `PatternsListView` (`_PatternListCard`, `D-12`) | ✅ covered | Karty posortowane malejąco po `updatedAt ?? createdAt` (fallback `'Przed chwilą'`), bez wyszukiwarki/filtrów, aktywny dokument oznaczony obramowaniem `teal` `1.8px` i odznaką `'Ostatnio otwarty'`; brak banera ręcznego zapisu (`D-05`). |
| `interaction` (`started-pattern-dialog`) | `showProgressConflictDialog` + `TabSetupView` `_NumField`/`_IntField` (`deferCommit`) + `TabVerifierAssistantView` (`D-06`) | ✅ covered | Przy `completedRowsCount > 0` zmiana strukturalna (w tym `needleMm`, `ribNeedleMm`, `onApplyAiPatch`) nie otwiera dialogu w trakcie wpisywania (commit na `onSubmitted` z `_focus.unfocus()` lub utracie fokusu) i wyświetla 3 przyciski (`d06_copy_btn`, `d06_reset_btn`, `d06_cancel_btn`); `titlePl`, kolory, `mohairFuzz` i motki nie wyzwalają dialogu; anulowanie AI wyświetla `'Anulowano zastosowanie odczytu ze zdjęcia.'`. |
| `interaction` (`guest-draft-on-signin`) | `showGuestDraftOnSignInDialog` (`D-07`) | ✅ covered | Przy logowaniu gościa z `_hasUnsavedGuestEdits == true` na konto mające już wzory pojawia się dialog z `d07_save_draft_btn` i `d07_discard_draft_btn`; na pustym koncie bieżący wzór zapisuje się automatycznie bez dialogu. |
| `partial` / `all-done` | `TabStepsView` (`openFocusToken`, `findFirstIncompleteTarget`, `D-11`) | ✅ covered | Otwarcie rozpoczętego wzoru przełącza na `Instrukcja`, resetuje filtry (`_phaseFilter = 'all'`, `_hideDone = false`), wybiera sekcję (`body`/`sleeves`) i przewija do pierwszego nieukończonego rzędu; przy `allDone == true` przewija na górę (`0.0`) i pokazuje baner `'Wszystkie rzędy tego wzoru są ukończone.'`. |
| `error` (`cloud-save-and-mailto`) | `CloudProjectsService` + `UnauthorizedAccessPanel` (`D-01`, `D-03`, `D-05`) | ✅ covered | Serializowana kolejka `_flushCloudSave` zapobiega wyścigom `createdAt`; błędy `permission-denied`/sieci prezentowane czytelnym polskim `SnackBar`em; niedostępny klient poczty przy `mailto:` automatycznie kopiuje `bartosz.jankiewicz@gmail.com` do schowka. |
| `session-reset` | `StudioShell._handleSignOut()` + utrata sesji (`D-08`) | ✅ covered | Wylogowanie (z `AppBar` lub `UnauthorizedAccessPanel`) oraz utrata sesji resetują RAM do `wife_turquoise_cardigan` (`0` rzędów), czyszczą listę wzorów, wracają na zakładkę `Projekt` i inkrementują `_sessionEpoch` (niszcząc czat AI, zdjęcie i `_actualSections`). |
| `long-text` | `buildBoundedCopyTitle`, `_CreatePatternDialog`, `_RenamePatternDialog`, `showCopyPatternNameDialog` (`D-09`, `D-10`) | 🧪 backstop | Weryfikacja wizualna/testowa tytułu długości `120` znaków z polskimi znakami (`ą ć ę ł ń ó ś ź ż`): brak utraty sufiksu `' (kopia)'`, poprawne zawijanie na karcie `_PatternListCard` przy `390×844` i `ellipsis` w `AppBar`. |
| `overflow` | Wszystkie dialogi, `_PatternListCard`, `UnauthorizedAccessPanel` przy `< 640px` (`390×844`, `UX-02`) | 🧪 backstop | Weryfikacja renderowania na viewportcie `390×844` (brak `RenderFlex overflow`, wszystkie cele dotykowe `>= 48px`, `NavigationBar` poniżej `768px`, `NavigationRail` od `768px`, 2 kolumny w `TabSetupView` od `1020px`). |
| `theming` | `buildStudioTheme(Brightness.light)` i `Brightness.dark` | 🧪 backstop | Weryfikacja wizualna obu motywów na `PatternsListView`, `UnauthorizedAccessPanel`, dialogach `D-06`/`D-07`/`D-09`/`D-10` i banerze ukończenia w `TabStepsView` (czytelność `crimson`, `amber`, `teal` / `#4CC3C3` i ramek). |

<!-- Status vocabulary:
     ✅ covered   → a plain truth string lifted into must_haves.truths
     🧪 backstop  → a flat scalar { statement, verification: backstop }
     ⚠ unresolved → an explicit planner assumption -->

---

## Registry Safety

Nie dotyczy — projekt Flutter/Dart (`Tool: none`, brak rejestrów `shadcn` / bloków zewnętrznych npm).

| Registry | Blocks Used | Safety Gate |
|----------|-------------|-------------|
| shadcn official | none (projekt Flutter/Dart) | not required |
| `pub.dev` (`url_launcher: ^6.3.3`) | Oficjalny pakiet `flutter.dev` do `mailto:` (`D-03`) + tranzytywny `url_launcher_web: 2.4.3` | zweryfikowano przez API pub.dev w `05-RESEARCH.md` (`11,555,722` pobrań/30d, `150/160` pkt, `is:wasm-ready`, werdykt `[OK]`) — 2026-12-25 |

---

## Checker Sign-Off

- [ ] Dimension 1 Copywriting: PASS
- [ ] Dimension 2 Visuals: PASS
- [ ] Dimension 3 Color: PASS
- [ ] Dimension 4 Typography: PASS
- [ ] Dimension 5 Spacing: PASS
- [ ] Dimension 6 Registry Safety: PASS
- [ ] Dimension 7 Inventory Provenance: PASS

**Approval:** pending
