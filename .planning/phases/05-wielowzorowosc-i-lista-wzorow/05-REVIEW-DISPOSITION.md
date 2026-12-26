---
phase: 05
review: 05-REVIEW.md
titles: json
findings:
  - id: CR-01
    severity: critical
    disposition: fixed
    title: "Utrata niezapisanych zmian przy zmianie wzoru lub wylogowaniu w trakcie aktywnego zapisu"
  - id: CR-02
    severity: critical
    disposition: fixed
    title: "Zamknięcie dialogu `D-07` kliknięciem w tło lub Escape cicho usuwa szkic gościa"
  - id: CR-03
    severity: critical
    disposition: fixed
    title: "Wartości `NaN` w `RaglanConfig.fromJson` i błędne typy w `mergePatch` powodują crash lub utratę konfiguracji"
  - id: CR-04
    severity: critical
    disposition: fixed
    title: "Bezpośrednia zmiana `uid` w `_onAuthChanged` nie resetuje RAM (ryzyko wycieku danych między kontami)"
  - id: WR-01
    severity: warning
    disposition: fixed
    title: "`_renameCloudPattern` omija serializację zapisu, a operacje asynchroniczne listy nie weryfikują aktualności sesji"
  - id: WR-02
    severity: warning
    disposition: fixed
    title: "Nieosiągalny kod zakończenia czapki (`bind_off`) dla `raglanStripSts` = 1 lub 2"
  - id: WR-03
    severity: warning
    disposition: fixed
    title: "Ujemna liczba oczek (`-4 prawych`) przy generowaniu dziurek dla wąskiej plisy"
  - id: WR-04
    severity: warning
    disposition: fixed
    title: "Impossible-state guard — zbędna pętla `while` w `_buildHatPattern`"
  - id: WR-05
    severity: warning
    disposition: fixed
    title: "Przycisk „Demo: przesunięty marker” zmienia niesąsiadujące sekcje i nie wyzwala diagnozy `shifted_marker`"
  - id: WR-06
    severity: warning
    disposition: fixed
    title: "Baner ukończenia całego wzoru pozostaje widoczny po odznaczeniu rzędu"
  - id: WR-07
    severity: warning
    disposition: fixed
    title: "Brak anulowania `_performAutoScroll` przy ręcznej zmianie sekcji lub filtrów"
  - id: WR-08
    severity: warning
    disposition: fixed
    title: "Przycisk „Wyzeruj postęp” natychmiast usuwa wszystkie ukończone rzędy bez potwierdzenia"
  - id: WR-09
    severity: warning
    disposition: fixed
    title: "Przycisk dodania zdjęcia odblokowuje się przed końcem `onApplyAiPatch` i brak walidacji rozmiaru/MIME pliku"
  - id: WR-10
    severity: warning
    disposition: fixed
    title: "Podwójne wysyłanie ostatniego pytania użytkownika i ucinanie najnowszych wiadomości historii czatu AI"
  - id: WR-11
    severity: warning
    disposition: fixed
    title: "Brak blokady podwójnego kliknięcia otwierającej zduplikowane dialogi CRUD"
  - id: WR-12
    severity: warning
    disposition: fixed
    title: "Przycinanie `titlePl` i sprawdzanie limitów po długości UTF-16 (`substring`) zamiast `runes` / UTF-8"
  - id: WR-13
    severity: warning
    disposition: fixed
    title: "Brak ograniczeń `min`/`max` w formularzu normalizacji wzoru i utrata precyzji 2 miejsc w `_NumField`"
  - id: WR-14
    severity: warning
    disposition: fixed
    title: "Nieobsłużone wyjątki `Clipboard.setData` w `UnauthorizedAccessPanel`"
  - id: IN-01
    severity: info
    disposition: fixed
    title: "Nieużywany getter `RaglanConfig.progressStorageKey`"
  - id: IN-02
    severity: info
    disposition: fixed
    title: "Brak przywracania pola po `blur` w `_PatternTitleField` i polach `deferCommit: false` oraz duplikacja `_NumField`/`_IntField`"
  - id: IN-03
    severity: info
    disposition: fixed
    title: "Cichy `catch (_)` w `CloudProjectsService.listProjects()` ukrywa uszkodzone dokumenty"
  - id: IN-04
    severity: info
    disposition: fixed
    title: "Przełączenie typu wyrobu na `GarmentType.hat` nie zeruje `_simulateKomin`"
  - id: IN-05
    severity: info
    disposition: fixed
    title: "Luka w pokryciu testów dla wyścigów `inFlight`, usuwania z aktywnym timerem i zamykania dialogu `D-07`"
open: 0
total: 23
recorded: 2026-12-26T07:10:23.409Z
---

# Phase 05: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| CR-01 | critical | fixed | 05-REVIEW-FIX.md |
| CR-02 | critical | fixed | 05-REVIEW-FIX.md |
| CR-03 | critical | fixed | 05-REVIEW-FIX.md |
| CR-04 | critical | fixed | 05-REVIEW-FIX.md |
| WR-01 | warning | fixed | 05-REVIEW-FIX.md |
| WR-02 | warning | fixed | 05-REVIEW-FIX.md |
| WR-03 | warning | fixed | 05-REVIEW-FIX.md |
| WR-04 | warning | fixed | 05-REVIEW-FIX.md |
| WR-05 | warning | fixed | 05-REVIEW-FIX.md |
| WR-06 | warning | fixed | 05-REVIEW-FIX.md |
| WR-07 | warning | fixed | 05-REVIEW-FIX.md |
| WR-08 | warning | fixed | 05-REVIEW-FIX.md |
| WR-09 | warning | fixed | 05-REVIEW-FIX.md |
| WR-10 | warning | fixed | 05-REVIEW-FIX.md |
| WR-11 | warning | fixed | 05-REVIEW-FIX.md |
| WR-12 | warning | fixed | 05-REVIEW-FIX.md |
| WR-13 | warning | fixed | 05-REVIEW-FIX.md |
| WR-14 | warning | fixed | 05-REVIEW-FIX.md |
| IN-01 | info | fixed | 05-REVIEW-FIX.md |
| IN-02 | info | fixed | 05-REVIEW-FIX.md |
| IN-03 | info | fixed | 05-REVIEW-FIX.md |
| IN-04 | info | fixed | 05-REVIEW-FIX.md |
| IN-05 | info | fixed | 05-REVIEW-FIX.md |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
Set `deferred` by hand and put the reason in the Source cell; both are preserved. A `|` in the reason is kept as prose and escaped on the next run.
