---
phase: 261226-aby-usun-nadmiarowe-zarzadzanie-lista-kont-z
plan: 01
subsystem: ui
tags: [flutter, admin-ui, verifier, firebase-hosting, widget-test]

requires:
  - phase: 05
    provides: "StudioShell AppBar with two global 'Lista uprawnionych kont' entries and TabVerifierAssistantView"
provides:
  - "TabVerifierAssistantView without redundant onOpenAdminAllowlist callback or 'Zarządzaj listą kont' IconButton"
  - "Widget test verifying admin allowlist button removal in Verifier tab while keeping both AppBar entries"
  - "Updated Firebase Hosting release on https://pracownia-raglanu-4827.web.app (HTTP 200)"
affects: [verifier-ui, admin-navigation, firebase-hosting]

actuals:
  tokens: 994
  tasks: 2
  commits: 1

plan_head_before: dbc1cdcc2b994d4b2ff13934a4e8b90643d848e6
plan_head_after: 5ea41797aaecf8eeeff38c34e6f0237f14b347b3

tech-stack:
  added: []
  patterns:
    - "Admin allowlist management lives exclusively in global AppBar navigation (IconButton + account PopupMenuButton)"

key-files:
  created: []
  modified:
    - lib/ui/tab_verifier_assistant.dart
    - lib/ui/studio_shell.dart
    - test/phase5_flows_test.dart

key-decisions:
  - "Zachowano oba globalne punkty wejścia 'Lista uprawnionych kont' w AppBar oraz funkcję _pickAndAnalyzePhoto i firestore.rules bez zmian."
  - "Zacommitowano wyłącznie 3 pliki kodu/testów na gałęzi main (5ea4179) zgodnie z ograniczeniami zadania wykonawczego, bez commitowania artefaktów .planning/ i bez git push."

patterns-established:
  - "Asystent Dziewiarski w zakładce Weryfikator nie zawiera przycisków administracyjnych — funkcje admina pozostają w globalnym AppBar."

requirements-completed:
  - QUICK-261226-aby

coverage:
  - id: D1
    description: "Dla administratora karta Asystenta Dziewiarskiego w zakładce Weryfikator nie renderuje przycisku 'Zarządzaj listą kont', a oba globalne wejścia 'Lista uprawnionych kont' w AppBar pozostają dostępne."
    requirement: QUICK-261226-aby
    verification:
      - kind: automated_ui
        ref: "test/phase5_flows_test.dart#admin sees no allowlist button inside verifier card while both AppBar entries remain"
        status: pass
      - kind: unit
        ref: "/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test"
        status: pass
    human_judgment: false
  - id: D2
    description: "Build produkcyjny web bez --dart-define zawiera pracownia-raglanu-db w build/web/firebase-config.json i jest wdrożony wyłącznie przez --only hosting na https://pracownia-raglanu-4827.web.app (HTTP 200), bez zmian w firestore.rules."
    requirement: QUICK-261226-aby
    verification:
      - kind: integration
        ref: "/opt/flutter/bin/flutter build web --release && grep -c pracownia-raglanu-db build/web/firebase-config.json && npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive && curl HTTP 200"
        status: pass
    human_judgment: false

duration: 4min
completed: 2026-12-26
status: complete
---

# Quick Task 261226-aby Summary

**Usunięto nadmiarowy przycisk `'Zarządzaj listą kont'` oraz callback `onOpenAdminAllowlist` z karty `Asystent Dziewiarski` w zakładce `Weryfikator`, zachowując oba globalne wejścia `'Lista uprawnionych kont'` w `AppBar`, dodając test widgetowy dla admina i wdrażając aktualizację wyłącznie na Firebase Hosting (`HTTP 200`).**

## Performance

- **Duration:** ~4 min
- **Started:** 2026-12-26T07:28:51Z
- **Completed:** 2026-12-26T07:32:23Z
- **Tasks:** 2/2
- **Files modified:** 3 (`lib/ui/tab_verifier_assistant.dart`, `lib/ui/studio_shell.dart`, `test/phase5_flows_test.dart`)

## Accomplishments

- Usunięto wymagany parametr konstruktora `onOpenAdminAllowlist`, pole `final VoidCallback onOpenAdminAllowlist` oraz warunkowy `trailing` `IconButton` z tooltipem `'Zarządzaj listą kont'` z `TabVerifierAssistantView` (`lib/ui/tab_verifier_assistant.dart`). Zachowano lokalną zmienną `auth`, funkcję `_pickAndAnalyzePhoto` i wszystkie importy.
- Usunięto argument `onOpenAdminAllowlist: _openAdminAllowlist` z wywołania `TabVerifierAssistantView` w `lib/ui/studio_shell.dart`, zachowując oba globalne punkty wejścia `'Lista uprawnionych kont'` w `AppBar` (`IconButton` w `AppBar.actions` oraz `PopupMenuItem` w menu konta).
- Zaktualizowano istniejący test zdjęcia AI i dodano nowy test widgetowy `'admin sees no allowlist button inside verifier card while both AppBar entries remain'` w `test/phase5_flows_test.dart`.
- Zweryfikowano `flutter analyze` (`No issues found!`, 1.7s) oraz `flutter test` (`44/44`, `All tests passed!`).
- Zbudowano świeży release bundle `build/web` bez `--dart-define` (89.2s, `Wasm dry run succeeded.`, `grep -c "pracownia-raglanu-db" build/web/firebase-config.json` = `2`), wdrożono wyłącznie Firebase Hosting (`--only hosting --project pracownia-raglanu-4827 --non-interactive`, 41 plików) i potwierdzono `HTTP 200` na `https://pracownia-raglanu-4827.web.app`.
- Potwierdzono brak jakichkolwiek zmian w `firestore.rules` (`git diff -- firestore.rules` i `git diff dbc1cdcc..5ea4179 -- firestore.rules` są puste).

## Task Commits

1. **Task 1: Usuń nadmiarowy przycisk i callback listy kont z TabVerifierAssistantView oraz dodaj test widgetowy dla admina** - `5ea4179` (`fix(quick-261226-aby): remove redundant allowlist button from verifier assistant`)
2. **Task 2: Build produkcyjny web i wdrożenie Firebase Hosting** - brak commita (artefakt `build/web` nie jest śledzony w gicie; wdrożenie live wykonane na `pracownia-raglanu-4827`).

_Artefakty dokumentacyjne (`.planning/quick/...`) celowo pozostawiono niezacommitowane do obsługi przez orkiestrator._

## Files Created/Modified

- `lib/ui/tab_verifier_assistant.dart` - usunięto parametr/pole `onOpenAdminAllowlist` oraz `trailing` `IconButton` `'Zarządzaj listą kont'` z `SectionCard(title: 'Asystent Dziewiarski', ...)`.
- `lib/ui/studio_shell.dart` - usunięto przekazywanie `onOpenAdminAllowlist: _openAdminAllowlist` do `TabVerifierAssistantView`.
- `test/phase5_flows_test.dart` - usunięto argument `onOpenAdminAllowlist: () {}` w teście zdjęcia AI i dodano test widgetowy weryfikujący brak `'Zarządzaj listą kont'` w zakładce `Weryfikator` oraz obecność obu wejść `'Lista uprawnionych kont'` w `AppBar` dla administratora.

## Verification Invariants

- `/opt/flutter/bin/flutter analyze`: `No issues found! (ran in 1.7s)`
- `/opt/flutter/bin/flutter test`: `All tests passed!` (`+44`, wcześniej 43 + 1 nowy test widgetowy)
- `git grep -c "Lista uprawnionych kont" lib/ui/studio_shell.dart`: `2`
- `git grep -n "onOpenAdminAllowlist" lib/ test/`: brak dopasowań (exit `1`)
- `git grep -n "Zarządzaj listą kont" lib/`: brak dopasowań (exit `1`)
- `git grep -n "Zarządzaj listą kont" test/`: wyłącznie asercja negatywna `expect(find.byTooltip('Zarządzaj listą kont'), findsNothing);` w `test/phase5_flows_test.dart:850`
- `_pickAndAnalyzePhoto`: nietknięte
- `grep -c "pracownia-raglanu-db" build/web/firebase-config.json`: `2`
- `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive`: `✔ Deploy complete!` (41 plików)
- `curl -sS -o /dev/null -w '%{http_code}' https://pracownia-raglanu-4827.web.app`: `200`
- `git diff -- firestore.rules` oraz `git diff dbc1cdcc..5ea4179 -- firestore.rules`: puste (0 bajtów)

## Decisions Made

- Zastosowano instrukcję orkiestratora nakazującą atomowy commit 3 plików kodu/testów na gałęzi `main` (`5ea4179`), przy jednoczesnym niecommitowaniu `.planning/` i niewykonywaniu `git push`.

## Deviations from Plan

- **Commit Task 1:** Tekst `261226-aby-PLAN.md` wspominał o braku `git commit`, natomiast nadrzędne ograniczenia zlecenia wykonawczego wymagały atomowego commita wyłącznie 3 plików kodu/testów na `main` (`5ea4179`, bez `.planning/` i bez `git push`).
- **Asercja `git grep -n "Zarządzaj listą kont" lib/ test/`:** W `lib/` występuje `0` dopasowań; jedyne trafienie w `test/` to wymagana przez sam plan asercja `findsNothing` w `test/phase5_flows_test.dart:850`.

## Issues Encountered

- `firebase-tools` wyświetlił standardowe ostrzeżenie o wygaszaniu autoryzacji przez `FIREBASE_TOKEN` (token nie był wypisywany ani logowany); wdrożenie zakończyło się sukcesem.

## User Setup Required

None - no external service configuration required.

## Self-Check: PASSED

- Pliki zmodyfikowane istnieją i są czyste w commicie `5ea4179`: `lib/ui/tab_verifier_assistant.dart`, `lib/ui/studio_shell.dart`, `test/phase5_flows_test.dart`.
- Commit `5ea4179` jest przodkiem `HEAD` (bieżący `HEAD` na gałęzi `main`).
- `firestore.rules` bez zmian względem `HEAD` i `dbc1cdcc`.
- `https://pracownia-raglanu-4827.web.app` odpowiada `HTTP 200`.

---
*Quick task: 261226-aby*
*Completed: 2026-12-26*
