# Phase 5: Wielowzorowość, Lista wzorów i automatyczny zapis w bazie - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-12-25
**Phase:** 05-wielowzorowosc-i-lista-wzorow
**Areas discussed:** Dostęp do zapisu wzorów (allowed_users vs zweryfikowane konto Google), Ochrona postępu rzędów przy zmianie parametrów lub presetu, Przejście gość → zalogowany oraz wylogowanie, Operacje i nawigacja na ekranie Lista wzorów

---

## Istniejący plan prototypu (`check_existing`)

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Kontynuuj dyskusję kontekstu (i przeplanuj fazę po uzgodnieniu zmian) | Wykorzystanie `05-CONTEXT.md` jako podstawy do korekty planu `05-01` | ✓ |
| Pokaż najpierw podsumowanie istniejącego planu i prototypu (05-01) | Przegląd dotychczasowej implementacji przed pytaniami | |
| Anuluj sesję dyskusji | Przerwanie sesji bez zapisu zmian | |

**User's choice:** (Recommended) Kontynuuj dyskusję kontekstu (i przeplanuj fazę po uzgodnieniu zmian)
**Notes:** Wybrano omówienie wszystkich 4 zaproponowanych szarych stref.

---

## Dostęp do zapisu wzorów (`allowed_users` vs zweryfikowane konto Google)

### Pytanie 1a: Kto powinien mieć prawo zapisywać i przeglądać własne wzory na ekranie „Lista wzorów”?

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Zostaw zapis wzorów za białą listą `allowed_users` | Spójne z `PAT-05` i `PROJECT.md`, zero zmian w zaudytowanych regułach `firestore.rules` (5/5) | ✓ |
| Otwórz zapis własnych wzorów dla każdego zweryfikowanego konta Google | `allowed_users` zostaje tylko dla Asystenta AI Gemini (wymaga zmiany i ponownego audytu `firestore.rules`) | |

**User's choice:** (Recommended) Zostaw zapis wzorów za białą listą `allowed_users`
**Notes:** Reguły `firestore.rules` pozostają bez zmian.

### Pytanie 1b: Co powinien widzieć zalogowany użytkownik Google, którego konta nie ma jeszcze na białej liście `allowed_users`?

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Zostaw obecną kartę i doprecyzuj tekst w zakładce Projekt | Komunikat z e-mailem użytkownika, „Sprawdź ponownie”, „Wróć do aktualnego wzoru” | |
| Rozszerz kartę o przycisk „Wyloguj / zmień konto” oraz info o pracy bez zapisu | Dodatkowa akcja wylogowania | |
| Zostaw obecny widok całkowicie bez zmian | Jak w prototypie `05-01` | |
| Odpowiedź własna (tekstowa) | „Nie wiem co jest obecnie, ale taki użytkownik powinien zobaczyć jedynie informację, że nie dostępu i może do mnie napisać maila - zostaw mój adres” | ✓ |

**User's choice:** Odpowiedź tekstowa doprecyzowana dwoma pytaniami kontrolnymi:
1. „użytkownik bez dostępu nie może jedynie zapisać ani odczytać nic z bazy”
2. „zostaw oba - mój email i wyloguj”
**Notes:** W widoku braku dostępu pokazujemy adres `bartosz.jankiewicz@gmail.com` oraz przycisk **„Wyloguj”** (obok możliwości powrotu do aktualnego wzoru / ponownego sprawdzenia). Użytkownik zachowuje dostęp do kalkulatora, 3D/2D, instrukcji i weryfikatora w pamięci RAM.

---

## Ochrona postępu rzędów przy zmianie parametrów lub presetu

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Pokaż dialog przy kliknięciu presetu | Wybór: utwórz nowy wzór / zastąp bieżący i wyzeruj postęp / anuluj | |
| Zawsze traktuj wybór presetu jak tworzenie nowego wzoru | Bez nadpisywania bieżącego wzoru | |
| Zastąp bieżący wzór w miejscu bez pytania (ale wyzeruj postęp rzędów) | Ciche nadpisanie | |
| Odpowiedź własna (tekstowa) | Usunięcie gotowych projektów startowych, pełny auto-save, historia zmian jako osobna faza, dialog klon vs zerowanie postępu | ✓ |

**User's choice:**
1. „nie potrzebuję gotowych projektów startowych. W bazie ma się znaleźć jedynie obecny wzór Małgosi, od którego zaczął się projekt.”
2. „wszystkie zmiany powinny się zapisywać automatycznie - bez dodatkowego przycisku zapisz. Jednocześnie powinna być historia zmian. Możliwość wycofania zmian i poruszania się po historii będzie zrealizowana w osobnej fazie projektu.”
3. „Zmiana parametrów dla rozpoczętego projektu powoduje wygenerowanie nowego projektu (klon i zmiana zostanie nałożona na kopii) albo wyzerowanie postępu. Możesz się wówczas spytać użytkownika, którą opcję wybiera.”
**Notes:** Historia zmian z możliwością cofania trafiła do `Deferred Ideas`. Ręczny baner zapisu z `patterns_list_view.dart` do usunięcia.

---

## Przejście `gość → zalogowany` oraz wylogowanie

### Pytanie 3a: Logowanie z edytowanym szkicem gościa (na konto mające już zapisane wzory)

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Zapytaj w dialogu | „Zapisać bieżący szkic jako nowy wzór” czy „Odrzucić szkic i otworzyć ostatni wzór z konta” | ✓ |
| Zawsze otwórz ostatni wzór z konta | Zmiany gościa służą tylko do przeliczania w pamięci | |
| Zawsze automatycznie zapisz edytowany szkic gościa jako nowy wzór | Jak w prototypie `_bootstrapUserPatterns` | |

**User's choice:** (Recommended) Zapytaj w dialogu: „Zapisać bieżący szkic jako nowy wzór” czy „Odrzucić szkic i otwórz ostatni wzór z konta”

### Pytanie 3b: Zachowanie po kliknięciu „Wyloguj”

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Zresetuj ekran w pamięci do domyślnego wzoru startowego z `0` odhaczonych rzędów | Ochrona prywatności na wspólnym urządzeniu | ✓ |
| Zostaw ostatnio oglądany wzór na ekranie w pamięci RAM jako niezapisany szkic gościa | Zachowanie ostatniego widoku | |

**User's choice:** (Recommended) Zresetuj ekran w pamięci do domyślnego wzoru startowego z `0` odhaczonych rzędów (ochrona prywatności na wspólnym urządzeniu)

---

## Operacje i nawigacja na ekranie „Lista wzorów”

### Pytanie 4a: Okno „+ Nowy wzór” bez gotowych projektów startowych

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Tylko nazwa wzoru + wybór typu wyrobu + „Kopia bieżącego wzoru” | Kardigan / Sweter w okrążeniach / Czapka z neutralnymi parametrami domyślnymi | ✓ |
| Tylko pole nazwy wzoru | Zawsze startuje z domyślnymi parametrami kardiganu | |

**User's choice:** (Recommended) Tylko nazwa wzoru + wybór typu wyrobu (Kardigan / Sweter w okrążeniach / Czapka) z neutralnymi parametrami domyślnymi oraz opcja „Kopia bieżącego wzoru”

### Pytanie 4b: Akcja „Duplikuj” na karcie wzoru

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Otwórz od razu dialog nazwy kopii, utwórz z postępem `0%` i od razu ją otwórz | Domyślna nazwa `... (kopia)` | ✓ |
| Utwórz kopię z wyzerowanym postępem (`0%`) i zostań na Liście wzorów | Jak w prototypie `05-01` | |
| Pozwól w dialogu duplikacji wybrać też, czy skopiować postęp rzędów | Opcja zachowania postępu | |

**User's choice:** (Recommended) Otwórz od razu dialog nazwy kopii (domyślnie „... (kopia)”), utwórz kopię z wyzerowanym postępem rzędów (`0%`) i od razu ją otwórz

### Pytanie 4c: Docelowa zakładka po kliknięciu „Otwórz” (i auto-otwarciu ostatniego wzoru na starcie)

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Jeśli wzór rozpoczęty (`> 0`) — otwórz „Instrukcja”; jeśli `0` — „Projekt” | Przejście do właściwej zakładki | |
| Zawsze otwieraj zakładkę „Projekt” niezależnie od postępu | Jak w prototypie `05-01` | |
| Odpowiedź własna (tekstowa) | „Jeśli został rozpoczęty otwórz zakładkę instrukcję i przenieś się do pierwszego nierozpoczętego rzędu, w innym wypadku otwórz zakładkę Projekt” | ✓ |

**User's choice:** Jeśli został rozpoczęty, otwórz zakładkę **Instrukcja** i przenieś się do **pierwszego nieukończonego rzędu**; w innym wypadku otwórz zakładkę **Projekt**.

### Pytanie 4d: Wyszukiwanie/filtrowanie i stan po usunięciu ostatniego wzoru

| Option | Description | Selected |
|--------|-------------|----------|
| (Recommended) Prosta lista posortowana od ostatniej zmiany, pusty stan z „+ Utwórz pierwszy wzór” | Bez wyszukiwarki i filtrów | ✓ |
| Dodaj pasek wyszukiwania po nazwie i filtr typu wyrobu | Wszystkie / Kardigan / Sweter / Czapka | |

**User's choice:** (Recommended) Prosta lista posortowana od ostatniej zmiany (bez wyszukiwarki/filtrów), a po usunięciu ostatniego wzoru pusta lista z przyciskiem „+ Utwórz pierwszy wzór”

---

## the agent's Discretion

- Dobór neutralnych wartości domyślnych wymiarów/próbki dla pustego Swetra w okrążeniach i Czapki w oknie „+ Nowy wzór”.
- Techniczny mechanizm płynnego przewijania listy rzędów do pierwszego nieukończonego rzędu w `TabStepsView`.
- Dokładne brzmienie etykiet przycisków i pomocniczych tekstów w nowych dialogach potwierdzenia.

## Deferred Ideas

- Historia zmian wzoru z możliwością wycofywania zmian i poruszania się po historii — osobna faza projektu.
