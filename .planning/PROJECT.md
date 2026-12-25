# Pracownia Raglanu 3D — PROJECT.md

## Wizja projektu
Samodzielna aplikacja internetowa **Flutter Web / PWA** dla **Małgosi** (bez konieczności korzystania z Antigravity), hostowana na klasycznym **Firebase Hosting** w projekcie **`pracownia-raglanu-4827`**. Łączy:
1. **Deterministyczny silnik matematyczny** (port 1:1 z `raglan-studio/engine/raglan_engine.py` do Dart) — eliminuje błędy arytmetyki LLM, rozjeżdżanie wzoru w rzędach skróconych, „komin” na dekolcie i spóźnione przypisy.
2. **Interaktywną wizualizację 3D i schemat krawiecki 2D** — podgląd proporcji swetra, kardiganu lub czapki raglanowej (łącznie z opcją porównania prostej linii cyklicznej Bresenhama z 2-fazowym łukiem *S-curve*).
3. **Instrukcję krok po kroku („Zero Prucia”)** — 100% rozwinięty zapis po polsku bez skrótów typu `(3p, 3l) × 3`, z alertami na górze każdego rzędu i synchronizacją postępu w chmurze.
4. **Weryfikator oczek i Detektywa błędów** — diagnoza rozbieżności (np. `+1 o.` na lewym przodzie, przesunięty marker) z naprawą bez prucia.
5. **Asystenta AI Gemini (Firebase AI Logic)** — odczyt wzorów/etykiet włóczek ze zdjęć oraz czat dziewiarski zasilany kontekstem bieżącego projektu, zabezpieczony **logowaniem Google i białą listą kont (`allowed_users`)** z konta administratora (`bartosz.jankiewicz@gmail.com`).

## Kluczowe decyzje architektoniczne
- **Projekt GCP/Firebase:** `pracownia-raglanu-4827` (`[BYOP Mode]`, klasyczny Firebase Hosting `.web.app`).
- **Platforma:** responsywny Flutter Web / PWA (telefon, tablet, desktop) z instalacją na ekranie głównym.
- **Model dostępu:** kalkulator, 3D, 2D, instrukcje i weryfikator działają natychmiast bez ściany logowania; zapis projektów w Firestore i wywołania Gemini AI (`firebase_ai`) wymagają logowania Google oraz obecności na zatwierdzonej liście (`bartosz.jankiewicz@gmail.com` lub `allowed_users/{emailLower}`).
- **Konstrukcja dziewiarska:** bezszwowy podział po karczku na 3 obwody (1 korpus + 2 rękawy w okrążeniach); domyślnie prosta linia raglanu (równomierny rozkład cykliczny Bresenhama) z opcjonalnym przełącznikiem `curvedCompound` (*S-curve*); opcjonalny podwójny mankiet łączony bezszwowo na drutach (0 szycia).
- **Wersja modelu LLM:** `gemini-4-hydrogen` (z fallbackiem `gemini-3.8-flash`) przez `FirebaseAI.googleAI()` (wewnętrznie powiązane z `FirebaseAuth` domyślnej aplikacji).
