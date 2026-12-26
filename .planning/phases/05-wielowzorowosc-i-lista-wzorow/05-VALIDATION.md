---
phase: "05"
slug: "wielowzorowosc-i-lista-wzorow"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-25"
---

# Phase 05 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | `flutter_test` (SDK Flutter `3.50.0` / Dart `3.14.0`) |
| **Config file** | `analysis_options.yaml` (`include: package:flutter_lints/flutter.yaml`) |
| **Quick run command** | `/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test test/widget_test.dart` |
| **Full suite command** | `/opt/flutter/bin/flutter test` |
| **Estimated runtime** | ~42 seconds (unit ~2 s + widget/flows ~40 s) |

---

## Sampling Rate

- **Wave 1 (05-01):** `/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test test/raglan_engine_test.dart test/widget_test.dart`
- **Wave 2 (05-02):** w trakcie Task 1–2 kontrole strukturalne `grep` (bo kontrakty widoków spinają się z `StudioShell` dopiero w Task 3), w Task 3 `/opt/flutter/bin/flutter analyze && test -z "$(git diff -- firestore.rules)"` (suita `test/widget_test.dart` aktualizowana w Wave 3 Task 1 pod `D-04`/`D-09`)
- **Wave 3 (05-03):** `/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test` po Task 1; release build + Hosting deploy (~2 min, świadomie >30 s) w Task 2 przed `checkpoint:human-verify`
- **Before `/gsd-verify-work`:** Full suite must be green + `flutter build web --release` + live Hosting deploy & `checkpoint:human-verify`
- **Max feedback latency:** 30 seconds (unit/widget); release build/deploy w 05-03 Task 2 jest osobnym krokiem wdrożeniowym (>30 s)

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 05-01-01 | 01 | 1 | PAT-01 / D-04, D-09 | T-05-01, T-05-02 | `Uri(scheme: 'mailto', path: kAdminEmailLower)` tylko ze stałej; `buildBoundedCopyTitle` przycina przed sufiksem `(kopia)`; neutralne domyślne (`cardigan`/`pullover`/`hat`) i wzór Małgosi przechodzą 7/7 niezmienników | unit + widget | `/opt/flutter/bin/flutter test test/raglan_engine_test.dart test/widget_test.dart` | ✅ | ✅ green |
| 05-01-02 | 01 | 1 | PAT-01 / D-06 | — | `hasStructuralDifferenceFrom` wykrywa zmiany konstrukcyjne i ignoruje `id`/`titlePl`/kolory/`mohairFuzz`/zapas motków | unit | `/opt/flutter/bin/flutter test test/raglan_engine_test.dart` | ✅ | ✅ green |
| 05-02-01 | 02 | 2 | PAT-05 / D-01, D-02, D-03 | T-05-03, T-05-08 | Brak zapytań `knitting_projects` dla konta spoza `allowed_users`; `firestore.rules` nietknięte; jednolity `UnauthorizedAccessPanel` | widget (DI fake) + diff check | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ✅ | ✅ green |
| 05-02-02 | 02 | 2 | PAT-06 / D-08 | T-05-04 | Zero zapisów gościa w Firestore i `SharedPreferences`; `Wyloguj` czyści RAM (wzór, postęp, lista, czat AI, zdjęcie) | widget (DI fake) | `/opt/flutter/bin/flutter test test/widget_test.dart test/phase5_flows_test.dart` | ✅ | ✅ green |
| 05-02-03 | 02 | 2 | PAT-01, PAT-02 / D-06, D-07, D-11 | T-05-06 | Dialog 3-opcyjny ochrony postępu (`completedRowsCount > 0`), dialog szkicu gościa po zalogowaniu, otwarcie rozpoczętego wzoru na pierwszym nieukończonym rzędzie | widget (DI fake) | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ✅ | ✅ green |
| 05-02-04 | 02 | 2 | PAT-03, PAT-04 / D-05, D-10, D-12 | T-05-05, T-05-07 | Brak ręcznego zapisu, serializowany auto-save (`800 ms` / `350 ms` + flush), anulowanie timera przed usunięciem, `Duplikuj` z dialogiem nazwy i otwarciem kopii `0%`, build z `pracownia-raglanu-db` | widget (DI fake + fakeAsync) | `/opt/flutter/bin/flutter test test/phase5_flows_test.dart` | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

---

## Wave 0 Requirements

- [x] Aktualizacja `test/widget_test.dart` — linie `26`, `62` (`Gotowe projekty startowe`) oraz `128` (`Czapka raglanowa`) dopasować do `D-04` i `D-09`.
- [x] Opcjonalne DI w `StudioShell` (`authService`, `cloudService`, `geminiService`) do testowania przepływów bez live Firebase.
- [x] `test/phase5_flows_test.dart` + lekkie klasy `FakeAuthAllowlistService`, `FakeCloudProjectsService`, `FakeGeminiKnittingService` pokrywające `D-03`, `D-05`, `D-06`, `D-07`, `D-08`, `D-10`, `D-11`, `D-12` oraz `PAT-06`.
- [x] Nowe testy jednostkowe w `test/raglan_engine_test.dart` — `hasStructuralDifferenceFrom` (`D-06`), `buildBoundedCopyTitle` (`D-10`), 3 neutralne konfiguracje domyślne (`D-09`) i `findFirstIncompleteTarget` (`D-11`).

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Logowanie Google OAuth (`signInWithPopup`) i realny zapis/odczyt w bazie Firestore `pracownia-raglanu-db` | PAT-02, PAT-05, SC-6 | Wymaga live sesji Google i uruchomionego Firebase Hosting | Po `flutter build web --release` i `firebase deploy --only hosting` otwórz `https://pracownia-raglanu-4827.web.app`, zaloguj się uprawnionym kontem (oraz testowo kontem spoza `allowed_users`), zweryfikuj auto-save, `Lista wzorów`, `Duplikuj`, `Wyloguj` i powrót na pierwszy nieukończony rząd — **zatwierdzone (`approved`) 2026-12-26** |
| Otwarcie klienta poczty przez link `mailto:bartosz.jankiewicz@gmail.com` | D-03 | Zależy od przeglądarki / systemu OS użytkownika | Na ekranie braku dostępu kliknij `bartosz.jankiewicz@gmail.com` i sprawdź wywołanie klienta poczty lub skopiowanie adresu do schowka — **zatwierdzone (`approved`) 2026-12-26** |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references
- [x] No watch-mode flags
- [x] Feedback latency < 30s (unit/widget; full suite ~42 s across 36 tests)
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** validated 2026-12-26

## Validation Audit 2026-12-26

| Metric | Count |
|---|---|
| Gaps found | 0 |
| Resolved | 0 |
| Escalated | 0 |
