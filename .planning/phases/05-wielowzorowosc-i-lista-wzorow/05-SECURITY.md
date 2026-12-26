---
phase: "05"
slug: "wielowzorowosc-i-lista-wzorow"
status: verified
# threats_open = count of OPEN threats at or above workflow.security_block_on severity (the blocking gate)
threats_open: 0
asvs_level: 1
created: "2026-12-26"
---

# Phase 05 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| UI (`UnauthorizedAccessPanel`) → system / przeglądarka (`mailto:`) | Zewnętrzne wywołanie URI przez `url_launcher` z ekranu braku dostępu | Stały adres administratora `kAdminEmailLower` (zero danych użytkownika) |
| Dane wejściowe tytułu → `buildBoundedCopyTitle` → model / Firestore | Przycinanie nazwy kopii do limitu `120` znaków zgodnie z `firestore.rules` | Tytuł wzoru (`String`, 1–120 znaków) |
| Zalogowane konto spoza `allowed_users` → `CloudProjectsService` / `knitting_projects` | Użytkownik z ważnym tokenem Google, ale bez uprawnień do odczytu/zapisu w bazie (`D-01`, `D-02`, `D-03`) | Token auth, zapytania Firestore (blokowane w UI i po stronie reguł) |
| Wspólne urządzenie: sesja zalogowana → wylogowanie / utrata sesji | Pozostawienie wzoru, listy wzorów, czatu AI lub zdjęcia w pamięci RAM ujawniłoby dane kolejnej osobie (`D-08`) | Stan sesji, lista wzorów, historia czatu AI, załączone zdjęcie |
| Asynchroniczne timery auto-save / `onApplyAiPatch` → `saveProject` / `deleteProject` | Nakładające się zapisy lub anulowany patch AI nie mogą naruszyć `createdAt`, wskrzesić usuniętego dokumentu ani wyzerować postępu (`D-05`, `D-06`, `D-12`) | Dokument projektu Firestore, licznik ukończonych rzędów |
| Parametry budowania → `build/web/firebase-config.json` → klient Web | Błędne `--dart-define` skierowałoby klienta do bazy `(default)` zamiast `pracownia-raglanu-db` | Konfiguracja Firebase Web |
| Pipeline deployu → projekt produkcyjny `pracownia-raglanu-4827` | Przypadkowy deploy lub modyfikacja `firestore.rules` naruszyłyby `D-01` i audyt `5/5` | Plik `firestore.rules`, artefakty `build/web/` |
| Pub.dev / npm CLI (`url_launcher`, `firebase-tools`) | Łańcuch dostaw zależności runtime oraz zewnętrznego CLI deployu | Pakiet Dart / narzędzie CLI |
| Zmienna środowiskowa `FIREBASE_TOKEN` → terminal / logi | Wyciek tokena w logach dałby dostęp do deployu projektu | Token autoryzacyjny Firebase CLI |

---

## Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-05-01 | Tampering | `lib/ui/access_denied_panel.dart` (`mailto:`) | medium | mitigate | `Uri(scheme: 'mailto', path: kAdminEmailLower)` korzysta wyłącznie ze stałej `bartosz.jankiewicz@gmail.com` (zero danych użytkownika); błąd lub `false` z `launchUrl` uruchamia fallback `Clipboard.setData` + `SnackBar` (commit `9e49cdb`). | closed |
| T-05-02 | Tampering | `lib/engine/raglan_models.dart` (`buildBoundedCopyTitle`) | low | mitigate | Przycinanie bazy nazwy przed sufiksem `' (kopia)'` w limicie `kMaxPatternTitleLength = 120`, pokryte testami jednostkowymi polskich znaków diakrytycznych w `test/raglan_engine_test.dart` (commity `c7c996e`, `4a5c6f0`). | closed |
| T-05-03 | Elevation of Privilege | `lib/services/cloud_projects_service.dart`, `StudioShell`, `PatternsListView` | high | mitigate | `firestore.rules` (audyt `5/5`) nietknięte (`git diff -- firestore.rules` pusty); `StudioShell` nie wywołuje `listProjects()`/`saveProject()` gdy `!_cloudService.canSync`; wszystkie 4 widoki pokazują `UnauthorizedAccessPanel`; potwierdzone w `test/phase5_flows_test.dart` (commity `c479641`, `f6e32ae`, `0481eb4`, `eeb5372`). | closed |
| T-05-04 | Information Disclosure | `lib/ui/studio_shell.dart`, `lib/ui/tab_verifier_assistant.dart` | high | mitigate | `_handleSignOut()` i utrata sesji wywołują `_resetSessionToGuestStarter()` resetujący konfigurację, postęp (`0`), listę wzorów oraz inkrementujący `_sessionEpoch`, rotując `ValueKey` na `TabSetupView`, `TabStepsView` i `TabVerifierAssistantView` (`_chatHistory`, `_pendingImageBytes`, `_actualSections`); potwierdzone w `test/phase5_flows_test.dart` (commity `0481eb4`, `eeb5372`). | closed |
| T-05-05 | Tampering | `lib/ui/studio_shell.dart` (`_flushCloudSave`, `_deleteCloudPattern`), `lib/services/cloud_projects_service.dart` | medium | mitigate | Serializacja zapisów (`_activeSaveFuture` + `_pendingSaveAfterCurrent`, `maxConcurrentSaves == 1`) i anulowanie timera/oczekującego zapisu przed `deleteProject`; potwierdzone w `test/phase5_flows_test.dart` (commity `c479641`, `0481eb4`, `eeb5372`). | closed |
| T-05-06 | Tampering | `lib/ui/studio_shell.dart` (`_requestConfigChange`), `lib/ui/tab_setup.dart`, `lib/ui/tab_verifier_assistant.dart` | medium | mitigate | `hasStructuralDifferenceFrom` + `_isProgressDialogOpen` + `deferCommit` z pre-callback `_focus.unfocus()` + `await onApplyAiPatch` chronią postęp i eliminują fałszywy komunikat sukcesu po anulowaniu; potwierdzone w `test/phase5_flows_test.dart` (commity `f6e32ae`, `0481eb4`, `eeb5372`). | closed |
| T-05-07 | Tampering | `flutter build web --release` (`web/firebase-config.json` → `build/web/firebase-config.json`) | high | mitigate | Build wykonano bez flag `--dart-define`; obecność `pracownia-raglanu-db` potwierdzona zarówno w `web/firebase-config.json` (`2` trafienia), jak i w `build/web/firebase-config.json` (`2` trafienia). | closed |
| T-05-08 | Elevation of Privilege | `firebase deploy` / `firestore.rules` | high | mitigate | `git diff -- firestore.rules` jest pusty (`0` linii zmian); wdrożenie w Task 2 planu `05-03` użyło wyłącznie `--only hosting` (`HTTP 200`, `FIREBASE_TOKEN` nie był wypisywany). | closed |
| T-05-SC | Tampering | `pubspec.yaml` (`url_launcher: ^6.3.3`) oraz CLI deployu (`npx -y firebase-tools@latest`) | high | accept | `url_launcher: ^6.3.3` zweryfikowano jako `[OK]` (wydawca `flutter.dev`, `is:wasm-ready`, brak nowych zależności w `05-02`/`05-03`). `npx -y firebase-tools@latest` użyto wyłącznie poza runtime aplikacji Web podczas deployu zgodnie z `README.md:36`. | closed |

*Status: open · closed · open — below high threshold (non-blocking)*
*Severity: critical > high > medium > low — only open threats at or above workflow.security_block_on count toward threats_open*
*Disposition: mitigate (implementation required) · accept (documented risk) · transfer (third-party)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-05-01 | T-05-SC | `npx -y firebase-tools@latest` jest oficjalnym zewnętrznym narzędziem CLI wywoływanym wyłącznie w kroku deployu (`--only hosting`, zgodnie z `README.md:36`) i nie trafia do artefaktów runtime Flutter Web. | Plan `05-03` threat model / operator | 2026-12-26 |

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-26 | 9 | 9 | 0 | secure-phase (ASVS L1 short-circuit, `register_authored_at_plan_time: true`) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-26
