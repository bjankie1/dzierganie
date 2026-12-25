---
phase: 05-wielowzorowosc-i-lista-wzorow
plan: 01
subsystem: ui-and-domain
tags: [flutter, url_launcher, dart, access-control, domain-helpers, unit-tests]

# Dependency graph
requires:
  - phase: 04-provisioning-chmury-i-wdrozenie-live
    provides: "Istniejący projekt Flutter Web, zaudytowane reguły firestore.rules (5/5) oraz serwis AuthAllowlistService z kAdminEmailLower"
provides:
  - "Zależność url_launcher: ^6.3.3 (url_launcher_web: 2.4.3) w pubspec.yaml/pubspec.lock"
  - "Współdzielony widget UnauthorizedAccessPanel (compact i pełny) z obsługą isCheckingAccess, SelectableText, bezpiecznym mailto: i fallbackiem Clipboard"
  - "Stała kMaxPatternTitleLength (120), RaglanConfig.hasStructuralDifferenceFrom (z needleMm i ribNeedleMm), buildBoundedCopyTitle oraz findFirstIncompleteTarget"
  - "Fabryka createNeutralConfigForType dla GarmentType.cardigan, pullover i hat z zachowaniem builtInPresets"
  - "Testy jednostkowe w test/raglan_engine_test.dart potwierdzające 7/7 niezmienników, zero skróconego zapisu i kontrakty helperów Fazy 5"
affects:
  - 05-02-PLAN.md
  - 05-03-PLAN.md

# Actuals (#2632) — estimateTokens (chars/4) over realized diff
actuals:
  tokens: 7546
  tasks: 3
  commits: 3
  plan_head_before: dc01cdabd5b9e32e927f7bd0e025d6db22b8b4ac
  plan_head_after: 4a5c6f08290d4b51b4222fdfb0509b89a0410fd8

# Tech tracking
tech-stack:
  added:
    - "url_launcher: ^6.3.3 (transitive url_launcher_web: 2.4.3, flutter.dev, is:wasm-ready)"
  patterns:
    - "Współdzielony UnauthorizedAccessPanel z fallbackiem Clipboard przy niedostępnym kliencie poczty i ścisłą skalą odstępów 4/8/16/24/32/48/64 oraz celami dotykowymi >= 48px"
    - "Porównanie strukturalne oparte o toJson() z jawnym zbiorem _nonStructuralKeys i tolerancją zmiennoprzecinkową 1e-6"
    - "Bezpieczne przycinanie bazy nazwy przed konkatenacją sufiksu ' (kopia)' w limicie 120 znaków"

key-files:
  created:
    - lib/ui/access_denied_panel.dart
  modified:
    - pubspec.yaml
    - pubspec.lock
    - lib/engine/raglan_models.dart
    - lib/engine/raglan_engine.dart
    - test/raglan_engine_test.dart

key-decisions:
  - "D-01: firestore.rules pozostawione bez zmian (git diff -- firestore.rules pusty)."
  - "D-03 / T-05-01: mailto URI tworzone wyłącznie ze stałej kAdminEmailLower = 'bartosz.jankiewicz@gmail.com' z automatycznym fallbackiem do Clipboard.setData i SnackBar."
  - "Open Question #1 (05-RESEARCH.md): needleMm i ribNeedleMm pozostają polami strukturalnymi w hasStructuralDifferenceFrom, ponieważ pojawiają się w tekstach instrukcji i zmiana drutów oznacza inną próbkę."
  - "D-04: Zachowano wszystkie 3 wpisy builtInPresets (wife_turquoise_cardigan, cable_pullover, raglan_hat) bez modyfikacji."

patterns-established:
  - "Kontrakt UnauthorizedAccessPanel: klucze access_denied_mailto_btn, access_denied_copy_email_btn, access_denied_signout_btn, access_denied_recheck_btn gotowe pod testy phase5_flows_test.dart i integrację w 05-02."
  - "Kontrakt record-returning findFirstIncompleteTarget: ({String section, int? rowNumber, int index, bool allDone}) pod auto-scroll w TabStepsView (05-02)."

requirements-completed:
  - PAT-01
  - PAT-02
  - PAT-04
  - PAT-05

coverage:
  - id: D1
    description: "Zależność url_launcher: ^6.3.3 dodana do pubspec.yaml/pubspec.lock oraz nowy widget UnauthorizedAccessPanel (compact i pełny) zgodny z 05-UI-SPEC.md"
    requirement: PAT-05
    verification:
      - kind: other
        ref: "/opt/flutter/bin/flutter analyze"
        status: pass
    human_judgment: true
    rationale: "Integracja wizualna w 4 widokach i zachowanie linku mailto:/fallbacku w przeglądarce wymagają weryfikacji w 05-02/05-03 oraz checkpointu live."
  - id: D2
    description: "Funkcja createNeutralConfigForType dla cardigan, pullover i hat z zachowaniem builtInPresets — 7/7 niezmienników i zero skróconego zapisu"
    requirement: PAT-01
    verification:
      - kind: unit
        ref: "test/raglan_engine_test.dart#createNeutralConfigForType (D-04, D-09)"
        status: pass
    human_judgment: false
  - id: D3
    description: "Metoda RaglanConfig.hasStructuralDifferenceFrom ignoruje metadane/kolory/zapas motków i wykrywa zmiany konstrukcyjne (w tym needleMm i ribNeedleMm)"
    requirement: PAT-04
    verification:
      - kind: unit
        ref: "test/raglan_engine_test.dart#hasStructuralDifferenceFrom (D-06)"
        status: pass
    human_judgment: false
  - id: D4
    description: "Funkcja buildBoundedCopyTitle zachowuje sufiks ' (kopia)' w limicie 120 znaków (w tym dla polskich znaków diakrytycznych)"
    requirement: PAT-04
    verification:
      - kind: unit
        ref: "test/raglan_engine_test.dart#buildBoundedCopyTitle (D-10)"
        status: pass
    human_judgment: false
  - id: D5
    description: "Funkcja findFirstIncompleteTarget wyznacza pierwszy nieukończony rząd w 'body'/'sleeves' lub allDone=true"
    requirement: PAT-02
    verification:
      - kind: unit
        ref: "test/raglan_engine_test.dart#findFirstIncompleteTarget (D-11)"
        status: pass
    human_judgment: false

# Metrics
duration: 4 min
completed: 2026-12-25
status: complete
---

# Phase 05 Plan 01: Fundament Fazy 5 (UnauthorizedAccessPanel, helpery domenowe i testy jednostkowe) Summary

**Dodano `url_launcher: ^6.3.3`, współdzielony widget `UnauthorizedAccessPanel` (z `mailto:` ze stałej `kAdminEmailLower` i fallbackiem schowka), czyste helpery domenowe (`hasStructuralDifferenceFrom`, `buildBoundedCopyTitle`, `findFirstIncompleteTarget`, `createNeutralConfigForType`) z zachowaniem `builtInPresets` oraz 11 nowych testów jednostkowych przechodzących 25/25 wraz z testami widgetowymi.**

## Performance

- **Duration:** 4 min (229 s)
- **Started:** 2026-12-25T21:43:41Z
- **Completed:** 2026-12-25T21:47:30Z
- **Tasks:** 3
- **Files modified:** 6 (1 created, 5 modified)
- **Actual diff size:** 816 insertions (`30 186` znaków ≈ `7 546` tokenów `chars/4` względem estymaty `34 000`)

## Accomplishments

- Zainstalowano oficjalny pakiet `url_launcher: ^6.3.3` (`url_launcher_web: 2.4.3`) bez importu tranzytywnego `package:web`.
- Utworzono `lib/ui/access_denied_panel.dart` z publicznym widgetem `UnauthorizedAccessPanel` (`compact: false` i `compact: true`) zgodnym z `05-UI-SPEC.md`: skala odstępów wyłącznie `{4, 8, 16, 24, 32, 48, 64}`, typografia `{12, 14, 16}` / `{w400, w700}`, ikona `StudioColors.amber` wyłącznie na elemencie ikonowym, link `mailto:` o podwyższonym kontraście (`StudioColors.tealDark` na jasnym motywie, `scheme.primary` na ciemnym), minimalne pola dotykowe `48×48px`, `SelectableText(kAdminEmailLower)`, fallback `Clipboard.setData` + `SnackBar` oraz klucze `access_denied_mailto_btn`, `access_denied_copy_email_btn`, `access_denied_signout_btn`, `access_denied_recheck_btn`.
- Rozszerzono `lib/engine/raglan_models.dart` o stałą `kMaxPatternTitleLength = 120`, prywatny zbiór `RaglanConfig._nonStructuralKeys` (z jawnym komentarzem, że `needleMm` i `ribNeedleMm` pozostają strukturalne), metodę `hasStructuralDifferenceFrom`, funkcję `buildBoundedCopyTitle` oraz record-returning `findFirstIncompleteTarget`.
- Rozszerzono `lib/engine/raglan_engine.dart` o `createNeutralConfigForType(GarmentType, {String? titlePl})` dla `cardigan`, `pullover` i `hat`, zachowując wszystkie 3 wpisy `builtInPresets` bez zmian (`D-04`).
- Dodano 4 grupy testowe (11 nowych testów) w `test/raglan_engine_test.dart` — wszystkie 3 neutralne konfiguracje przeszły `7/7` niezmienników i zero dopasowań `compressedNotationRe` (w korpusie i rękawach) bez potrzeby korygowania wymiarów domyślnych.
- Potwierdzono nienaruszony stan `firestore.rules` (`git diff -- firestore.rules` pusty, `D-01`).

## Task Commits

Każde zadanie zostało zatwierdzone atomowo na gałęzi `main` (`branching_strategy: "none"`, `use_worktrees: false`):

1. **Task 1 (tracer): Dodanie `url_launcher` i utworzenie współdzielonego `UnauthorizedAccessPanel`** — `9e49cdb` (`feat(05-01): add url_launcher and UnauthorizedAccessPanel`)
   - Bramka feedbacku tracera po commicie: `flutter analyze` → `No issues found! (16.8s)`, `TRACER GATE PASSED`.
2. **Task 2: Helpery domenowe (`D-06`, `D-09`, `D-10`, `D-11`) z zachowaniem `builtInPresets` (`D-04`)** — `c7c996e` (`feat(05-01): add Phase 5 domain helpers and neutral defaults`)
3. **Task 3: Testy jednostkowe helperów Fazy 5 i 3 neutralnych konfiguracji** — `4a5c6f0` (`test(05-01): add unit tests for Phase 5 helpers and neutral defaults`)

## Files Created/Modified

- `pubspec.yaml` — dodano `url_launcher: ^6.3.3` w sekcji `dependencies`.
- `pubspec.lock` — rozwiązano `url_launcher 6.3.3`, `url_launcher_web 2.4.3` oraz platformowe paczki `url_launcher_*`.
- `lib/ui/access_denied_panel.dart` — nowy współdzielony komponent `UnauthorizedAccessPanel` (wariant pełny i kompaktowy, spinner sprawdzania uprawnień, komunikat RAM, `SelectableText`, `mailto:` ze stałej `kAdminEmailLower`, fallback schowka, 4 wymagane klucze widgetowe i opcjonalny `onBack`).
- `lib/engine/raglan_models.dart` — dodano `kMaxPatternTitleLength`, `RaglanConfig._nonStructuralKeys`, `RaglanConfig.hasStructuralDifferenceFrom`, `buildBoundedCopyTitle` oraz `findFirstIncompleteTarget`.
- `lib/engine/raglan_engine.dart` — dodano `createNeutralConfigForType` z zachowaniem pełnej mapy `builtInPresets`.
- `test/raglan_engine_test.dart` — dodano 4 grupy testowe (11 testów) pokrywające `D-04`, `D-06`, `D-09`, `D-10`, `D-11`; wszystkie 10 dotychczasowych testów pozostało nietkniętych.

## Decisions Made

- **Wariant kompaktowy `UnauthorizedAccessPanel`:** w trybie `compact: true` zachowano krótki nagłówek `'Brak dostępu do bazy wzorów'` obok ikony `Icons.block_rounded` w kolorze `StudioColors.amber` oraz wyrównanie do lewej (`CrossAxisAlignment.start`), aby komunikat był jednoznaczny nad formularzem/instrukcją/asystentem.
- **Neutralne konfiguracje `createNeutralConfigForType`:** użyto dedykowanych `id` (`'new_cardigan'`, `'new_pullover'`, `'new_hat'`) niekolizyjnych z kluczami `builtInPresets`, `needleMm: 4.5` / `ribNeedleMm: 3.5` dla kardiganu i swetra (spójnie z `05-RESEARCH.md`), `mohairFuzz: 0.35` oraz parametrów czapki dopasowanych do estymacji motków i trybu `normalize`.
- **Kolejność Task 2 → Task 3:** plan `05-01-PLAN.md` ma poziom `type: execute` (nie `type: tdd`) i rozdziela implementację (Task 2: `raglan_models.dart`, `raglan_engine.dart`) od testów (Task 3: `test/raglan_engine_test.dart`); ponadto Dart `flutter_test` nie posiada adaptera RED evidence w `gsd_run check tdd-red-evidence`, więc wykonano atomowo Task 2, następnie Task 3 z pełną weryfikacją `flutter analyze && flutter test`.

## Deviations from Plan

None - plan executed exactly as written.

## Known Stubs

None — skan `TODO|FIXME|placeholder|coming soon|not available` w `lib/ui/access_denied_panel.dart`, `lib/engine/raglan_models.dart` i `lib/engine/raglan_engine.dart` nie wykrył żadnych stubów.

## Threat Flags

None — nie wprowadzono nowych endpointów sieciowych, ścieżek autoryzacji ani zmian w `firestore.rules`. Jedyny nowy punkt wyjścia (`mailto:` przez `url_launcher: ^6.3.3`) odpowiada istniejącemu wpisowi `T-05-01` / `T-05-SC` w planie.

## Verification Results

- `/opt/flutter/bin/flutter analyze` → `No issues found! (ran in 15.2s)`
- `/opt/flutter/bin/flutter test test/raglan_engine_test.dart test/widget_test.dart` → `00:13 +25: All tests passed!` (21 testów silnika + 4 testy widgetowe)
- `git diff -- firestore.rules` → pusty (`0` linii diffu w całym zakresie `dc01cda..4a5c6f0`)
- `! grep -rn "package:web/" lib/` → brak bezpośrednich importów `package:web`

## Issues Encountered

- `gsd-tools.cjs query git.base-branch --is-protected main` zwróciło `true` (ponieważ `git.allow_default_branch_commits` nie jest ustawione w `.planning/config.json`), jednak repozytorium jest skonfigurowane z `"branching_strategy": "none"` i `"use_worktrees": false`, a orkiestrator jawnie uruchomił egzekutor sekwencyjny na głównym drzewie roboczym (`SEQUENTIAL=true`). Wszystkie commity wykonano zgodnie z tym kontraktem bez `--no-verify` i bez pushowania do `origin`.

## User Setup Required

None - no external service configuration required.

## Next Phase Readiness

Plan `05-02` może bezpiecznie podpiąć:
- `UnauthorizedAccessPanel` do `PatternsListView`, `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView` (`D-02`, `D-03`),
- `hasStructuralDifferenceFrom` i `buildBoundedCopyTitle` do ochrony postępu `D-06` oraz duplikacji `D-10` w `StudioShell` i `PatternsListView`,
- `createNeutralConfigForType` do przebudowanego okna `+ Nowy wzór` (`D-09`),
- `findFirstIncompleteTarget` do inteligentnego otwierania i przewijania `TabStepsView` (`D-11`).

Brak blokerów. Nie wykonano `git push`.

## Self-Check: PASSED

Zweryfikowano przed aktualizacją `STATE.md` / `ROADMAP.md`:
- `lib/ui/access_denied_panel.dart` — FOUND
- `pubspec.yaml` (`url_launcher: ^6.3.3`) — FOUND
- `pubspec.lock` (`url_launcher 6.3.3`, `url_launcher_web 2.4.3`) — FOUND
- `lib/engine/raglan_models.dart` (`kMaxPatternTitleLength`, `hasStructuralDifferenceFrom`, `buildBoundedCopyTitle`, `findFirstIncompleteTarget`) — FOUND
- `lib/engine/raglan_engine.dart` (`createNeutralConfigForType`, `builtInPresets`) — FOUND
- `test/raglan_engine_test.dart` (21 testów silnika + 4 widgetowe = 25/25 passed) — FOUND
- Commity `9e49cdb`, `c7c996e`, `4a5c6f0` — obecne jako przodkowie `HEAD`
- `firestore.rules` — brak diffu (`0` linii)

---
*Phase: 05-wielowzorowosc-i-lista-wzorow*
*Completed: 2026-12-25*
