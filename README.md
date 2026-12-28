# Pracownia Raglanu 3D

Aplikacja **Flutter Web / PWA** dla Małgosi do projektowania, normalizacji po próbce, wizualizacji 3D/2D oraz dziergania krok po kroku swetrów, kardiganów i czapek raglanowych bez skompresowanego zapisu i bez prucia.

- **Adres wdrożenia live:** https://pracownia-raglanu-4827.web.app
- **Projekt Firebase / GCP:** `pracownia-raglanu-4827` (region: `us-east1`)
- **Baza Cloud Firestore:** `pracownia-raglanu-db` (Enterprise, `us-east1`)
- **Autoryzacja i AI:** Google Sign-In + biała lista `allowed_users/{emailLower}` + Firebase App Check (reCAPTCHA Enterprise) + Firebase AI Logic (`gemini-4-hydrogen` z fallbackiem `gemini-3.8-flash`)

## Struktura repozytorium

- `lib/engine/` — deterministyczny silnik obliczeniowy w Dart (`raglan_models.dart`, `stitch_catalog.dart`, `raglan_engine.dart`)
- `lib/visualizer/` — interaktywna wizualizacja 3D (`garment_3d_view.dart`) oraz schemat krawiecki 2D (`schematic_2d_view.dart`)
- `lib/services/` — bootstrap Firebase, Auth/allowlist, Firestore CRUD dla wielu wzorów (`cloud_projects_service.dart`), asystent Gemini (`gemini_knitting_service.dart`)
- `lib/ui/` — responsywny interfejs po polsku (4 zakładki + ekran **Lista wzorów** `patterns_list_view.dart`)
- `firestore.rules` — reguły bezpieczeństwa Cloud Firestore (audyt **5/5**, 81/81 testów emulatora)
- `docs/badanie_wzorow_raglanowych.md` — pełny raport domenowy (konstrukcja raglanowa, kompensacje ściegów, reguły anty-„komin”, bezszwowe łączenie)
- `.planning/` — stan projektu **Open GSD v1.25** (`config.json`, `PROJECT.md`, `REQUIREMENTS.md`, `ROADMAP.md`, `STATE.md`, `phases/05-wielowzorowosc-i-lista-wzorow/`)

## Kontynuacja pracy w nowej rozmowie (Open GSD v1.25)

- **Aktualny stan:** Fazy **1–4** ukończone (`[x]` w `.planning/ROADMAP.md`). **Faza 5** (*Wielowzorowość, Lista wzorów i automatyczny zapis w bazie*) ma wdrożony wstępny prototyp na live, ale pozostaje otwarta (`.planning/STATE.md`: `status: discussing`) do czasu przejścia właściwego etapu dyskusji i ewentualnej korekty.
- **Pierwsza komenda w nowej rozmowie:** podłącz repozytorium `bjankie1/dzierganie` i uruchom:
  ```text
  /gsd-discuss-phase 5
  ```
- **Diagnostyka stanu GSD (opcjonalnie):** `/gsd-progress` lub `/gsd-health`.
- **Konfiguracja potoku:** `.planning/config.json` działa w trybie `mode: "interactive"` z `use_worktrees: false` i `hooks.workflow_guard: true` (dostosowane do zdalnych kontenerów Antigravity).

## Weryfikacja i wdrożenie

```bash
flutter analyze
flutter test
flutter build web --release
npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive
```

> **Uwaga:** wdrożenie na Firebase Hosting wymaga ustawionej zmiennej środowiskowej `FIREBASE_TOKEN` (nie umieszczaj tokenów ani kluczy serwisowych w repozytorium).
