---
phase: 261226-aby-usun-nadmiarowe-zarzadzanie-lista-kont-z
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - lib/ui/tab_verifier_assistant.dart
  - lib/ui/studio_shell.dart
  - test/phase5_flows_test.dart
autonomous: true
requirements:
  - QUICK-261226-aby

estimate:
  tokens: 28000
  raw_tokens: 28000
  tasks: 2
  confidence: low

must_haves:
  truths:
    - "Dla administratora (auth.isAdmin == true) karta Asystenta Dziewiarskiego w zakładce Weryfikator nie renderuje przycisku ikonowego z tooltipem 'Zarządzaj listą kont'."
    - "Administrator nadal ma oba globalne punkty wejścia 'Lista uprawnionych kont' w AppBar (IconButton w AppBar.actions oraz pozycję menu konta PopupMenuButton)."
    - "Funkcja wgrywania zdjęcia (_pickAndAnalyzePhoto) w lib/ui/tab_verifier_assistant.dart oraz plik firestore.rules pozostają nietknięte."
    - "Aplikacja przechodzi flutter analyze (0 problemów), flutter test (wszystkie testy zaliczone), buduje się bez --dart-define z pracownia-raglanu-db w build/web/firebase-config.json i odpowiada HTTP 200 na https://pracownia-raglanu-4827.web.app."
  artifacts:
    - path: lib/ui/tab_verifier_assistant.dart
      provides: "TabVerifierAssistantView bez parametru/pola onOpenAdminAllowlist i bez nadmiarowego trailing IconButton w SectionCard"
    - path: lib/ui/studio_shell.dart
      provides: "Wywołanie TabVerifierAssistantView bez onOpenAdminAllowlist przy zachowaniu obu globalnych wejść Lista uprawnionych kont w AppBar"
    - path: test/phase5_flows_test.dart
      provides: "Zaktualizowane wywołanie TabVerifierAssistantView i test widgetowy weryfikujący brak 'Zarządzaj listą kont' w Weryfikatorze oraz obecność 'Lista uprawnionych kont' w AppBar dla admina"
  key_links:
    - from: lib/ui/studio_shell.dart
      to: lib/ui/tab_verifier_assistant.dart
      via: "Konstruktor TabVerifierAssistantView bez argumentu onOpenAdminAllowlist"
    - from: lib/ui/studio_shell.dart
      to: lib/ui/account_dialogs.dart
      via: "_openAdminAllowlist podpięte wyłącznie do globalnego IconButton i PopupMenuButton z etykietą 'Lista uprawnionych kont' w AppBar"
    - from: test/phase5_flows_test.dart
      to: lib/ui/studio_shell.dart
      via: "_wrapStudio z FakeAuthAllowlistService(isAdmin: true) przełączającym na zakładkę Weryfikator"
---

<objective>
Usunięcie nadmiarowego trzeciego punktu wejścia do zarządzania listą kont (przycisku ikonowego `'Zarządzaj listą kont'` oraz parametru/pola `onOpenAdminAllowlist`) z karty `Asystent Dziewiarski` w zakładce `Weryfikator`, przy pełnym zachowaniu dwóch globalnych wejść `'Lista uprawnionych kont'` w `AppBar`, pokryciu testem widgetowym oraz wdrożeniu wyłącznie Firebase Hosting (`--only hosting`).

Purpose: Uporządkowanie interfejsu administratora — funkcja administracyjna ma pozostać wyłącznie w globalnej nawigacji `AppBar`, nie zaś duplikować się w treści karty asystenta dziewiarskiego.
Output: Zaktualizowane `lib/ui/tab_verifier_assistant.dart`, `lib/ui/studio_shell.dart`, `test/phase5_flows_test.dart`, świeży build produkcyjny `build/web` i wdrożenie Firebase Hosting dla `pracownia-raglanu-4827` (bez `git commit`/`git push` i bez zmian w `firestore.rules`).
</objective>

<execution_context>
@~/.gemini/antigravity/gsd-core/workflows/execute-plan.md
@~/.gemini/antigravity/gsd-core/templates/summary.md
</execution_context>

<context>
@.planning/STATE.md
@lib/ui/tab_verifier_assistant.dart
@lib/ui/studio_shell.dart
@test/phase5_flows_test.dart
@firebase.json
</context>

<tasks>

<task type="auto" tdd="true">
  <name>Task 1: Usuń nadmiarowy przycisk i callback listy kont z TabVerifierAssistantView oraz dodaj test widgetowy dla admina</name>
  <files>lib/ui/tab_verifier_assistant.dart, lib/ui/studio_shell.dart, test/phase5_flows_test.dart</files>
  <behavior>
    - Test 1 (istniejący test zdjęcia AI w test/phase5_flows_test.dart): bezpośrednia konstrukcja TabVerifierAssistantView kompiluje się i przechodzi bez przekazywania onOpenAdminAllowlist.
    - Test 2 (nowy test widgetowy admina w test/phase5_flows_test.dart): dla zalogowanego administratora (FakeUser z kAdminEmailLower, AuthSessionState z isAdmin: true i isAuthorized: true) po otwarciu zakładki 'Weryfikator' w StudioShell tooltip 'Zarządzaj listą kont' nie występuje (findsNothing), natomiast wewnątrz AppBar nadal istnieje dokładnie jeden IconButton z tooltipem 'Lista uprawnionych kont' (findsOneWidget) oraz po otwarciu menu awatara (tooltip kAdminEmailLower) nadal widoczna jest pozycja 'Lista uprawnionych kont'.
  </behavior>
  <action>
    Wprowadź wyłącznie minimalne, chirurgiczne zmiany w trzech plikach (nie dotykaj `_pickAndAnalyzePhoto`, innych metod, `firestore.rules` ani żadnego innego pliku; nie wykonuj `git commit` ani `git push`):

    1. `lib/ui/tab_verifier_assistant.dart`:
       - Usuń wymagany parametr konstruktora `required this.onOpenAdminAllowlist,` (linia 23) z `TabVerifierAssistantView`.
       - Usuń pole `final VoidCallback onOpenAdminAllowlist;` (linia 36).
       - W `_buildAssistant` usuń cały argument `trailing:` z `SectionCard(title: 'Asystent Dziewiarski', ...)` (linie 559–565: warunkowy `IconButton` dla `auth.isAdmin` z `tooltip: 'Zarządzaj listą kont'`, `onPressed: widget.onOpenAdminAllowlist` oraz `Icons.admin_panel_settings_outlined`).
       - Zachowaj lokalną zmienną `final auth = widget.authService.state;` (nadal używana dla `!auth.cloudConfigured` w linii 566) oraz wszystkie importy (`Icons` nadal używane dla `Icons.auto_awesome_outlined`). Nie modyfikuj `_pickAndAnalyzePhoto` ani żadnej innej logiki.

    2. `lib/ui/studio_shell.dart`:
       - W wywołaniu `TabVerifierAssistantView(...)` (linie 937–948) usuń wyłącznie argument `onOpenAdminAllowlist: _openAdminAllowlist,` (linia 946).
       - Pozostaw bez zmian oba globalne punkty wejścia administratora w `AppBar`: `IconButton(tooltip: 'Lista uprawnionych kont', onPressed: _openAdminAllowlist, icon: const Icon(Icons.admin_panel_settings_outlined))` w `AppBar.actions` (linie 1063–1068) oraz `PopupMenuItem(value: 'admin', child: Text('Lista uprawnionych kont'))` w `PopupMenuButton` awatara konta (linie 1107–1111). Metoda `_openAdminAllowlist` pozostaje używana w obu miejscach.

    3. `test/phase5_flows_test.dart`:
       - W istniejącym teście `'async AI photo patch returning null shows cancellation notice without chat success entry'` usuń argument `onOpenAdminAllowlist: () {},` z konstruktora `TabVerifierAssistantView(...)` (linia 805).
       - Bezpośrednio po tym teście (po linii 828, w tej samej grupie testów) dodaj skupiony `testWidgets`, który: wywołuje `_setViewport(tester)`, tworzy `FakeUser(uid: 'admin-1', email: kAdminEmailLower)`, `FakeAuthAllowlistService(initialState: AuthSessionState(cloudConfigured: true, user: adminUser, isAdmin: true, isAuthorized: true))` i `FakeCloudProjectsService(authService: auth)`, renderuje `_wrapStudio(auth: auth, cloud: cloud)`, wywołuje `_pumpSteps(tester, count: 6)`, przechodzi na zakładkę `Weryfikator` (`await tester.tap(find.text('Weryfikator')); await _pumpSteps(tester, count: 4);`), a następnie asercjami potwierdza, że:
         - `find.byTooltip('Zarządzaj listą kont')` daje `findsNothing`,
         - `find.descendant(of: find.byType(AppBar), matching: find.byTooltip('Lista uprawnionych kont'))` daje `findsOneWidget`,
         - po stuknięciu w `find.byTooltip(kAdminEmailLower)` i `_pumpSteps(tester, count: 4)` `find.text('Lista uprawnionych kont')` daje `findsOneWidget`.
       - Zachowaj wszystkie istniejące testy i helpery bez zmian. Nie uruchamiaj `git commit`.
  </action>
  <verify>
    <automated>/opt/flutter/bin/flutter analyze && /opt/flutter/bin/flutter test</automated>
  </verify>
  <done>
    Usunięto `onOpenAdminAllowlist` oraz przycisk `Zarządzaj listą kont` z `lib/ui/tab_verifier_assistant.dart`, usunięto przekazanie callbacku z `lib/ui/studio_shell.dart` przy zachowaniu obu globalnych wejść `Lista uprawnionych kont` w `AppBar`, zaktualizowano `test/phase5_flows_test.dart` i dodano test widgetowy admina; `/opt/flutter/bin/flutter analyze` zwraca `0` problemów, a `/opt/flutter/bin/flutter test` kończy się komunikatem `All tests passed!`.
  </done>
</task>

<task type="auto">
  <name>Task 2: Zbuduj produkcyjny web bundle i wdróż wyłącznie Firebase Hosting</name>
  <files>build/web/firebase-config.json</files>
  <action>
    Po przejściu Task 1 uruchom w katalogu głównym repozytorium sekwencję buildu i wdrożenia (NIE przekazuj żadnych flag `--dart-define`, NIE edytuj i NIE wdrażaj `firestore.rules`, NIE wypisuj/loguj/echo wartości `$FIREBASE_TOKEN`, NIE wykonuj `git commit` ani `git push`):

    1. Wykonaj build produkcyjny: `/opt/flutter/bin/flutter build web --release` (bez `--dart-define`).
    2. Sprawdź, że wygenerowany `build/web/firebase-config.json` zawiera nazwę bazy `pracownia-raglanu-db` (np. `grep -c "pracownia-raglanu-db" build/web/firebase-config.json` >= 1).
    3. Wdróż wyłącznie Hosting na projekt `pracownia-raglanu-4827` poleceniem `npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive` (CLI automatycznie używa poświadczeń już wyeksportowanych w środowisku; nigdy nie wypisuj zmiennej środowiskowej tokena).
    4. Zweryfikuj, że `https://pracownia-raglanu-4827.web.app` odpowiada kodem `HTTP 200`, oraz że `git diff -- firestore.rules` jest całkowicie pusty.
  </action>
  <verify>
    <automated>/opt/flutter/bin/flutter build web --release && grep -q "pracownia-raglanu-db" build/web/firebase-config.json && npx -y firebase-tools@latest deploy --only hosting --project pracownia-raglanu-4827 --non-interactive && test "$(curl -sS -o /dev/null -w '%{http_code}' https://pracownia-raglanu-4827.web.app)" = "200" && test -z "$(git diff -- firestore.rules)"</automated>
  </verify>
  <done>
    Build produkcyjny `build/web` zakończył się sukcesem bez `--dart-define`, `build/web/firebase-config.json` zawiera `pracownia-raglanu-db`, Hosting został wdrożony na `pracownia-raglanu-4827` wyłącznie z `--only hosting`, live URL `https://pracownia-raglanu-4827.web.app` zwraca `HTTP 200`, a `git diff -- firestore.rules` jest pusty.
  </done>
</task>

</tasks>

<threat_model>
## Trust Boundaries

| Boundary | Description |
|----------|-------------|
| UI Navigation → Admin Allowlist Dialog | Przycisk administracyjny jest ukryty dla `auth.isAdmin == false` i otwiera dialog `_openAdminAllowlist`; właściwa autoryzacja jest wymuszana przez `firestore.rules` i sprawdzanie `auth.isAdmin` w `AuthAllowlistService`. |
| Build Pipeline → Firebase Hosting | Artefakt `build/web` jest publikowany na `pracownia-raglanu-4827` bez modyfikacji reguł `firestore.rules`. |

## STRIDE Threat Register

| Threat ID | Category | Component | Severity | Disposition | Mitigation Plan |
|-----------|----------|-----------|----------|-------------|-----------------|
| T-261226-aby-01 | Elevation of Privilege | `lib/ui/studio_shell.dart` / `firestore.rules` | low | mitigate | Usunięcie wyłącznie nadmiarowego przycisku UI; oba pozostałe wejścia w `AppBar` pozostają bramkowane `if (auth.isAdmin)`, a `firestore.rules` pozostaje nienaruszone (`git diff -- firestore.rules` pusty). |
| T-261226-aby-02 | Information Disclosure | Task 2 deploy command | high | mitigate | Polecenie wdrożenia nigdy nie wypisuje, nie loguje ani nie echo-uje wartości tokena środowiskowego; używa wyłącznie `--only hosting --non-interactive`. |
| T-261226-aby-SC | Tampering | npm/pip/cargo installs | high | accept | Plan nie dodaje żadnych nowych zależności npm/pub/pip/cargo; `npx -y firebase-tools@latest deploy --only hosting` jest już używanym poleceniem wdrożeniowym projektu z `.planning/STATE.md` i jest jawnie zlecone w ograniczeniach zadania. |
</threat_model>

<verification>
Po wykonaniu obu tasków potwierdź następujące niezmienniki z katalogu głównego repozytorium:
- `git grep -c "Lista uprawnionych kont" lib/ui/studio_shell.dart` → `[HEAD=2 EXPECT==2]` (oba globalne punkty wejścia w `AppBar` zachowane).
- `grep -c "pracownia-raglanu-db" build/web/firebase-config.json` → `[HEAD=2 EXPECT>=1]`.
- `git grep -n "onOpenAdminAllowlist" lib/ test/` → brak dopasowań (exit `1`) `[HEAD=5 EXPECT==0]`.
- `git grep -n "Zarządzaj listą kont" lib/ test/` → brak dopasowań (exit `1`) `[HEAD=1 EXPECT==0]`.
- `test -z "$(git diff -- firestore.rules)"` → exit `0`.
- `git status -s` → zmodyfikowane wyłącznie `lib/ui/tab_verifier_assistant.dart`, `lib/ui/studio_shell.dart` i `test/phase5_flows_test.dart` (brak commita, brak pusha, brak zmian w `_pickAndAnalyzePhoto` ani `firestore.rules`).
</verification>

<success_criteria>
- Nadmiarowy przycisk `'Zarządzaj listą kont'` oraz pole/parametr `onOpenAdminAllowlist` znikają z `TabVerifierAssistantView` i z wywołania w `StudioShell`.
- Oba globalne punkty wejścia `'Lista uprawnionych kont'` w `AppBar` działają i są potwierdzone testem widgetowym dla `auth.isAdmin == true`.
- `/opt/flutter/bin/flutter analyze` zwraca `0` problemów, `/opt/flutter/bin/flutter test` kończy się `All tests passed!`.
- Produkcja (`https://pracownia-raglanu-4827.web.app`) jest zaktualizowana wyłącznie przez `--only hosting`, zawiera `pracownia-raglanu-db` w `build/web/firebase-config.json` i zwraca `HTTP 200`.
- `git diff -- firestore.rules` jest pusty, a zmiany nie zostały zacommitowane ani wypchnięte do gita.
</success_criteria>

<output>
Utwórz `.planning/quick/261226-aby-usun-nadmiarowe-zarzadzanie-lista-kont-z/261226-aby-SUMMARY.md` po zakończeniu (bez `git commit` i bez `git push`).
</output>
