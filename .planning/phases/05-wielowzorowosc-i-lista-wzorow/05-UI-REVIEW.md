# Phase 05 — UI Review

**Audited:** 2026-12-26
**Baseline:** `05-UI-SPEC.md` (kontrakt projektowy Fazy 5, `status: draft`)
**Screenshots:** not captured (code-only audit — no dev server reached)
**Interaction captures:** off (`interaction_capture: false`; ustalenia interakcyjne pochodzą wyłącznie z analizy kodu)

---

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | 3/4 | Kontrakt PL z `05-UI-SPEC.md` i usunięcie `D-04`/`D-05` spełnione, ale surowe wyjątki `$e` wyciekają do komunikatów błędów, a etykiety logowania różnią się między ekranami. |
| 2. Visuals | 3/4 | Czytelna hierarchia, tooltipy w `AppBar` i nowe `Semantics` na checkboxach rzędów; podwójne `+ +` (`Icons.add` + `'+ '`) na 3 głównych CTA i brak etykiet dostępności na legacy przyciskach `-`/`+`. |
| 3. Color | 2/4 | Brak luźnych literałów `Color(0x...)` poza `studio_theme.dart`, lecz `StudioColors.teal` na drobnym tekście i ramkach (`3.27–4.15:1`), `StudioColors.amber` na małym tekście (`2.68–2.75:1`, wbrew spec), `crimson` (`3.66:1` ciemny / `4.38:1` biały-na-crimson) oraz `slate` (`2.23:1` ciemny) nie spełniają WCAG AA; brak testów dark mode. |
| 4. Typography | 3/4 | Wszystkie nowe widgety Fazy 5 (`UnauthorizedAccessPanel`, 5 dialogów, baner ukończenia) ściśle trzymają `12/14/16/24px` i `w400/w700`; drobne `w600` na zmodyfikowanych paskach statusu oraz odziedziczony dług (12 rozmiarów, 5 wag w plikach UI). |
| 5. Spacing | 3/4 | Nowe komponenty Fazy 5 ściśle przestrzegają skali `4/8/16/24/32/48/64px` i pól dotykowych `48×48px`; zaniżone cele dotykowe (`VisualDensity.compact`, liczniki `34×34px`, brak `minimumSize` na części przycisków) oraz odstępy `6px` w zmodyfikowanych paskach statusu. |
| 6. Experience Design | 2/4 | Solidna serializacja `_flushCloudSave`, `deferCommit`, reset `D-08` i fallback `mailto:`; jednak wszystkie błędy auto-save w tle są cicho połykane przy mylącej ikonie `cloud_done_outlined`, `Wyzeruj postęp` kasuje postęp bez potwierdzenia i zapisuje zmianę po `350 ms`, a kliknięcie tła w dialogu `D-07` cicho porzuca szkic gościa. |

**Overall: 16/24**

---

## Top 3 Priority Fixes

1. **Ciche połykanie błędów auto-save w tle i fałszywy wskaźnik `cloud_done_outlined` (`lib/ui/studio_shell.dart:325, 374`, `lib/ui/tab_setup.dart:138`, `lib/ui/tab_steps.dart:508`)** — jeśli zapis w tle się nie powiedzie (brak sieci, wygasła sesja, `permission-denied` przy nazwie bliskiej 120 polskich znaków), użytkowniczka nie otrzymuje żadnego komunikatu, a interfejs wraca do ikony chmurki z „ptaszkiem” i komunikatu o automatycznym zapisie — dodać w `StudioShell` stan `_lastSaveErrorPl` przekazywany do `TabSetupView` i `TabStepsView` (ikona błędu `Icons.cloud_off_outlined`, komunikat + przycisk ponowienia zapisu) oraz pokazywać `SnackBar` przy pierwszym niepowodzeniu także z timera debounce.
2. **Destrukcyjne `Wyzeruj postęp` bez potwierdzenia oraz ciche odrzucenie szkicu gościa przy kliknięciu tła w `D-07` (`lib/ui/tab_steps.dart:387-395`, `lib/ui/studio_shell.dart:508-515`, `lib/ui/patterns_list_view.dart:414-473`, `lib/ui/studio_shell.dart:252-260`)** — jedno przypadkowe dotknięcie ikony restartu czyści wszystkie ukończone rzędy i nadpisuje bazę po `350 ms`, a dotknięcie poza oknem `showGuestDraftOnSignInDialog` zwraca `null` i cicho usuwa szkic gościa — dodać dialog potwierdzenia (lub `SnackBar` z akcją `Cofnij` przed zapisem) dla `_resetProgress()` oraz ustawić `barrierDismissible: false` w `showGuestDraftOnSignInDialog` (i analogicznie `showProgressConflictDialog`, by zapobiegać niezamierzonym zamknięciom).
3. **Kontrast WCAG AA w motywach jasnym i ciemnym oraz brak testów dark mode (`lib/ui/patterns_list_view.dart:677, 725, 852, 890, 977`, `lib/ui/tab_setup.dart:142, 151`, `lib/ui/tab_steps.dart:512, 526, 617, 825, 888, 955`, `lib/ui/tab_verifier_assistant.dart:483, 615`, `lib/ui/studio_shell.dart:1006`)** — tekst osiąga `2.23–4.15:1` (poniżej `4.5:1` AA), a `StudioColors.amber` jest używany na małym tekście wbrew `05-UI-SPEC.md:135` — zastąpić `StudioColors.teal` na tekście/ramkach przez `isDark ? scheme.primary : StudioColors.tealDark`, używać `amber` wyłącznie na ikonach (lub wprowadzić ciemniejszy odcień tekstowy), poprawić kontrast `crimson`, `sage` i `slate` w trybie ciemnym oraz dodać testy widgetowe `Brightness.dark` i `390×844` dla ekranów Fazy 5 w `test/phase5_flows_test.dart`.

---

## Detailed Findings

### Pillar 1: Copywriting (3/4)

**Zgodne z `05-UI-SPEC.md`:**
- Usunięto całkowicie sekcję `Gotowe projekty startowe` (`D-04`) i baner `Zapisz bieżący wzór w bazie` (`D-05`) — `0` wystąpień w `lib/ui/`.
- Brak gołego `'Anuluj'` w `lib/ui/` (wszystkie dialogi Fazy 5 używają opisowych etykiet: `Zachowaj obecny wzór i postęp`, `Wróć do listy`, `Wróć bez kopiowania`, `Zachowaj obecną nazwę`, `Zachowaj wzór`).
- Teksty `UnauthorizedAccessPanel` (`lib/ui/access_denied_panel.dart:26-29, 36, 55, 75, 130, 149, 231, 240, 258, 265, 272`), dialogów `D-06`/`D-07`/`D-09`/`D-10`/`D-12` (`lib/ui/patterns_list_view.dart:110-513`), pustego stanu (`759, 768-769, 785`), licznika postępu `Ukończone rzędy: {done} z {total}` (`940`), banera ukończenia (`lib/ui/tab_steps.dart:448`), anulowanego patcha AI (`lib/ui/tab_verifier_assistant.dart:176`) oraz komunikatów statusu (`lib/ui/tab_setup.dart:107-110`, `lib/ui/tab_steps.dart:519-522`) są zgodne co do znaku z kontraktem.
- Brak wycieku nazw kolekcji `knitting_projects` i `allowed_users` w stringach UI.

**Niezgodności i ostrzeżenia:**
- **WARNING — Wyciek surowych wyjątków (`$e`) do tekstów UI:** wbrew `05-UI-SPEC.md:142` („bez technicznego żargonu chmurowego”) użytkowniczka może zobaczyć surowe komunikaty wyjątków Dart/Firebase:
  - `lib/ui/studio_shell.dart:269` — `'Nie udało się pobrać listy wzorów: $e. Odśwież listę lub sprawdź połączenie.'`
  - `lib/ui/studio_shell.dart:316` — `'Nie udało się odświeżyć listy wzorów: $e. Sprawdź połączenie z internetem i kliknij „Odśwież listę”.'`
  - `lib/services/cloud_projects_service.dart:250` — `'Nie udało się zapisać projektu: $e'`
  - `lib/services/cloud_projects_service.dart:286` — `'Nie udało się usunąć projektu: $e'`
  - `lib/ui/tab_verifier_assistant.dart:201` — `'Nie udało się wczytać zdjęcia: $e'`
  - **Naprawa:** mapować błędy sieci/timeout/uprawnień na przyjazne komunikaty PL, a szczegóły techniczne kierować wyłącznie do logu diagnostycznego.
- **WARNING — Niespójna etykieta CTA logowania:** `lib/ui/tab_setup.dart:187` wyświetla `'Zaloguj, aby zapisywać'`, `lib/ui/studio_shell.dart:1033` wyświetla `'Zaloguj'`, natomiast `lib/ui/patterns_list_view.dart:604`, `lib/ui/tab_verifier_assistant.dart:562` oraz `05-UI-SPEC.md:127, 181` deklarują `'Zaloguj przez Google'`.
  - **Naprawa:** ujednolicić etykietę w `TabSetupView` na `'Zaloguj przez Google'` (w wąskim `AppBar` krótkie `'Zaloguj'` jest akceptowalne).
- **WARNING — Różnica tekstu braku dostępu z `authState.errorPl`:** `lib/services/auth_allowlist_service.dart:132` zwraca `'To konto nie znajduje się jeszcze na liście zaproszonych użytkowników. Poproś administratora o dodanie adresu $emailLower.'`, co przesłania `_defaultDeniedPl` (`lib/ui/access_denied_panel.dart:108`) i nie wspomina w pierwszym zdaniu o „zapisie i odczycie w bazie” (uzupełnia to dopiero drugi akapit `_defaultRamNotePl`). Warto ujednolicić treść lub jawnie udokumentować ją w `05-UI-SPEC.md`.
- **WARNING — Drobna niespójność nazwy przycisku powrotu:** `lib/ui/studio_shell.dart:948, 972` używa `'Wróć do wzoru'` (zgodnie z tabelą tooltipów w spec `05-UI-SPEC.md:220`), podczas gdy `PatternsListView` i `UnauthorizedAccessPanel` używają `'Wróć do aktualnego wzoru'`.

### Pillar 2: Visuals (3/4)

*Uwaga: audyt wyłącznie na podstawie kodu źródłowego (brak zrzutów ekranu `desktop`/`tablet`/`mobile`).*

**Zgodne z `05-UI-SPEC.md`:**
- Wyraźne punkty skupienia: nagłówek `Moje wzory` z pigułką licznika i `+ Nowy wzór`, wyróżnienie aktywnej karty (`1.8px` + `Ostatnio otwarty`), dwukolumnowy `TabSetupView` od `>= 1020px` (podsumowanie na górze poniżej `1020px`), wyśrodkowany pełny `UnauthorizedAccessPanel` (`maxWidth: 520px`).
- Wszystkie przyciski ikonowe w `AppBar` (`lib/ui/studio_shell.dart:947, 977, 982, 995`), `PatternsListView:708` (`Odśwież listę`), `TabStepsView:388` (`Wyzeruj postęp`) i `TabVerifierAssistantView:528` (`Zarządzaj listą kont`) mają opisowy `tooltip`.
- Nowe etykiety `Semantics(label: ..., checked: done)` poprawnie otaczają checkboxy w `_BodyRowCard` (`lib/ui/tab_steps.dart:645-656`) i `_SleeveRowCard` (`lib/ui/tab_steps.dart:794-805`).
- Breakpointy `< 640px`, `< 768px`, `>= 1020px`, `>= 1060px` oraz `Wrap` w dialogach i panelach są zaimplementowane zgodnie z `05-UI-SPEC.md:71-80`.

**Niezgodności i ostrzeżenia:**
- **WARNING — Podwójny znak plus (`+ +`) na 3 głównych CTA:** połączenie `Icons.add` z dosłownym prefiksem `'+ '` w tekście renderuje wizualnie ikonę `+` tuż obok znaku `+`:
  - `lib/ui/patterns_list_view.dart:693-694` (`Icons.add` + `'+ Nowy wzór'`)
  - `lib/ui/patterns_list_view.dart:784-785` (`Icons.add` + `'+ Utwórz pierwszy wzór'`)
  - `lib/ui/tab_setup.dart:167-168` (`Icons.add` + `'+ Nowy wzór'`)
  - **Naprawa:** zachować `Icons.add` i usunąć znak `'+ '` z `Text(...)` (albo odwrotnie), aktualizując jednocześnie `05-UI-SPEC.md:148` i asercje tekstowe w testach.
- **WARNING — Brak `tooltip`/`Semantics` na legacy przyciskach wyłącznie ikonowych `-` i `+`:** `lib/ui/tab_verifier_assistant.dart:782-787` (`Icons.remove`) oraz `799-804` (`Icons.add`) w `_SectionCounterBox` nie mają etykiet dla czytników ekranu.
  - **Naprawa:** dodać `tooltip: 'Odejmij 1 oczko w sekcji $label'` / `'Dodaj 1 oczko w sekcji $label'`.
- **WARNING — Niespójny idiom szerokości w dialogach modalnych:** `lib/ui/patterns_list_view.dart:120-121` (`_CreatePatternDialog`) i `299-300` (`_RenamePatternDialog`) używają sztywnego `SizedBox(width: 460)` / `SizedBox(width: 420)`, podczas gdy `showProgressConflictDialog:344` i `showGuestDraftOnSignInDialog:426` używają elastycznego `ConstrainedBox(maxWidth: 460)`. W dodatku dialogi `D-06`/`D-07` umieszczają przyciski wewnątrz `content` zamiast `actions` (uzasadnione pionowym układem, ale niespójne z `showDeletePatternConfirmDialog`).
- **WARNING — Długa etykieta `mailto:` na ekranie `390px`:** w `lib/ui/access_denied_panel.dart:230-233` tekst `'Napisz do administratora (bartosz.jankiewicz@gmail.com)'` (55 znaków) wewnątrz `OutlinedButton.icon` w `Wrap` nie ma dodatkowego pionowego paddingu przy zawinięciu na 2–3 linie w wąskiej karcie `310px` (brak testu renderowania na `390×844` i brak zrzutów ekranu).

### Pillar 3: Color (2/4)

**Rozkład i liczby użycia:**
- Literały `Color(0x...)` poza `lib/ui/studio_theme.dart`: **0** (pełne użycie tokenów `StudioColors` / `ThemeData`).
- Wystąpienia `StudioColors.*` w 6 plikach UI Fazy 5: **68 łącznie** (`teal`: 22, `crimson`: 12, `sage`: 9, `amber`: 6, `darkBorder`: 3, `lightBorder`: 3, `terracotta`: 3, `tealDark`: 2, `slate`: 2, `zonePalette`: 2, `darkBg`: 1, `lightBg`: 1, `darkSurface`: 1, `lightSurface`: 1).
- Rozkład `StudioColors.teal`: `access_denied_panel.dart` (**0** — używa poprawnie `tealDark` / `scheme.primary`!), `patterns_list_view.dart` (9), `tab_steps.dart` (6), `studio_shell.dart` (3), `tab_setup.dart` (2), `tab_verifier_assistant.dart` (2).
- `lib/ui/access_denied_panel.dart` stosuje `StudioColors.amber` wyłącznie do ikon (`125, 145`) oraz `linkColor = isDark ? scheme.primary : StudioColors.tealDark` (`94`), osiągając kontrast **6.73:1** (light) i **7.56:1** (dark).

**Zmierzone naruszenia kontrastu WCAG AA i kontraktu `05-UI-SPEC.md:124-136`:**
- **WARNING — `StudioColors.teal` (`#1D8A8A`) na drobnym tekście i ramce w dark mode zamiast `tealDark` / `scheme.primary`:**
  - `lib/ui/patterns_list_view.dart:677` (licznik `12px/w700` na `teal@0.14`): **3.51:1** (light) / **3.27:1** (dark) — FAIL AA `4.5:1`.
  - `lib/ui/patterns_list_view.dart:890` (odznaka `Ostatnio otwarty`, `11px/w700` na `teal@0.14`): **3.51:1** (light) / **3.27:1** (dark) — FAIL AA `4.5:1`.
  - `lib/ui/patterns_list_view.dart:852` (ramka aktywnej karty w dark mode używa `#1D8A8A` zamiast `#4CC3C3`).
  - `lib/ui/tab_setup.dart:142, 151` (zmodyfikowany status auto-save `bodySmall` ~`12px`): **4.15:1** (light) / **3.86:1** (dark) — FAIL AA `4.5:1`.
  - `lib/ui/tab_steps.dart:512, 526` (status auto-save `bodySmall` ~`12px`): **4.15:1** (light) / **3.86:1** (dark) — mimo że `accentTextColor` (`isDark ? theme.colorScheme.primary : StudioColors.tealDark`) został już wyliczony w linii `264-266` i użyty tylko dla banera ukończenia (`443, 452`).
  - `lib/ui/tab_verifier_assistant.dart:615` (`_aiNotice`, `12.5px/w600`): **4.15:1** (light) / **3.86:1** (dark) — FAIL AA `4.5:1`.
  - `lib/ui/studio_shell.dart:1006` (inicjał w `CircleAvatar`, `12.5px/w800` na `teal@0.16`): **~3.4:1** (light) / **~3.2:1** (dark) — FAIL AA `4.5:1`.
- **WARNING — `StudioColors.amber` (`#D97706`) na drobnym tekście w trybie jasnym (wprost łamie `05-UI-SPEC.md:135` „używać wyłącznie do ikon”):**
  - `lib/ui/tab_verifier_assistant.dart:483` (`Pewność: ...`, `10.5px/w700` na `amber@0.16`): **2.68:1** — FAIL AA nawet dla dużych tekstów i UI `3.0:1`.
  - `lib/ui/tab_steps.dart:888` (`_AlertChip`, `11.5px/w700` na `amber@0.14`): **2.75:1** — FAIL AA tekst i UI.
  - `lib/ui/tab_steps.dart:955` (`_HighlightedInstructionText` dla tokenów `DS`/`GSR` na `amber@0.12`): `< 3.0:1` na jasnym tle.
- **WARNING — `StudioColors.crimson` (`#D64545`) poniżej `4.5:1`:**
  - `lib/ui/patterns_list_view.dart:725` (`errorPl`, `14px/w700`) i `977` (`Usuń` jako `TextButton.icon`): **4.38:1** (light) / **3.66:1** (dark) — FAIL AA `4.5:1`. `05-UI-SPEC.md:136` zaleca pełne przyciski z białą etykietą, a sam `white` na `#D64545` (`patterns_list_view.dart:377-378, 507-508`) nadal wynosi **4.38:1** (ciemniejszy `#B91C1C` lub `#C03636` przekroczyłby `5.6:1`).
- **WARNING — `StudioColors.slate` (`#365985`) i `StudioColors.sage` (`#2A7F62`) w dark mode (odziedziczone):**
  - `lib/ui/tab_steps.dart:617, 825`: `slate` na `darkSurface` `#182230` to tylko **2.23:1** (poważny błąd czytelności).
  - `lib/ui/tab_steps.dart:617, 689, 830`, `tab_setup.dart:981, 1091`, `tab_verifier_assistant.dart:275, 506`: `sage` na `#182230` to **3.29:1** (FAIL AA `4.5:1`).
- **WARNING — Rozszerzenie akcentu `teal` poza ścisłą listę 6 pozycji z `05-UI-SPEC.md:124-130`:** ikony w nagłówkach dialogów (`patterns_list_view.dart:106, 285`), ikona kłódki gościa (`576`) i pustego stanu (`755`) używają `StudioColors.teal` (drobne odstępstwo dekoracyjne).
- **WARNING — Zerowe pokrycie testami dark mode:** `grep` po `Brightness.dark` w `test/phase5_flows_test.dart` i `test/widget_test.dart` zwraca `0` trafień.

### Pillar 4: Typography (3/4)

**Rozkład w 6 plikach UI Fazy 5:**
- `fontSize` (12 unikalnych wartości): `10.5` (4), `11` (6), `11.5` (1), `12` (6), `12.5` (6), `12.8` (1), `13` (4), `13.5` (1), `14` (10), `15` (1), `16` (8), `16.5` (1).
- `FontWeight` (5 unikalnych wartości): `w400` (8), `w500` (2), `w600` (10), `w700` (29), `w800` (12).

**Zgodne z `05-UI-SPEC.md`:**
- `lib/ui/access_denied_panel.dart`: w 100% `{12, 14, 16}` i `{w400, w700}` z jawnymi `height: 1.2/1.3/1.5`.
- Nowe dialogi (`_CreatePatternDialog`, `_RenamePatternDialog`, `showProgressConflictDialog`, `showGuestDraftOnSignInDialog`, `showDeletePatternConfirmDialog`) oraz pusty stan w `lib/ui/patterns_list_view.dart:759-775`: w 100% `{12, 14, 16}` i `{w400, w700}`.
- Nagłówek `Moje wzory` (`patterns_list_view.dart:656`): `headlineSmall` (`24px`) / `w700`.

**Niezgodności i ostrzeżenia:**
- **WARNING — Pozostawione `FontWeight.w600` w zmodyfikowanych paskach statusu Fazy 5:** `lib/ui/tab_setup.dart:153` i `lib/ui/tab_steps.dart:524` (oraz `_aiNotice` `tab_verifier_assistant.dart:616`) używają `w600` zamiast kontraktowego `w400` lub `w700`.
- **WARNING — Brak jawnego `height` w banerze ukończenia (`tab_steps.dart:449-453`):** tekst `14px/w700` nie ustawia `height: 1.5` (w odróżnieniu od `access_denied_panel.dart` i dialogów).
- **WARNING — `_MetaDateText` (`patterns_list_view.dart:1006`) i legacy `10.5–16.5px`:** daty używają `12px/w400` zamiast `Label 12/w700` z tabeli `05-UI-SPEC.md:90`. Ponadto w plikach legacy pozostaje 12 różnych rozmiarów (w tym trudno czytelne `10.5px` w `tab_verifier_assistant.dart:400, 481, 762` i `tab_setup.dart:1067`) oraz `w800`/`w500` — zgodnie z notą `05-UI-SPEC.md:95` nie obciążają one jednak nadmiernie oceny Fazy 5.

### Pillar 5: Spacing (3/4)

**Analiza skali odstępów (`4/8/16/24/32/48/64px`):**
- `lib/ui/access_denied_panel.dart`: w 100% zgodny (`[4, 8, 16, 24, 32]`, brak wartości poza skalą; wszystkie przyciski `minimumSize: Size(48, 48)`).
- Nowe dialogi i pusty stan w `lib/ui/patterns_list_view.dart`: w 100% zgodne (`[8, 16, 24]`, wszystkie przyciski `minimumSize: Size(48, 48)`).
- Baner ukończenia w `lib/ui/tab_steps.dart:422-459`: zgodny (`[8, 16]`).
- Wartości poza skalą (odstępy/padding/gap) po plikach (głównie dziedziczone z prototypu per `05-UI-SPEC.md:69`): `patterns_list_view.dart` (`[3, 5, 6, 10, 12, 20]`), `tab_setup.dart` (`[2, 6, 7, 10, 12, 14]`), `tab_steps.dart` (`[2, 5, 6, 9, 10, 14]`), `tab_verifier_assistant.dart` (`[2, 6, 7, 10, 12, 14]`), `studio_shell.dart` (`[10]`).

**Niezgodności i ostrzeżenia:**
- **WARNING — Cele dotykowe `< 48px` (wbrew `UX-02` / `05-UI-SPEC.md:67`):**
  - `lib/ui/tab_steps.dart:374-386`: przyciski `Następny rząd` i `Lista wzorów` nie deklarują `minimumSize: const Size(48, 48)` (wysokość wizualna `40px` tuż obok `Wyzeruj postęp` `48×48px`).
  - `lib/ui/tab_steps.dart:715-717, 726-728`: `Pokaż w 3D` i `Sprawdź oczka` używają `VisualDensity.compact` (zmniejszając obszar dotykowy poniżej `48px`).
  - `lib/ui/tab_verifier_assistant.dart:324-326, 332-334`: przyciski Demo używają `VisualDensity.compact`.
  - `lib/ui/tab_verifier_assistant.dart:780-805`: przyciski `-`/`+` w `_SectionCounterBox` są sztywno ograniczone do **`34×34px`** (14px poniżej minimum `48px`).
  - `lib/ui/tab_setup.dart:713-755` (kafelki kolorów włóczki, wysokość ~`30px`) oraz `915-928` (`Model 3D` / `Instrukcja`) i `lib/ui/tab_verifier_assistant.dart:556, 576, 696` bez jawnego `minimumSize: Size(48, 48)`.
- **WARNING — Drobne odstępy `6px` w zmodyfikowanych wierszach statusu i odziedziczone karty:** `lib/ui/tab_setup.dart:145`, `lib/ui/tab_steps.dart:515` (`SizedBox(width: 6)` zamiast `8`), `lib/ui/patterns_list_view.dart:879` (`vertical: 3` na odznace `Ostatnio otwarty`) oraz `563` (`EdgeInsets.all(20)` na karcie gościa).

### Pillar 6: Experience Design (2/4)

**Mocne strony (zrealizowane w kodzie):**
- Pełna kolejność strażników dostępu we wszystkich 4 widokach (`!cloudConfigured` → `!isSignedIn` → `isCheckingAccess` → `UnauthorizedAccessPanel`).
- Stany ładowania (`isCheckingAccess`, `isLoading`, `isSavingCloud`, `_analyzingImage`, `_sendingChat` z blokadą przycisków).
- Puste stany (`patterns_list_view.dart:740-793`, `tab_steps.dart:539-550`).
- Serializowana kolejka zapisu `_flushCloudSave` (`_activeSaveFuture` + `_pendingSaveAfterCurrent`), `await _prefsFuture`, anulowanie timera przed `deleteProject`, `deferCommit` + `_focus.unfocus()` + `_suppressBlurCommit` dla `D-06`, asynchroniczne anulowanie `onApplyAiPatch` bez fałszywego komunikatu sukcesu, reset `_sessionEpoch` i `ValueKey` przy wylogowaniu (`D-08`) oraz fallback `mailto:` do `Clipboard.setData` (`access_denied_panel.dart:42-60`).
- Potwierdzenia destrukcyjne dla usuwania wzoru (`showDeletePatternConfirmDialog`) i konfliktu postępu (`showProgressConflictDialog`).

**Krytyczne luki i ostrzeżenia:**
- **WARNING (wysoki priorytet) — Ciche niepowodzenia wszystkich zapisów auto-save w tle i mylący stan sukcesu:** `lib/ui/studio_shell.dart:325` (timer debounce) oraz wywołania flush w liniach `163, 444, 519, 536, 589, 634` przekazują `showSnackOnError: false`. Ponieważ `studio_shell.dart:374` pokazuje `SnackBar` wyłącznie dla `currentShowError == true`, każdy błąd zwykłego zapisu (sieć, `permission-denied` przy nazwie bliskiej 120 znaków UTF-8 — ryzyko z założenia `PAT-01`) znika bez śladu, a `TabSetupView:109, 138` i `TabStepsView:508, 521` natychmiast ponownie wyświetlają `Icons.cloud_done_outlined` („zapisują się automatycznie w bazie”). Narusza to kontrakt `05-UI-SPEC.md:241`.
- **WARNING (wysoki priorytet) — Brak potwierdzenia i cofania dla destrukcyjnego `Wyzeruj postęp`:** `lib/ui/tab_steps.dart:387-395` natychmiast wywołuje `StudioShell._resetProgress()` (`lib/ui/studio_shell.dart:508-515`), czyszcząc cały postęp korpusu i rękawów i planując nadpisanie Firestore po `350 ms`. Przypadkowe dotknięcie na telefonie bezpowrotnie usuwa postęp robótki.
- **WARNING — Ciche porzucenie szkicu gościa przy kliknięciu tła w dialogu `D-07`:** `lib/ui/patterns_list_view.dart:414-473` pozostawia domyślne `barrierDismissible: true`, a `lib/ui/studio_shell.dart:252-260` traktuje `choice == null` tak samo jak `GuestDraftChoice.discardAndOpenLast`, bez ostrzeżenia kasując `_hasUnsavedGuestEdits`.
- **WARNING — Rozjazd stanu lokalnego i listy po błędzie zapisu w `copyAndApply`:** `lib/ui/studio_shell.dart:451-469` podmienia `_activeProjectId` i zeruje postęp lokalnie przed wynikiem `_flushCloudSave(showSnackOnError: true)`; przy błędzie nie ma banera „niezapisane zmiany” ani przycisku ponowienia zapisu (niezależnie od `SnackBar`a). Dodatkowo `studio_shell.dart:583` ustawia `_hasUnsavedGuestEdits = true` także dla zalogowanego użytkownika bez dostępu (niegroźne w obecnej logice bootstrapu, ale semantycznie nieścisłe).
- **WARNING — Brak komunikatu walidacji w polach `deferCommit`:** w `lib/ui/tab_setup.dart:1179-1191` (`_NumField`) i `1279-1291` (`_IntField`) wpisanie wartości spoza `[min, max]` lub błędnego tekstu powoduje cichy powrót do starej wartości w post-frame callbacku bez podpowiedzi zakresu (`helperText`/`errorText`).
- **WARNING — Brak globalnego `ErrorWidget.builder`:** `lib/main.dart:7-44` nie definiuje przyjaznej polskiej granicy błędów na wypadek nieoczekiwanego wyjątku renderowania.
- **WARNING — Nieprzetestowane stany `backstop` i status `05-UI-SPEC.md`:** w `test/phase5_flows_test.dart` brak testów dla 3 pozycji `backstop` z `05-UI-SPEC.md:243-245` (renderowanie 120-znakowego polskiego tytułu na karcie przy `390px`, overflow dialogów/kart/`UnauthorizedAccessPanel` na `390×844` oraz motyw `Brightness.dark`). Dodatkowo `05-UI-SPEC.md:4, 275` wciąż ma status `draft` / `Approval: pending`.

---

## Files Audited

- `lib/ui/access_denied_panel.dart`
- `lib/ui/patterns_list_view.dart`
- `lib/ui/tab_setup.dart`
- `lib/ui/tab_steps.dart`
- `lib/ui/tab_verifier_assistant.dart`
- `lib/ui/studio_shell.dart`
- `lib/ui/studio_theme.dart`
- `lib/main.dart` (kontrola granicy błędów i motywów)
- `lib/services/cloud_projects_service.dart` (kontrola mapowania błędów i komunikatów)
- `lib/services/auth_allowlist_service.dart` (kontrola `errorPl` i `kAdminEmailLower`)
- `test/phase5_flows_test.dart`, `test/widget_test.dart` (kontrola pokrycia `390×844`, dark mode i tytułów 120-znakowych)
