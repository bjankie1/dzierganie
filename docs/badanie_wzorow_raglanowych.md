# Inżynieria dziewiarska raglanu od góry — raport badawczy i standard „Zero Prucia”

> **Cel dokumentu:** Kompleksowa analiza błędów z rzeczywistych sesji projektowania wzorów (transkrypcja Gemini Notebook z 10–25 grudnia 2026 r.), matematyka konstrukcji raglanowej (sweter w okrążeniach, kardigan w rzędach, czapka raglanowa), fizyka dzianin i współczynniki kompensacji ściegów (`α_w`, `α_h`), algebra fazowania motywów oraz rekomendacja architektury narzędzia **Raglan Pattern Studio**.
>
> **Kontekst próbki bazowej:** Docelowa dzianina kardiganu w szachownicę `3×4` (3 oczka × 4 rzędy) wykonana na drutach `5 mm` z zestawu **Pro Lana Italy Wool 150** + **1× Mohair by Canard Brushed Lace**, po praniu ręcznym i suszeniu na płasko: **18 o. × 24 rz. = 10 × 10 cm** (`g_s = 1,80 o./cm`, `g_r = 2,40 rz./cm`, wymiar jednego kwadracika: `1,67 × 1,67 cm`).

---

## 1. Podsumowanie wykonawcze i audyt 8 porażek z Gemini Notebook

Konwersacja z ogólnym modelem językowym (LLM) ujawniła systemową słabość czysto probabilistycznego generowania wzorów dziewiarskich: model świetnie tłumaczy pojęcia ogólne, lecz **nie utrzymuje stanu arytmetycznego oczek, fazy modularnej wzoru ani fizycznej różnicy wysokości ściegów** między kolejnymi rzędami. Gdy rośnie kontekst rozmowy, następuje dryf liczników, regresja do skrótowych zapisów oraz generowanie porad spóźnionych względem postępu prac.

Poniższa tabela rozkłada na czynniki pierwsze **8 konkretnych porażek** odnotowanych w transkrypcji z 10–25 grudnia:

| # | Błąd / pułapka w transkrypcji | Przyczyna źródłowa (mechanizm) | Skutek liczbowy i konstrukcyjny | Twarda reguła zapobiegawcza (inwariant) |
|---|---|---|---|---|
| **1** | **„Komin” / sterczący dekolt i brak odjęcia zakładki plis** | Nabrano `85 o.` bez uwzględnienia, że dwie plisy po `8 o.` zachodzą na siebie (`N_overlap = 8 o.`). Następnie wykonano **16 rzędów** (`2` startowe + `10` skróconych + `2` domykające + `2` wyrównujące) **bez ani jednego dodawania `M1R/M1L`**. | Obwód efektywny spadł do `85 − 8 = 77 o.`, co daje `42,8 cm` nominalnie przy `18 o./10 cm` (lub `≈ 41,0 cm` przy nieco ciaśniejszym brzegu nabrania `~18,8 o./10 cm` — wymiar ciasnego golfa). `16` rzędów pionowo przy `24 rz./10 cm` to **`6,67 cm` pionowej rury**, która stoi jak stójka zamiast układać się po skosie na barkach. | **Reguła #1:** `N_cast_on = N_effective + N_band_overlap`. **Reguła #2:** **ZAKAZ** rzędów bez dodawań raglanowych w trakcie podnoszenia karku — każda przekraczana na prawej stronie (RS) linia raglanu dostaje `M1R` przed i `M1L` po. |
| **2** | **Rozjeżdżanie się szachownicy `3×4` w rzędach skróconych (GSR)** | Rzędy skrócone wykonywano już w trakcie rysowania motywu `3×4`. Ponieważ plecy przepracowują więcej rzędów niż rękawy i przody (np. `8 rz.` vs `6 rz.` vs `4 rz.`), poziome pasy bloków przestały się zgrywać między strefami. | Każdy kwadracik ma `1,67 cm` wysokości (`4 rz.`). Nawet różnica `2 rz.` daje uskok **`0,83 cm`** (połowa kwadratu), widoczny gołym okiem na skosach raglanowych przy obojczykach. | **Reguła #3:** Strefa GSR na karczku jest przerabiana w **dżerseju gładkim** (albo motyw startuje dopiero po domknięciu wszystkich DS). Przejście w motyw odbywa się wyłącznie w pełnym rzędzie RS, gdy `ΔR ≡ 0 (mod H_motif)`. |
| **3** | **Dziurki przy `M1R/M1L` vs supełek przy `kfb`** | Instrukcja użyła skrótu „dodaj oczko z nitki poprzecznej” bez kierunku nabrania i wyboru przerabianej nóżki, nie wyjaśniając geometrii skrętu „X” u podstawy oczka. | Podniesienie nitki i przerobienie jej bez skrętu tworzy otwartą pętlę (dziurkę jak narzut `yo`). Z kolei zamiana `M1` na `kfb` („2 oczka z 1”) zamyka dziurkę, lecz zostawia **poprzeczny supełek (garbik)** wzdłuż linii raglanu i zużywa jedno istniejące oczko (przesuwając rytm wzoru). | **Reguła #4:** Zawsze rozwijać definicję przy pierwszym wystąpieniu: **`M1R`** = lewy drut od tyłu → przerobić przez **przednią** nóżkę; **`M1L`** = lewy drut od przodu → przerobić przez **tylną** nóżkę. Skręt podstawy w kształt litery „X” zamyka światło oczka. |
| **4** | **Różna wysokość plisy francuskiej względem szachownicy** | Ścieg francuski (*garter*) ma wyższą kompresję pionową niż dżersej i szachownica (`α_h ≈ 1,18` po blokowaniu). Zintegrowana plisa przerabiana równolegle bez dodatkowych rzędów wyrównujących rośnie wolniej niż korpus. | Na każde `24 rz.` szachownicy (`10,0 cm`), `24 rz.` plisy francuskiej osiągają tylko **`8,47 cm`** (deficyt **`1,53 cm` ≈ `4,3 rz.`** na każde 10 cm!). Zmiana drutów na `-0,5 mm` dla zintegrowanej plisy podbija `α_h` do `~1,25–1,32`, pogłębiając deformację i ciągnąc przód w górę (efekt „falbanki” na szachownicy). | **Reguła #5:** Dla plisy zintegrowanej wstawiać **rzędy wyrównujące (short rows tylko na plisie)**: ok. **`4` dodatkowe rzędy (2 żeberka francuskie) co `22–24 rz.`** (`~10 cm`). **ZAKAZ** zmniejszania drutów na zintegrowanej plisie (cieńsze druty tylko przy plisie nabieranej osobno w proporcji ok. `3:4` lub `4:5`). |
| **5** | **Niezgodność fazy wzoru na łączeniach (pion i poziom)** | Brak kontroli arytmetyki modularnej przy dobieraniu liczby oczek na plecach, przodach i pod pachą (mostek `U`) oraz brak kontroli różnicy rzędów `ΔR` przed wejściem w motyw. | Na plecach parzysta liczba bloków daje asymetryczne boki (`3P…3L`). Pod pachą przypadkowa liczba oczek mostka `U` łączy dwa bloki `3P` + `3P` w pas **`6P`**, niszcząc falę `2W = 6 o.` i płynność wzoru pod pachą. | **Reguła #6:** Plecy startują od `(2m+1)·W` (np. `7 × 3 = 21 o.`), co gwarantuje symetrię względem środkowego kwadracika. Różnica rzędów spełnia `ΔR ≡ 0 (mod H_motif)`, a mostek pod pachą `U ≡ (p_B − p_A − 1) (mod 2W)` (albo bezszwowa pozorna ścieżka boczna dziergana ciągle, bez szycia). |
| **6** | **Regresja do skompresowanego zapisu w Rzędach 11–14** | W miarę wydłużania konwersacji LLM „oszczędzał tokeny” i wracał do zapisów `(3p, 3l) × 3` lub `(2P 2L)4`, mimo jawnej prośby o pełny, rozwinięty opis oczko po oczku. | Podczas przerabiania z żywych markerów i przy jednoczesnym pilnowaniu dodawań raglanowych skrócony zapis wymusza liczenie w pamięci, prowadzi do pomyłki o 1 powtórzenie i prucia całych rzędów. | **Reguła #7:** **Twardy zakaz skrótów nawiasowych** w trybie „Pełny zapis” — każda strefa (plisa, przód, rękaw, tył) wypisywana jest jako liniowy ciąg kroków rozdzielony pozycją markerów (`SM`) oraz podsumowaniem sum kontrolnych po każdej strefie i na końcu rzędu. |
| **7** | **Spóźnione przypisy na końcu rzędu (dziurka na guzik)** | Model generował tekst sekwencyjnie bez wcześniejszego zaplanowania harmonogramu w tabeli zdarzeń, więc dopiero w Rzędzie 10 dopisywał uwagę: „w Rzędzie 7 lub 9 warto było zrobić dziurkę na guzik”. | Konieczność prucia **1–3 pełnych rzędów** przez wszystkie 5 stref karczku (ponad `100–120 o.` na rząd), zamiast wykonania dziurki w planowanym momencie. | **Reguła #8:** Każdy rząd ma **blok *Pre-Flight* PRZED pierwszym oczkiem** oraz **listę zdarzeń specjalnych (dziurki, zmiana drutów, rzędy wyrównujące plisy, wejście w motyw)** ogłaszaną z wyprzedzeniem min. 1 rzędu i w tabeli harmonogramu na górze wzoru. |
| **8** | **Diagnostyka błędów (Rząd 27: `13 o.` zamiast `12 o.` na LP)** | Brak narzędzi diagnostycznych — przy wykryciu rozbieżności `+1 o.` model często sugerował bezrefleksyjne „spruj rząd” lub „zrób `k2tog` gdziekolwiek”, co niszczyło fazę szachownicy i pionową linię plisy. | Zniszczenie symetrii wzoru przez przypadkową redukcję lub niepotrzebne prucie całego rzędu, gdy błąd polegał np. na przesuniętym markerze z plisy (8→7 o. na plisie, 12→13 o. na przodzie) albo złapaniu rozwarstwionego włókna moheru. | **Reguła #9:** Zastosować **protokół „Detektyw błędów”** (sekcja 5.3): najpierw sprawdzić sumę sąsiedniej strefy (czy marker się przesunął), potem szukać narzutu/rozwarstwionej nitki moheru, a dopiero na końcu nadmiarowego `M1L/M1R` — z naprawą lokalną (*drop-down* / *k2tog* w niewidocznym miejscu lub cofnięcie markera). |

**Wniosek wykonawczy:** Żaden pojedynczy prompt nie zmusi czystego modelu językowego do bezbłędnej arytmetyki modularnej w długim projekcie. Jedyną niezawodną drogą jest **rozdzielenie odpowiedzialności**: deterministyczny silnik obliczeniowy (Python/JS) wylicza wszystkie liczby, fazy i sumy kontrolne, plik `SKILL.md` wymusza reguły UX „Zero Prucia”, a warstwa UI (2D/3D) pozwala zweryfikować geometrię przed nabraniem pierwszego oczka.

---

## 2. Matematyka i geometria raglanu od góry

Wszystkie wzory poniżej zakładają **próbkę po praniu i suszeniu na płasko**:
- `g_s` — gęstość oczek na 1 cm (np. `18 o. / 10 cm = 1,80 o./cm`)
- `g_r` — gęstość rzędów na 1 cm (np. `24 rz. / 10 cm = 2,40 rz./cm`)

### 2.1. Rozliczanie zakładki plis w kardiganie (`N_cast_on` vs `N_effective`)

W swetrze w okrążeniach liczba nabranych oczek odpowiada bezpośrednio obwodowi dekoltu: `N_cast_on = N_effective`. W kardiganie z dwiema plisami guzikowymi o szerokości `B` oczek każda (np. `B = 8 o.`), po zapięciu lewa i prawa plisa **nakładają się dokładnie na siebie** — jedna szerokość plisy znika z obwodu efektywnego:

```text
N_effective = round(C_neck × g_s)          (dla dekoltu bez zakładki)
N_cast_on   = N_effective + N_band_overlap (dla plisy zintegrowanej, gdzie N_band_overlap = B)
```

- **Plisa zintegrowana (przerabiana razem z korpusem):** na drutach leżą obie plisy (`2 × B` oczek), ale z obwodu odejmujemy **jedną** szerokość `B` (strefę zakładki). Przykład z transkrypcji:
  - Nabranie `85 o.` = `LP_pl(8) + LP(12) + RL1(1) + LR(10) + RL2(1) + Tył(21) + RL3(1) + PR(10) + RL4(1) + PP(12) + PP_pl(8)`.
  - Po zapięciu: `N_effective = 85 − 8 = 77 o.`
  - Rzeczywisty obwód przy `18 o./10 cm`: `77 / 1,80 = 42,78 cm` (przy lekko ściśniętym brzegu nabrania `~18,8 o./10 cm` spada do **`≈ 41,0 cm`**, czyli bardzo ciasno przy szyi dla osoby dorosłej!).
  - **Rekomendacja i docelowy preset silnika (`wife_turquoise_cardigan`):** Dla swobodnego okrągłego dekoltu damskiego kardiganu przyjmować `C_neck ≈ 46–50 cm`. W zweryfikowanym presecie `wife_turquoise_cardigan` w `engine/` nabieramy **`97 o.`** = `plisa 7+1 | PP 9 | pasek 3 | PR 15 | pasek 3 | Tył 21 | pasek 3 | LR 15 | pasek 3 | LP 9 | plisa 1+7`; po odjęciu zakładki jednej plisy (`7 o.`) zostaje dokładnie **`90 o.` efektywnych = `50,0 cm` przy `18 o./10 cm`!** (W tym wariancie GSR `R1–R6` z jednoczesnym `M1R/M1L` kończy się stanem `113 o.`, wyrównanie `R7–R8` → `121 o.`, wspólne wejście `R9` → `129 o.`).
- **Plisa nabierana osobno (po skończeniu korpusu):** `N_cast_on = N_effective` (bez `+B`), bo plisy dokłada się później z krawędzi brzegowej w proporcji ok. `3:4` lub `4:5` (zależnie od `α_h` ściegu plisy).

*(Uwaga dla przypadku dekoltu V-neck w kardiganie: na starcie przody mają po `1–4 o.` przy liniach raglanu i rosną od strony zapięcia co `2–6` rzędów przez `M1R/M1L`, aż osiągną szerokość pełnego przodu tuż nad mostkiem/pachą — wtedy zakładkę `B` dolicza się dopiero po osiągnięciu pełnej szerokości przodów, choć na starcie przy karku na drutach i tak mamy `2×B` oczek plis).*

### 2.2. Raglan klasyczny vs raglan złożony (*compound / asymetryczny*)

W **raglanie klasycznym** na każdym rzędzie dodawań (co `2 rz.`) dodaje się po `1 o.` z każdej strony 4 linii raglanu (`+8 o.` na pełny cykl: `+2` na tył, `+2` łącznie na przód, `+2` na lewy rękaw, `+2` na prawy rękaw). Stałe tempo powoduje jednak częstą pułapkę geometryczną: albo rękaw wychodzi za szeroki (worek pod pachą), albo przy wąskim dekolcie korpus rośnie za wolno i brakuje szerokości w biuście.

**Raglan złożony (*compound / asymetryczny*)** — stosowany m.in. w eleganckich swetrach z wąskim dekoltem i dopasowanym lub celowo balonowym szerokim rękawem (jak w beżowym swetrze użytkowniczki) — **rozdziela tempo dodawań dla korpusu i rękawów**:

```text
ΔS_body_needed   = (C_bust × g_s − 2 × U_underarm) − (N_back_0 + N_front_0)
ΔS_sleeve_needed = (C_bicep × g_s − U_underarm)     − N_sleeve_0
H_yoke_rows      = round(H_yoke_cm × g_r)
```

Aby jednocześnie osiągnąć docelowy biust i nie przeszerokie ramię w ramach tych samych `H_yoke_rows` rzędów, mamy **dwa różne sposoby** rozłożenia dodawań — wybór zależy od tego, czy chcemy **prostą**, czy celowo **zakrzywioną** linię raglanu:

1. **Wariant A — Raglan różnicowy prostoliniowy (równomierny rozkład cykliczny / algorytm Bresenhama — REKOMENDOWANY DOMYŚLNIE i wdrożony w `raglan_engine.py`):**
   - Zamiast dzielić karczek na 2 bloki o różnym nachyleniu, „odpoczynki” rękawów rozkładamy **równomiernie na całej wysokości karczku** w powtarzalnym cyklu (np. w turkusowym kardiganie są to rzędy `15, 23, 31, 39, 47`).
   - Ponieważ średnie tempo przyrostu jest stałe od szyi do pachy, **linia raglanu pozostaje prosta**, bez „kolanka” w połowie ramienia, a wzory geometryczne (np. szachownica `3×4` obok 3-oczkowego paska) układają się równo i architektonicznie.
2. **Wariant B — Fazowy *Compound Raglan* (2–3 bloki o różnym nachyleniu — celowo zakrzywiona linia *S-curve*):**
   - Podział karczku na 2 lub 3 bloki rzeczywiście **zmienia kąt i zakrzywia linię raglanu** (łagodny łuk *S-curve*).
   - Projektanci stosują go świadomie w **gładkich dzianinach z cienkiej włóczki**, gdy chcą upodobnić pachę do wszywanego rękawa (*set-in sleeve*) albo dopasować sweter do bardzo kwadratowych ramion / dużej różnicy biust–biceps.
   - **Kiedy go unikać:** jeśli zależy Ci na idealnie **prostej** linii ozdobnego paska raglanowego lub spójnej kratce szachownicy, lepiej wybrać **Wariant A** (rozkład równomierny).

**Przeliczony przykład liczbowy (próbka `18 o. × 24 rz. = 10 × 10 cm`, `g_s = 1,80`, `g_r = 2,40`):**
- Cel: wąski dekolt `44,4 cm` (`80 o.`), klatka piersiowa z luzem `104 cm` (`187 o.`), obwód rękawa pod pachą `36 cm` (`65 o.`), wysokość karczku `25 cm` (`60 rz.`), mostek pod pachą `U = 8 o.` z każdej strony (`16 o.` łącznie dla korpusu).
- Start (4 linie raglanowe po `2 o.`, łącznie `8 o.`):
  `Tył = 27 o.`, `Przód = 27 o.`, `LR = 9 o.`, `PR = 9 o.`, `Raglany = 8 o.` → suma = **`80 o.` (`44,4 cm`)**.
- W `60` rzędach karczku (`30` nieparzystych rzędów `RS`: `R1, R3, …, R59`):
  - **Korpus (przód i tył):** dodawanie **co `2 rz.` przez całe `60 rz.`** (`30` cykli × `+2 o.` na przód i `+2 o.` na tył) → `Przód = 27 + 60 = 87 o.`, `Tył = 27 + 60 = 87 o.`. Po dodaniu `2 × 8 o.` pod pachami: **`190 o.` (`105,6 cm`)**!
  - **Rękawy:** potrzebujemy `65 − 8 − 9 = +48 o.` na rękaw = `24` cykle dodawań (zamiast `30`, czyli **`6` odpoczynków rękawa**).
    - **Wariant A (prosta linia — domyślny w silniku):** wkładamy `1` odpoczynek rękawa równomiernie co `5.` cykl `RS` (tj. co `10` rzędów: **odpoczynek w `R9, R19, R29, R39, R49, R59`**). Stałe średnie nachylenie daje **`9 + 48 + 8 = 65 o.` (`36,1 cm`)** przy **prostej** linii raglanu (odchyłka od prostej `≤ 0,5` oczka ≈ `2,8 mm`).
    - **Wariant B (2 fazy *S-curve* — dla gładkiego dżerseju):** faza A (`R1–R36`, `18` cykli co `2 rz.` → `+36 o.`) + faza B (`R37–R60`, `6` cykli co `4 rz.` → `+12 o.`) = te same `65 o.` (`36,1 cm`), ale z celowym załamaniem/łukiem linii na wysokości `R36`.
- Zauważmy efekt: w klasycznym raglanie po `30` cyklach rękaw miałby aż `9 + 60 + 8 = 77 o.` (`42,8 cm` — o **`6,7 cm`** za szeroki!). Oba warianty usuwają ten nadmiar bez skracania karczku — w naszym projekcie z prostymi paskami i szachownicą wybieramy **Wariant A**. (W modelu z celowo szerokim/balonowym rękawem i wąskim przodem odwracamy proporcję: rękaw rośnie co `2 rz.`, a korpus ma równomiernie rozłożone odpoczynki.)

### 2.3. Anatomiczne podniesienie karku (GSR **z jednoczesnym** dodawaniem `M1R/M1L`)

Różnica wysokości między tyłem szyi a przednim zagłębieniem obojczykowym u dorosłej osoby wynosi typowo `2,5–5,0 cm` (na szachownicy `24 rz./10 cm`: `6–12 rz.`, przy czym dla zachowania fazy `H_motif = 4 rz.` wybieramy **`ΔR = 4 rz.` (`1,67 cm`, delikatne) lub `ΔR = 8 rz.` (`3,33 cm`, standardowe)**).

**Konwencja współrzędnych dla kardiganu (kluczowa dla poprawności stron):**
Patrząc na **prawą stronę dzianiny (RS)**:
- Początek rzędu RS (prawa krawędź w dłoniach, strona guzików w kardiganie damskim) = **Lewy Przód noszącej (`LP`)**
- Przebieg rzędu RS: `LP_pl → LP → RL1 → LR → RL2 → Tył → RL3 → PR → RL4 → PP → PP_pl`
- Koniec rzędu RS (strona dziurek w kardiganie damskim) = **Prawy Przód noszącej (`PP`)**
- W każdym przekraczanym punkcie raglanowym na RS: **`M1R`, `1 o. linii raglanu`, `M1L`**.

**Przeliczona i zweryfikowana tabela 8-rzędowego GSR (`R1–R8`, wejście w motyw na `R9`):**
Nabranie bazowe: **`85 o.`** = `LP_pl(8) | LP(12) | RL1(1) | LR(10) | RL2(1) | Tył(21) | RL3(1) | PR(10) | RL4(1) | PP(12) | PP_pl(8)`.
Wszystkie dodawania wykonujemy **wyłącznie na RS (`R1, R3, R5, R7`)**, bez trudnych skręcanych dodawań lewych `M1RP/M1LP` na WS.

| Rząd | Strona | Trasa i miejsce nawrotu (*double stitch*, DS) | Przekroczone linie raglanu | Dodane oczka | Suma po rzędzie |
|---|---|---|---|---|---|
| **R1** | RS | Pełny rząd: `LP_pl` → `PP_pl` (dżersej na korpusie/rękawach, francuski na plisach) | `RL1, RL2, RL3, RL4` | `LP+1, LR+2, Tył+2, PR+2, PP+1` (`+8`) | **`93 o.`** |
| **R2** | WS | Pełny rząd powrotny: `PP_pl` → `LP_pl` | brak | `0` | **`93 o.`** |
| **R3** | RS | `LP_pl` → `RL1, RL2, RL3` → `3 o.` w `PR` → **nawrót DS** | `RL1, RL2, RL3` | `LP+1, LR+2, Tył+2, PR+1` (`+6`) | **`99 o.`** |
| **R4** | WS | Od DS w `PR` → `RL3, RL2` → `3 o.` w `LR` → **nawrót DS** | brak | `0` | **`99 o.`** |
| **R5** | RS | Od DS w `LR` → `RL2, RL3` (przerób DS w `PR`) → `RL4` → `4 o.` w `PP` → **nawrót DS** | `RL2, RL3, RL4` | `LR+1, Tył+2, PR+2, PP+1` (`+6`) | **`105 o.`** |
| **R6** | WS | Od DS w `PP` → `RL4, RL3, RL2` (przerób DS w `LR`) → `RL1` → `4 o.` w `LP` → **nawrót DS** | brak | `0` | **`105 o.`** |
| **R7** | RS | Od DS w `LP` → `RL1, RL2, RL3, RL4` (przerób DS w `PP`) → koniec `PP_pl` *(opcja: 1. dziurka w `PP_pl`)* | `RL1, RL2, RL3, RL4` | `LP+1, LR+2, Tył+2, PR+2, PP+1` (`+8`) | **`113 o.`** |
| **R8** | WS | Pełny rząd powrotny: `PP_pl` → `LP_pl` (przerób DS w `LP`) | brak | `0` | **`113 o.`** |

**Weryfikacja stanu po `R8` (tuż przed `R9`):**
- Strefy: `LP_pl = 8`, `LP = 15 (+3)`, `RL1 = 1`, `LR = 17 (+7)`, `RL2 = 1`, `Tył = 29 (+8)`, `RL3 = 1`, `PR = 17 (+7)`, `RL4 = 1`, `PP = 15 (+3)`, `PP_pl = 8` → **`113 o.`** (idealna symetria lewo–prawo!).
- Liczba rzędów na zewnętrznych krawędziach: `Tył = 8 rz.`, `LP_pl = 4 rz.` (`R1, R2, R3, R8` = 2 żeberka francuskie), `PP_pl = 4 rz.` (`R1, R2, R7, R8` = 2 żeberka francuskie).
- **Kark podniesiony o `ΔR = 8 − 4 = 4 rz. = 1,67 cm`**, a `Tył` nadal jest idealnie symetryczny względem środka (`29 o. = 1L 3P 3L 3P 3L [3P] 3L 3P 3L 3P 1L`!). Dla podniesienia o `3,33 cm` (`ΔR = 8 rz. = 2 × H_motywu`) wstawiamy **2 dodatkowe pary nawrotów** między `R4` i `R5` (łącznie `12 rz.` na tyle, `4 rz.` na plisach).
- **Uwaga o wariancie `M1RP/M1LP` na WS:** Jeśli projekt wymaga dodawań także na WS (szybszy rozrost linii ukośnej na bardzo krótkim karczku), obowiązują definicje: **`M1RP`** = lewy drut od tyłu do przodu → przerobić na lewo przez przednią nóżkę; **`M1LP`** = lewy drut od przodu do tyłu → przerobić na lewo przez tylną nóżkę. Przy asymetrycznym początku rzędu na WS łatwo jednak o rozjechanie `LR` vs `PR` (o `1 o.`), dlatego standard „Zero Prucia” preferuje dodawania wyłącznie w rzędach RS.

### 2.4. Bezszwowy podział po karczku na 3 obwody, zwężanie rękawów i elementy wykończeniowe

**Konstrukcja bezszwowa (0 szwów konstrukcyjnych):** Sweter i kardigan raglanowy robione od góry do dołu **nie mają szwów bocznych ani wzdłużnych szwów rękawów**. Po zakończeniu karczku robótka rozdziela się na **3 osobne, bezszwowe obwody**:
1. **Korpus** — oczka rękawów przekładamy na nitkę pomocniczą / żyłkę, a przód i tył łączymy bezpośrednio na drucie przez nabranie oczek mostka pod każdą pachą (w swetrze w okrążeniach dziergamy w kółko; w kardiganie płasko tam i z powrotem z zachowaniem plis na brzegach).
2. **Lewy rękaw** — przekładamy odłożone oczka na drut z krótką żyłką (lub *magic loop*), dobieramy oczka z krawędzi mostka pod pachą i **łączymy w kółko** bez żadnego zszywania.
3. **Prawy rękaw** — analogicznie w kółko, w pełni bezszwowo.

#### A. Zwężanie rękawów (*sleeve tapering*)
Obliczamy redukcję od szerokości pod pachą (`N_arm_top`) do nadgarstka (`N_wrist`), rezerwując wysokość mankietu (`H_cuff`):

```text
ΔN_dec       = N_arm_top − N_wrist        (zaokrąglić do liczby parzystej)
k_cycles     = ΔN_dec / 2                 (liczba okrążeń ze zmniejszaniem: ssk, 1 o. pozornego szwu, k2tog)
step_rows    = floor((H_sleeve_cm − H_cuff_cm) × g_r / k_cycles)
```

- Przykład (`64 o.` po korekcie pachy → `36 o.` nad mankietem, `H_sleeve − H_cuff = 35 cm ≈ 84 rz.`): `k_cycles = (64 − 36) / 2 = 14`, `step_rows = floor(84 / 14) = 6 rz.`. Zatem: **odejmuj `2 o.` co `6.` okrążenie, `14` razy (`84 rz.`) → `36 o.`** (`20,0 cm` przy `18 o./10 cm`).
- Jeśli na rękawie idzie szachownica `3×4`, redukcje zawsze wypadają **na linii bezszwowej pozornej osi pod pachą**, nie naruszając środka zewnętrznego rękawa.

#### B. Opcjonalny podwójny wywijany mankiet (łączenia przy nadgarstku — 100% na drutach bez szycia)
**Ważne uściślenie:** Ta sekcja **nie dotyczy zszywania swetra ani rękawa**, lecz wyłącznie sytuacji z pytania użytkowniczki z 10 grudnia (`38 okrążeń` mankietu), gdy na końcu bezszwowego rękawa chcemy wywinąć **podwójną warstwę ściągacza do środka**. Standardowy pojedynczy mankiet po prostu zamykamy elastycznie bez żadnego składania ani łączenia.

Podwójny mankiet składa się na pół, więc jego widoczna wysokość to `H_finished = (N_rows / 2) / g_r_cuff`:

| Liczba rzędów łącznie | Gęstość rzędów mankietu (`g_r_cuff`) | Długość przed złożeniem | Gotowy podwójny mankiet (po złożeniu) | Typowe zastosowanie |
|---|---|---|---|---|
| **38 rz.** | `24 rz./10 cm` (druty główne `5 mm`) | `15,8 cm` | **`7,9 cm`** | Wysoki, otulający mankiet / dół kurtki |
| **38 rz.** | `26 rz./10 cm` (druty `4,5 mm` / ściągacz) | `14,6 cm` | **`7,3 cm`** | Klasyczny mankiet zimowego swetra |
| **38 rz.** | `30 rz./10 cm` (ciasne druty `4,0 mm`) | `12,7 cm` | **`6,3 cm`** | Zwarta, sztywniejsza listwa przy nadgarstku |

**Dwie metody połączenia podwójnego mankietu (z żywych oczek, bez sztywnego zgrubienia):**
1. **Metoda 1 — 100% bezszwowa na samych drutach (REKOMENDOWANA, zero igły i szycia):**
   - Po przerobieniu połowy docelowej wysokości (np. `19. okrążenia`) przerabiamy **1 okrążenie zagięcia** (*turning round*: same oczka lewe albo `(1 P, 1 zdj. bez przer. z nitką z przodu)`), które tworzy cienki, równy rant.
   - Przerabiamy drugą połowę (**`19 okrążeń`**), opcjonalnie na drutach `-0,5 mm`, aby warstwa wewnętrzna nie rozpychała wierzchniej.
   - Podwijamy ściągacz do wewnątrz, na cienką dodatkową żyłkę od spodu **nabieramy pętelki z 1. okrążenia ściągacza** i **łączymy obie warstwy na drutach** (przerabiając po 1 żywym oczku z przedniego drutu razem z 1 pętelką z tylnego drutu i od razu luźno zamykając — *3-needle bind-off* na lewej stronie lub przerobienie razem bez zamykania i elastyczne zamknięcie). Cały mankiet pozostaje w 100% bezszwowy i elastyczny!
2. **Metoda 2 — Opcjonalna z igłą dziewiarską (dla bardzo wąskich rękawów):**
   - Zamiast drugiego drutu w ciasnym obwodzie nadgarstka można podpiąć żywe oczka bezpośrednio z drutu do poprzecznych garbików 1. okrążenia ściągacza tą samą włóczką luźnym ściegiem okrętkowym (*whip stitch*). Zaleta to wygoda manewrowania w wąskiej rurce rękawa — zachowujemy brak wałka po zamknięciu oczek i pełną sprężystość.

#### C. Kieszenie typu „bomberka” (wrabiane w dolny ściągacz)
W kardiganach o kroju bomberki kieszeń naszywana odstaje i wypina dolny brzeg. Aby kieszeń układała się płasko:
- **Rozmiar i druty:** Klapkę/górną krawędź kieszeni i dolny ściągacz korpusu przerabiamy na drutach o **`0,5 mm` cieńszych** (np. `4,5 mm` zamiast `5,0 mm`). Dla zachowania estetyki ściągacza stosujemy proporcję oczek `α_w` (np. `3×2` lub `2×2`).
- **Styk z plisą:** Kieszeń zaczyna się **`2–3 o.` od wewnętrznej krawędzi plisy** (nigdy bezpośrednio na niej, bo grubość szwu wypaczy linię guzików!).
- **Integracja z dołem:** Na `~4–6 cm` przed dolnym ściągaczem korpusu odkładamy worki kieszeni (wewnętrzna warstwa wykonana dżersejem na cieńszych drutach `-0,5 mm`, aby kieszeń nie wypychała przodu), po czym **jednym rzędem łączącym przerabiamy razem** zewnętrzną ściankę kieszeni (lub ściągacz wlotu) ze ścianką wewnętrzną i bezpośrednio przechodzimy w dolny ściągacz korpusu (`bomber hem`). Alternatywa pionowa (kieszeń wpuszczana z przodu jak w bluzie): rozdzielamy przód pionowo w miejscu rozcięcia, dorabiamy listwę na `-0,5 mm` i łapiemy jej koniec *whip stitch* do brzegu plisy od lewej strony.

#### D. Asymetryczna stójka zapinana na bok jednym guzikiem
- **Geometria zakładki:** Zamiast klasycznej symetrycznej plisy na środku, krawędź lewego przodu (`LP`) zatrzymuje się przy dekolcie, a **prawy przód (`PP`)** lub osobno nabrana stójka zostaje przedłużona o zakładkę **`L_overlap ≈ 6–10 cm`** (`11–18 o.` przy `18 o./10 cm`), przekładając zapięcie w stronę lewego obojczyka.
- **Profilowanie GSR:** Najwyższy punkt podniesienia nadal leży pośrodku karku (`ΔR = 8 rz.`), natomiast na skosie asymetrycznej stójki nie wykonuje się podwójnego wywinięcia — górny rant stabilizuje brzeg podwójny (rurka *i-cord* na 2–3 oczka) lub ciasne zakończenie elastyczne.
- **Dziurka pozioma wzmacniana (*one-row buttonhole*):** Jeden masywny guzik (`Ø 22–28 mm`) wymaga **poziomej dziurki wykonanej w jednym rzędzie** na szerokość `Ø_guzika × g_s × 0,85` (np. dla `25 mm` przy `18 o./10 cm`: `2,5 × 1,80 × 0,85 ≈ 3,8 → 4 o.`), bo przy miękkiej dzianinie z moherem dziurka się rozciągnie o `~15%`.

### 2.5. Matematyka czapki raglanowej (4 kliny z gładkimi paskami)

Czapka raglanowa (zarówno **od dołu w górę / Bottom-Up**, jak i **od góry w dół / Top-Down**) przenosi dokładnie tę samą 4-strefową geometrię na denko głowy:

1. **Dobór obwodu z ujemnym luzem (*negative ease*):**
   Czapka musi przylegać do głowy — przyjmuje się **`5–10%` ujemnego luzu** (dla bardzo sprężystego `1×1` do `12–15%`, dla mniej rozciągliwej szachownicy lub podwójnego ryżu **`5–8%`**).
   ```text
   C_hat = C_head × (1 − ease_neg)        np. 56 cm × 0,93 ≈ 52,1 cm (7% luzu ujemnego)
   N_raw = C_hat × g_s
   ```
2. **Ściągacz pojedynczy lub podwójnie wywijany:**
   - Przerabiany na drutach **`−0,5` do `−1,0 mm`** względem głównego korpusu.
   - Pojedyncze wywinięcie: `1×` ok. `4–5 cm` (nierolujące).
   - Podwójnie wywijany ściągacz (*double-folded brim*, klasyk zimowy): **`10–14 cm` przed złożeniem** (`5–7 cm` po wywinięciu). Przy `2×2` lub `1×1` zapewnia doskonałą stabilizację uszu i nie wymaga podszywania.
3. **Geometria 4 klinów z gładkimi paskami:**
   Czapka dzieli się na **4 równe kliny (`W`)** rozdzielone **4 paskami raglanowymi (`R`, zwykle `1, 2 lub 3 o.` oczek prawych)**.
   ```text
   N_start = 4 × W + 4 × R
   ```
   - **Wariant Bottom-Up (klasyk):** redukcje co **`2.` okrążenie**, po `1 o.` przed i po każdym pasku (`SSK` po lewej / `K2tog` po prawej → **`−8 o.` na cykl redukcji**). Wariant szybszy na sam czubek: pod koniec redukcje w każdym okrążeniu.
   - **Wariant Top-Down (zaczynany od denka):** analogiczne dodawania **`M1R` przed i `M1L` po** pasku raglanowym (`+8 o.` na cykl) aż do osiągnięcia `N_start`.
4. **Warunek płynnego zamknięcia denka (`8–12 oczek`):**
   Aby 4 kliny zbiegły się czysto bez reszty oczek, przed ostatnim zaciągnięciem nitki liczba oczek powinna spełniać **`N_start ≡ N_end (mod 8)`**, gdzie `N_end ∈ {8, 12}` (dla `8 o.` to `4 × 2 o.` z każdego paska; dla `12 o.` — `4 × 3 o.` lub `4 × (1+2 o.)`, np. gdy `R = 2 o.` i w klinie zostaje `1 o.`).

| Próbka (`o./10 cm`) | `C_głowy` → `C_czapki` (~`−7%`) | `N_start` (`4W + 4R`, `R = 2 o.`) | Reszta `mod 8` | Liczba cykli `−8 o.` (co `2.` okr.) | Pozostaje oczek `N_end` | Wysokość denka (liczba rzędów) |
|---|---|---|---|---|---|---|
| `18 o./10 cm` (`5 mm`) | `52 cm` → `48,5 cm` | **`88 o.`** (`4×20 + 8`) | `0` | `10` | **`8 o.`** | `20 rz.` (`≈ 8,3 cm` przy `24 rz.`) |
| `18 o./10 cm` (`5 mm`) | `55 cm` → `51,2 cm` | **`92 o.`** (`4×21 + 8`) | `4` | `10` | **`12 o.`** | `20 rz.` (`≈ 8,3 cm` przy `24 rz.`) |
| `18 o./10 cm` (`5 mm`) | `57 cm` → `53,3 cm` | **`96 o.`** (`4×22 + 8`) | `0` | `11` | **`8 o.`** | `22 rz.` (`≈ 9,2 cm` przy `24 rz.`) |
| `20 o./10 cm` (`4 mm`) | `54 cm` → `50,0 cm` | **`100 o.`** (`4×23 + 8`) | `4` | `11` | **`12 o.`** | `22 rz.` (`≈ 7,9 cm` przy `28 rz.`) |
| `20 o./10 cm` (`4 mm`) | `56 cm` → `52,1 cm` | **`104 o.`** (`4×24 + 8`) | `0` | `12` | **`8 o.`** | `24 rz.` (`≈ 8,6 cm` przy `28 rz.`) |
| `20 o./10 cm` (`4 mm`) | `58 cm` → `54,0 cm` | **`108 o.`** (`4×25 + 8`) | `4` | `12` | **`12 o.`** | `24 rz.` (`≈ 8,6 cm` przy `28 rz.`) |
| `20 o./10 cm` (`4 mm`) | `60 cm` → `56,0 cm` | **`112 o.`** (`4×26 + 8`) | `0` | `13` | **`8 o.`** | `26 rz.` (`≈ 9,3 cm` przy `28 rz.`) |

*(Jeśli ostatnia faza daje `16 o.`, można wykonać jeszcze jedno okrążenie `K2tog` dookoła → `8 o.`, przepleść nitkę dwukrotnie przez pętelki i mocno ściągnąć).*

---

## 3. Fizyka dzianiny i kompensacja różnych ściegów

### 3.1. Definicja współczynników `α_w` i `α_h` (zgodna z kontraktem `engine/STITCH_CATALOG`)

Niech referencją będzie **baza próbki** (`g_s0` oczek/10 cm oraz `g_r0` rzędów/10 cm) po praniu i suszeniu na płasko, na tych samych drutach. Dla dowolnego ściegu `p` przyjmujemy konwencję silnika obliczeniowego (`raglan_engine.py` / `raglan_engine.js`):

```text
g_s_eff(p) = g_s0 / α_w(p)   (α_w < 1  →  ścieg węższy / draw-in; potrzeba WIĘCEJ oczek na 10 cm!)
g_r_eff(p) = g_r0 × α_h(p)   (α_h > 1  →  ścieg niższy pionowo; więcej rzędów na 10 cm, ciągnie w górę!)
```

> **Ważne rozróżnienie dla silnika obliczeniowego:** W presecie bazowym kardiganu użytkowniczka **bezpośrednio spróbkowała szachownicę `3×4`** (`18 o. × 24 rz. = 10 × 10 cm`), dlatego w `STITCH_CATALOG` zarówno `stockinette`, jak i `checkerboard` mają bazę `1,00 / 1,00` (względem samego gładkiego dżerseju szachownica wykazuje lekki *draw-in* ok. `α_w ≈ 0,96`), a współczynnik względny plisy francuskiej względem szachownicy to dokładnie **`α_h = 1,18`**.

### 3.2. Ilościowa tabela współczynników kompensacji (`α_w`, `α_h`)

Wartości poniżej odpowiadają **dokładnie** stałym z `engine/STITCH_CATALOG` dla dzianiny wełnianej po praniu ręcznym i suszeniu na płasko (*wet blocking*), na tej samej grubości drutów:

| ID (`engine/`) | Ścieg | `α_w` (`widthFactor`) | Narzut oczek (`1/α_w − 1`) | `α_h` (`heightFactor`) | Rzędów/10 cm (przy bazie `24 rz.`) | Zjawisko fizyczne i konsekwencja konstrukcyjna |
|---|---|---|---|---|---|---|
| `stockinette` | **Dżersej gładki** | **`1,00`** | `0,0%` | **`1,00`** | `24,0` | Punkt odniesienia; silne zwijanie brzegów wymaga plis lub ściągaczy. |
| `checkerboard` | **Szachownica `3×4`** | **`1,00`** | `0,0%` | **`1,00`** | `24,0` | Baza bezpośrednia próbki `18×24` (względem czystego dżerseju *draw-in* `~0,96`); tłumi zwijanie. |
| `single_moss` | **Ryż pojedynczy** | **`0,98`** | `+2,0%` | **`1,05`** | `25,2` | Ciągłe przejścia P↔L w każdym oczku i rzędzie — wyraźne skrócenie pionowe (`motifW=2, motifH=2`). |
| `double_moss` | **Ryż podwójny** | **`0,96`** | `+4,2%` | **`1,08`** | `25,9` | Stabilny fakturowo (*Truffle Sweater*), lekko zbity pionowo (`motifW=2, motifH=4`). |
| `cables` | **Warkocze 8-o.** | **`0,78`** | **`+28,2%`** | **`1,06`** | `25,4` | Silne zwężanie poziome! Przy `18 o.` baza efektywna rośnie do **`23,1 o./10 cm`** (`cableFlare` przy przejściu w ściągacz!). |
| `garter` | **Ścieg francuski** | **`0,95`** | `+5,3%` | **`1,18`** | **`28,3`** | **Kluczowa pułapka:** mocno zbity pionowo! Przy zblokowanym moherze `1,18` (`+4,3 rz./10 cm`), w ciasnej wełnie nawet `1,35–1,50`. Na drutach `-0,5 mm` rośnie do `1,25–1,32`! |
| `rib_1x1` | **Ściągacz `1×1`** | **`0,80`** | `+25,0%` | **`1,04`** | `25,0` | Maksymalna pamięć sprężysta w stanie spoczynku; na drutach `-0,5/−1 mm` jeszcze ciaśniejszy. |
| `rib_2x2` | **Ściągacz `2×2`** | **`0,76`** | `+31,6%` | **`1,04`** | `25,0` | Wyraźna harmonijka, bardzo gładkie układanie na biodrach i nadgarstkach. |
| `rib_3x2` | **Ściągacz `3×2`** | **`0,78`** | `+28,2%` | **`1,03`** | `24,7` | Bardziej płaski, stabilniejszy; świetny do kieszeni typu bomberka i szerokich listew. |
| *(Pomocniczo)* | **Patent (*brioche*)** | `~1,12` | `−10,7%` | `~0,73` | `17,5` | Odwrotny biegun fizyki: rośnie silnie w górę i na boki — wymaga mniej rzędów na 10 cm. |

#### Kompensacja plisy francuskiej w liczbach (`α_h = 1,18`)
Przy `g_r = 24 rz./10 cm` na szachownicy:
- Wysokość `24 rz.` szachownicy = `10,00 cm`
- Wysokość `24 rz.` plisy francuskiej (`α_h = 1,18`) = `24 / (24 × 1,18) × 10 = 8,47 cm`
- Deficyt pionowy = **`1,53 cm`** → potrzeba **`24 × (1,18 − 1) = 4,32 rz.` ≈ `4` dodatkowe rzędy (2 pełne żeberka francuskie)** na samej plisie (zawracane metodą GSR tuż za markerem plisy) co każde **`22–24 rz.`** korpusu (`~10 cm`).
- *Dlaczego zmiana drutów na `-0,5 mm` przy zintegrowanej plisie to błąd?* Jeśli plisa powstaje razem z korpusem na `4,5 mm`, a korpus na `5,0 mm`, `α_h` rośnie do `~1,25–1,32`, przez co deficyt skacze do **`6–8 rz.` na każde `10 cm`** — plisa zaczyna ściągać cały przód jak sznurek.

#### Przykład liczbowy ściągania warkoczy i kompensacji *cable flare* (`α_w = 0,78`)
Rozważmy panel przedni z 4 warkoczami 8-oczkowymi (**`32 o.`** strefy warkoczowej) na próbce `18 o./10 cm`:
- Jako dżersej: `32 / 1,80 = 17,78 cm`.
- Jako warkocz (`α_w = 0,78` → `g_s_eff = 18 / 0,78 = 23,08 o./10 cm = 2,31 o./cm`): `32 / 2,308 = 13,87 cm` → **strata szerokości `3,91 cm` na samym przodzie (`7,82 cm` na całym obwodzie!)**.
- **Kompensacja wejścia w warkocz:** Aby panel utrzymał docelową szerokość `17,78 cm`, należy narzucić **`round(32 / 0,78) = 41 o.`** (**`+9 o.`**, tj. **`+28,2%`** względem dżerseju!).
- **Kompensacja *cable flare* (rozszerzania na przejściu warkocz → ściągacz w top-down):** Gdy kończymy panel warkoczowy i przechodzimy w ściągacz `2×2` lub `1×1`, warkocz przestaje się skręcać i dzianina gwałtownie się rozlewa (*flares out*), tworząc falbanę nad ściągaczem. W ostatnim rzędzie przed ściągaczem **odejmujemy ok. `15–20%` oczek w obrębie każdego warkocza** (np. `k2tog` w środku każdego warkocza 8-o. = `−6 do −8 o.` na przykładzie `41 o.`), redukując nadmiar przed zmianą drutów na `-0,5 mm` lub `-1,0 mm`.

### 3.3. Analiza włóczek z kontekstu, blokowanie na mokro, „bloom” i superwash

| Projekt / zestaw włóczek | Skład i metraż bazowy | Gęstość liniowa wypadkowa (m / 100 g) | Próbka i druty | Zachowanie w praniu / noszeniu |
|---|---|---|---|---|
| **Oryginał Truffle Sweater** (1× KFO Heavy Merino + 2× KFO Soft Silk Mohair) | Merino 100% non-mulesed (`50 g / 125 m`) + 2× (70% kid moher RMS / 30% jedwab, `25 g / 225 m`) | **`160,7 m/100 g`** *(Bulky/Chunky)* | `13 o. × 20 rz.` na **`8 mm`** (podwójny ryż) | Lekka, puszysta dzianina o dużym halo; stabilna pionowo dzięki 2 nitkom moheru i sprężystej wełnie dziewiczej. |
| **Zestaw użytkowniczki** (1× Pro Lana Italy Wool 150 + 1× Mohair by Canard Brushed Lace) | 100% wełna dziewicza (`50 g / 150 m`) + (72% kid moher / 28% jedwab morwowy, `25 g / 210 m`) | **`221,1 m/100 g`** *(Worsted/Aran)* | `18 o. × 24 rz.` na **`5 mm`** (szachownica `3×4`) | Cieńsza aż o `~27%` masy liniowej! Stąd ogromny skok próbki: **`×1,385` oczek** i **`×1,200` rzędów** względem książki! |
| **Malabrigo Rios** *(100% Superwash Merino, 4-ply worsted)* | 100% merino superwash (`100 g / 192 m`) | **`192,0 m/100 g`** *(Worsted)* | `18–22 o.` na `4–5 mm` (bez moheru) | Brak łusek (powłoka polimerowa) → brak filcowania, ale **silne wydłużanie grawitacyjne!** |

**Zjawiska kluczowe przy normalizacji próbki:**
1. **Rozkwitanie moheru (*bloom / halo*):** Po kąpieli w letniej wodzie (z płynem do wełny / lanoliną) włoski kid moheru unoszą się i wypełniają światła między oczkami (zwłaszcza przy zestawieniu Pro Lana + Canard Brushed Lace). Dlatego **druty mogą wydawać się luźne na sucho**, lecz po wysuszeniu na płasko dzianina staje się mięsista, ciepła i wizualnie równa (`M1R/M1L` zyskują dodatkowy kamuflaż).
2. **Wełna dziewicza vs *superwash* (np. Malabrigo Rios):**
   - **Wełna dziewicza (*non-superwash*, np. Pro Lana, KFO):** naturalne łuski lekko zazębiają się podczas prania, stabilizując wymiary; sweter ma doskonałą pamięć kształtu (minimalny wzrost w noszeniu: typowo **`0–3%`**).
   - **Superwash (Malabrigo Rios):** proces chemiczny usuwa/pokrywa łuski, więc włókna swobodnie ślizgają się po sobie. Mokry kardigan lub długi sweter potrafi **wydłużyć się o `+5% do +12%`** po praniu (zwłaszcza na długości rękawów i tułowia!). **Reguła:** Dla *superwash* zawsze robimy większą próbkę (`15 × 15 cm`), suszymy ją podwieszoną/z lekkim obciążeniem (klamerki na dole imitujące ciężar swetra ok. `50–80 g`), a przy dzierganiu top-down zostawiamy **bufor `-2 do -4 cm`** przed ściągaczem!
3. **Wpływ ciężaru gotowej dzianiny:** Kardigan (`~550–850 g` z wełny + moher) ciąży pionowo na linii ramion znacznie mocniej niż `15-gramowa` próbka leżąca na stole. Z tego powodu realne `g_r` na gotowym, noszonym wyrobie bywa o `3–6%` mniejsze (rzędy się wydłużają) niż na leżącej próbce — nie wolno więc panikować, jeśli surowy korpus przed blokowaniem wydaje się odrobinę za krótki (ale też należy uważać z *superwash*, który potrafi urosnąć znacznie ponad normę).

---

## 4. Matematyka fazowania wzoru na łączeniach (pion i poziom)

Dla motywu okresowego o **szerokości bloku `W`**, **pełnym okresie poziomym `P = 2W`** (dla szachownicy `3×4`: `W = 3`, `P = 6`, sekwencja indeksów `0,1,2 = P`; `3,4,5 = L`) oraz **wysokości półcyklu `H_motif`** (np. `H_motif = 4 rz.` — zmiana P↔L co 4 rzędy, pełny okres pionowy `2H = 8 rz.`):

### 4.1. Fazowanie pionowe (strategia gładkiego rękawa i Rząd 9)

Warunek braku uskoków między strefami w momencie wejścia w motyw (lub ponownego połączenia):

```text
ΔR ≡ 0 (mod H_motif)
```

W kardiganie `18×24` z szachownicą `3×4`:
- **`H_motif = 4 rz.`** → każda różnica liczby rzędów między `Tyłem` a `LP/PP` po GSR **musi być wielokrotnością `4`** (`4 rz. = 1,67 cm` lub `8 rz. = 3,33 cm`).
- **Strategia gładkiego rękawa podczas GSR:** Przez pierwsze **`R1–R8`** (pełny cykl z sekcji 2.3) wszystkie strefy — w tym oba rękawy (`LR`, `PR`) — przerabiamy **w gładkim dżerseju** (plisy oczywiście ściegiem francuskim). Żadne kwadraty nie ulegają „przecięciu” w trakcie nawrotów DS.
- **Równoległy start w Rzędzie 9 (RS):** `Tył` ma dokładnie `8 rz. = 2 × H_motif`, plisy mają `4 rz. = 1 × H_motif` (`ΔR = 4 ≡ 0 mod 4`). Od **`R9`** cała dzianina (`LP, LR, Tył, PR, PP`) wchodzi synchronicznie w **1. rząd motywu `3×4`**!

### 4.2. Symetria pleców: warunek `(2m + 1)·W`

Aby na plecach szachownica wyglądała krawiecko i miała ten sam blok na obu brzegach przy liniach raglanowych:

```text
N_back_0 = (2m + 1) × W
```

Dla `W = 3` i `m = 3`: **`N_back_0 = 7 × 3 = 21 o.`** (`3L 3P 3L [3P] 3L 3P 3L`).
Co niesamowite — **przy równomiernych dodawaniach raglanowych (`+1 o.` po lewej i `+1 o.` po prawej na RS)** siatka pozostaje **wiecznie zakotwiczona na środkowym kwadracie `[3P]`**! Nie trzeba nic przesuwać:

| Liczba cykli RS | `N_back` | Rozkład bloków (patrząc od `RL2` do `RL3`) | Symetria osiowa |
|---|---|---|---|
| `0` (nabranie) | **`21 o.`** | `3L 3P 3L [3P] 3L 3P 3L` | Pełne kwadraty na brzegach |
| `1` | `23 o.` | `1P 3L 3P 3L [3P] 3L 3P 3L 1P` | Brzegi rosną symetrycznie |
| `3` | **`27 o.`** | `3P 3L 3P 3L [3P] 3L 3P 3L 3P` | Pełne kwadraty (odwrócony kolor) |
| **`4` (start `R9`!)** | **`29 o.`** | `1L 3P 3L 3P 3L [3P] 3L 3P 3L 3P 1L` | Idealna symetria osiowa |
| `6` | **`33 o.`** | `3L 3P 3L 3P 3L [3P] 3L 3P 3L 3P 3L` | Pełne kwadraty jak na starcie |

### 4.3. Fazowanie poziome pod pachą (równanie mostka `U` i fałszywy szew boczny)

Przy oddzielaniu rękawów łączymy koniec przodu (`A`) z początkiem tyłu (`B`) poprzez nabrane oczka mostka pod pachą (`U`). Oznaczmy fazę ostatniego oczka przodu przez `p_A ∈ {0, …, 2W−1}`, a fazę pierwszego oczka tyłu przez `p_B ∈ {0, …, 2W−1}`. Aby nie powstał podwójny blok `6P` albo ucięty kwadracik:

```text
(p_A + 1 + U) ≡ p_B (mod 2W)    ⟹    U ≡ (p_B − p_A − 1) (mod 2W)
```

**Dwa praktyczne przypadki dla `3×4` (`W = 3, 2W = 6`):**
1. **Przód kończy się na `3P` (`p_A = 2`), tył zaczyna się na `3P` (`p_B = 0`):**
   `U ≡ (0 − 2 − 1) = −3 ≡ 3 (mod 6)` → wybieramy **`U ∈ {3, 9, 15}` o.** (np. `9 o.` = `3L 3P 3L` → `…3P | 3L 3P 3L | 3P…`).
2. **Przód kończy się na `3P` (`p_A = 2`), tył zaczyna się na `3L` (`p_B = 3`):**
   `U ≡ (3 − 2 − 1) = 0 (mod 6)` → wybieramy **`U ∈ {6, 12}` o.** (np. `6 o.` = `3L 3P` → `…3P | 3L 3P | 3L…`).

**Wariant awaryjny / projektowy — bezszwowa pozorna ścieżka boczna (*faux seam*, zero szycia):**
Jeśli dopasowanie rozmiaru w biuście wymaga liczby `U` niepasującej do równania modularnego (np. `U = 7 o.` lub `8 o.` dla idealnego komfortu pod pachą), wstawiamy w środku mostka **`1–2 o.` prawe lub lewe jako stałą kolumnę dzierganą ciągle w dół korpusu** (bez żadnego szycia — to tylko wizualna pionowa linia). Taka pozorna ścieżka **rozprzęga fazę przodu i tyłu**, ukrywa niepełne krańce kwadratów pod pachą i dodatkowo stanowi doskonałą oś dla ewentualnego taliowania!

*(Identyczne równanie `mod 2W` obowiązuje na **rękawie przerabianym bezszwowo w okrążeniach**: `N_sleeve_loop = N_sleeve_sep + U + N_pickup_gap` powinno spełniać `N_sleeve_loop ≡ 0 (mod 2W)` — w przeciwnym razie w miejscu początku okrążenia pod pachą także wstawiamy `1 o.` bezszwowej pozornej ścieżki!)*

---

## 5. Standard pisania instrukcji „Zero Prucia” oraz detektyw błędów

### 5.1. Manifest 10 żelaznych reguł UX dziewiarskiego

1. **Zero kompresji zapisów:** W trybie „Pełny zapis” zakazane są formuły `(3p, 3l) × 3`, `(2P 2L)4`, „powtórz do markera”. Każdy blok jest rozpisany wprost, a sekwencje powtarzalne rozdziela czytelny separator `|`.
2. **Blok *Pre-Flight* przed rzędem:** Zanim padnie pierwsze oczko, podajemy: numer rzędu, stronę (`RS`/`WS`), rząd motywu (`m/4`), akcje specjalne (*czy jest dziurka? czy jest rząd wyrównujący plisę? czy zmieniamy druty?*) oraz **oczekiwaną liczbę oczek na starcie**.
3. **Zero spóźnionych przypisów:** Każde zdarzenie specjalne pojawia się w tabeli harmonogramu **na początku sekcji** oraz w *Pre-Flight* **co najmniej 1 rząd wcześniej** (np. zapowiedź dziurki z `R9` pojawia się już w stopce `R8`).
4. **Kontrola stanu po każdej strefie:** Po każdej linii raglanu / markerze (`SM`) wpisujemy bieżącą liczbę oczek w zakończonej strefie, np. `[LP: 13 o.]` — błąd wyłapujemy natychmiast, po 12 oczkach, zamiast po 120!
5. **Jawny opis nowych symboli przy pierwszym użyciu:** Pierwsze wystąpienie `M1R`, `M1L`, `DS`, `one-row buttonhole` czy `whip stitch` zawiera pełną, fizyczną instrukcję ruchu rąk i drutów (np. kierunek nabrania nitki + wybór nóżki).
6. **Jednoznaczne nazewnictwo stron i markerów:** `PM` (załóż marker), `SM` (przełóż marker), `M_pl` (marker plisy), `M_R1..M_R4` (linie raglanowe). Zawsze piszemy, czy dodawanie jest **przed**, czy **po** przełożeniu markera.
7. **Numeracja rzędów dwutorowa:** Dla motywów i plis podajemy oba liczniki: np. **`R9 (motyw 1/4, plisa: rz. 5 / nast. wyrównanie w R31)`**.
8. **Stopka weryfikacyjna każdego rzędu:** Łączna suma oczek po rzędzie oraz rozbicie na wszystkie strefy (`LP_pl + LP + R1 + LR + R2 + Tył + R3 + PR + R4 + PP + PP_pl = Suma`).
9. **Jeden format znaków:** `P` = prawe (albo `p`), `L` = lewe (albo `l`), konsekwentnie w całym dokumencie (bez mieszania małych i dużych liter na ten sam ścieg między rzędami!).
10. **Weryfikacja fazy i test rozciągania przed startem:** W sekcji „Zanim nabierzesz oczka” wymagane jest potwierdzenie `N_cast_on`, `N_effective`, `ease`, drutów głównych i mankietowych oraz zapasu włóczki (`+10–15%`).

### 5.2. Porównanie: Antywzorzec (styl LLM) vs Złoty Standard („Zero Prucia”)

**Antywzorzec (regresja jak w Rzędach 11–14 z transkrypcji):**
> Rz. 11 (RS): przerób plisę, potem `(3p, 3l)×2`, `M1R`, `1p`, `M1L`, rękaw w szachownicę... potem plecy `(3p, 3l)×4`, itd. do końca. Uwaga: w Rz. 9 warto było zrobić dziurkę na guzik!

**Złoty Standard („Zero Prucia” — dokładnie ten sam `R9`, RS, po `R8` = `113 o.`):**
> ### Rząd 9 — Strona PRAWA (RS) | Motyw `3×4`: **rząd 1/4** | Start: **`113 o.`**
> - **Pre-Flight:** **DZIURKA NA GUZIK #1** na końcu tego rzędu w `PP_pl` *(zapowiedziana już po R8!)*. Plisa: `rz. 5` (następne wyrównanie plis w **`R31`**, po 22 pełnych rzędach od `R8`). Dodajemy na wszystkich 4 liniach raglanu (`+8 o.` → koniec: **`121 o.`**).
> - **Plisa lewa `LP_pl` (8 o.):** 8 P, `SM` `[LP_pl: 8 o.]`
> - **Lewy Przód `LP` (15 o. → 16 o.):** 3 P, 3 L, 3 P, 3 L, 3 P, **`M1R`** *(lewy drut od tyłu → przerób przez przednią nóżkę)* `[LP: 16 o.]`
> - **Linia `RL1` (1 o.):** `SM`, 1 P, `SM` `[RL1: 1 o.]`
> - **Lewy Rękaw `LR` (17 o. → 19 o.):** **`M1L`** *(lewy drut od przodu → przerób przez tylną nóżkę)*, 1 L, 3 P, 3 L, 3 P, 3 L, 3 P, 1 L, **`M1R`** `[LR: 19 o.]`
> - **Linia `RL2` (1 o.):** `SM`, 1 P, `SM` `[RL2: 1 o.]`
> - **Tył (29 o. → 31 o.):** **`M1L`**, 1 L, 3 P, 3 L, 3 P, 3 L, **3 P** *(oś pleców)*, 3 L, 3 P, 3 L, 3 P, 1 L, **`M1R`** `[Tył: 31 o.]`
> - **Linia `RL3` (1 o.):** `SM`, 1 P, `SM` `[RL3: 1 o.]`
> - **Prawy Rękaw `PR` (17 o. → 19 o.):** **`M1L`**, 1 L, 3 P, 3 L, 3 P, 3 L, 3 P, 1 L, **`M1R`** `[PR: 19 o.]`
> - **Linia `RL4` (1 o.):** `SM`, 1 P, `SM` `[RL4: 1 o.]`
> - **Prawy Przód `PP` (15 o. → 16 o.):** **`M1L`**, 3 P, 3 L, 3 P, 3 L, 3 P `[PP: 16 o.]`
> - **Plisa prawa `PP_pl` (8 o.):** `SM`, 3 P, `yo`, `k2tog` *(dziurka prosta)*, 3 P `[PP_pl: 8 o.]` *(alternatywa pod duży guzik: 2 P, dziurka pozioma 3 o., 3 P)*
> - **Kontrola końca rzędu:** `8 + 16 + 1 + 19 + 1 + 31 + 1 + 19 + 1 + 16 + 8 =` **`121 o.`** ✅

*(Zauważmy: nawet dodając `1 P` czy `M1L/M1R`, osoba dziergająca nie musi wykonać w głowie ani jednego mnożenia!)*

### 5.3. Diagnostyka błędów — przypadek Rzędu 27 i macierz „Detektyw błędów”

**Studium przypadku z transkrypcji (Rząd 27): na lewym przodzie `LP` jest `13 o.` zamiast oczekiwanych `12 o.` (`+1 o.`).**
Zanim ruszymy jakiekolwiek oczko, wykonujemy 3 szybkie testy (30 sekund):
1. **Test markera plisy (najczęstszy!):** Policz sąsiednią `LP_pl`. Jeśli ma **`7 o.` zamiast `8 o.`** → marker przesunął się podczas przekładania. **Naprawa:** cofnąć marker o `1 o.` z powrotem (zero prucia!).
2. **Test środka motywu (moher / przypadkowy narzut):** Rozchyl lekko oczka na drucie i sprawdź, czy nie ma otwartej dziurki lub **rozwarstwionej nitki Mohair by Canard Brushed Lace**, która przy podniesieniu na `5 mm` udaje osobne oczko. **Naprawa:** jeśli to rozwarstwiona nitka → złączyć ją w jedno oczko z sąsiadem; jeśli przypadkowy narzut `yo` sprzed 1 rzędu → spuścić pętelkę (*drop stitch*) i delikatnie rozmasować luz na boki.
3. **Test linii raglanowej (`RL1`):** Sprawdź „X-y” u podstawy 2 ostatnich oczek przed markerem `RL1`. Jeśli widać dwa `M1R` obok siebie lub nadmiarowe `M1L` w złej strefie (np. weszło na przód zamiast na rękaw — wtedy `LR` ma **`−1 o.`**!), cofnij ostatnie oczka (*tinking*) do markera albo — gdy błąd jest już 2–3 rzędy niżej i niewidoczny — wykonaj jedno dyskretne `k2tog` tuż przy linii raglanu w następnym rzędzie RS (włączając je w kolor kwadratu).

**Kompletna macierz diagnostyczna dla rozbieżności na strefie:**

| Rozbieżność | Najbardziej prawdopodobne przyczyny | Test wizualny bez prucia | Bezpieczna naprawa lokalna (bez prucia całego rzędu) |
|---|---|---|---|
| **`+1 o.`** | (a) Przesunięty marker z sąsiedniej strefy (`−1` obok); (b) rozwarstwiona nitka moheru; (c) przypadkowy narzut `yo`; (d) nadmiarowe `M1R/M1L` albo `kfb` zamiast `k1`. | Sprawdź sumę sąsiednich stref; poszukaj okrągłej dziurki (`yo`), cienkiego włoska (split yarn) lub poprzecznego supełka (`kfb`). | (a) Przesuń marker; (b) połącz rozwarstwione nitki lub przekłuj szydełkiem; (c) spuść `yo` i rozprowadź luz; (d) `tinking` do linii raglanu albo ukryte `k2tog` przy brzegu strefy (tylko jeśli nie zaburzy motywu). |
| **`−1 o.`** | (a) Przesunięty marker (`+1` obok); (b) pominięte `M1R` lub `M1L`; (c) przypadkowe `k2tog` / zsunięte oczko. | Policz sąsiada; sprawdź, czy nie uciekło oczko (*dropped st*) tworząc drabinkę w dół; sprawdź parę „X” przy markerze raglanu. | (a) Cofnij marker; (b) podnieś nitkę poprzeczną z rzędu niżej szydełkiem lub wykonaj brakujące `M1R/M1L` w kolejnym rzędzie przy raglanu; (c) **natychmiast zabezpiecz** uciekające oczko agrafką/markerem i wciągnij szydełkiem do góry! |
| **`+2 o.`** | (a) Podwójnie wykonany rząd dodawań (dodane na WS i RS) albo oba `M1R+M1L` wykonane **po tej samej stronie markera** (`−2` obok? nie: `−1` w sąsiedniej?); (b) zapomniane `k2tog` przy dziurce guzikowej. | Zobacz, czy sąsiednia strefa ma `−2` lub `−1`; obejrzyj poprzednie 2 rzędy wzdłuż linii raglanu oraz rejon dziurki na guzik. | Cofnij marker lub — przy dodaniu na obu stronach jednego rzędu — zrób `2×` symetryczne `k2tog` przy raglanu (albo prucie tylko **1 ostatniego rzędu** *tinking* do `RL`). Przy dziurce: wykończ zamknięcie. |
| **`+4 o.` (lub wielokrotność)** | (a) Całkowicie zdublowany cykl dodawań na jednej strefie / nieodłożony rękaw; (b) podwójne nabranie na mostku lub warkocz/narzuty z błędem raportu; (c) błędnie postawiony marker między strefami (np. połączone 2 linie!). | Sprawdź łączną liczbę oczek **całego rzędu** (`Σ`). Jeśli `Σ` się zgadza, to błąd dotyczy **tylko podziału markerów**. Jeśli `Σ = +4`, sprawdź wszystkie 4 linie raglanu naraz. | Nigdy nie poprawiaj `+4 o.` przez „losowe `k2tog`” — zdeformuje to skos raglanowy i fazę szachownicy! **Jeśli `Σ` się zgadza:** rozmieść markery na nowo. **Jeśli `Σ = +4` z błędnego rzędu dodawań:** włóż **nitkę ratunkową (*lifeline*)** przed błędem i spruj do rzędu sprzed błędu (*frogging*). |

---

## 6. Rekomendacja architektury narzędzia **Raglan Pattern Studio**

Poniższa tabela zestawia trzy podejścia do generowania wzorów raglanowych i uzasadnia wybór **systemu hybrydowego**:

| Kryterium | Czysty LLM (np. Gemini / ChatGPT) | Arkusz kalkulacyjny (Excel / Sheets) | **System hybrydowy (rekomendowany)** |
|---|---|---|---|
| **Arytmetyka oczek i `mod 2W` / `mod H`** | ❌ Zawodna (dryf w długich sesjach, błędy ±1–4 o.) | ✅ 100% deterministyczna | ✅ **100% deterministyczna** (silnik Python/JS z testami jednostkowymi) |
| **Fizyka ściegów (`α_w`, `α_h`, GSR)** | ⚠️ Zna teorię, ale pomija w liczeniu rzędów | ⚠️ Możliwa, lecz trudna w konserwacji GSR i wariantów | ✅ **Modelowana wprost** (parametryzowane profile ściegów i włóczek) |
| **Pełny zapis „Zero Prucia” bez skrótów** | ❌ Regresja do `(3p,3l)×3` po ~10 rzędach | ❌ Słaby generator czytelnego języka naturalnego | ✅ **Generator szablonowy + `SKILL.md`** gwarantuje zero kompresji i brak spóźnionych przypisów |
| **Wizualizacja fazy / geometrii karczku** | ❌ Brak (tylko opis słowny / błędne ASCII) | ⚠️ Podstawowe wykresy komórkowe | ✅ **Studio WWW (2D siatka fazowania + 3D WebGL)** z interaktywnym podglądem |
| **Diagnostyka błędów w trakcie pracy** | ✅ Świetna w dialogu (jeśli zna dokładny stan!) | ❌ Brak warstwy konwersacyjnej | ✅ **Agent z kontekstem JSON stanu z silnika** (`SKILL.md` + macierz detektywa) |
| **Łatwość użycia przez dziewiarkę** | ✅ Niska bariera wejścia | ❌ Trudne na telefonie przy drutach | ✅ Jedno kliknięcie: suwaki parametrów + wydruk/PDF + tryb wiersz po wierszu |

**Rekomendowana architektura dla katalogu `raglan-studio/`:**
1. **`engine/` (deterministyczny silnik obliczeniowy):** Moduł bez halucynacji (Python +/lub JS) przyjmujący JSON (`próbka`, `rozmiar`, `typ_konstrukcji`, `ścieg`, `plisa`, `guziki`, `włóczka`), zwracający zweryfikowany plan rzędów, dokładne sumy strefowe, równania fazowania i ostrzeżenia inwariantowe (np. blokada generacji przy GSR bez `M1R/M1L` lub gdy `ΔR mod H ≠ 0`).
2. **`.agents/skills/raglan-pattern-studio/` (`SKILL.md` + `references/`):** Instrukcje dla agenta AI wymuszające użycie silnika zamiast liczenia w pamięci, reguły „Zero Prucia” (sekcja 5), oraz macierz szybkiej pomocy podczas dziergania (m.in. ten plik jako referencja).
3. **`web/` (interaktywne studio WWW):** Panel z suwakami próbki i wymiarów, podgląd **2D siatki szachownicy i mostka pod pachą** (kolorowane fazy `P/L` i oś symetrii), interaktywny model **3D WebGL** sylwetki (raglan klasyczny vs compound, długość GSR, czapka raglanowa), a także eksport gotowego wzoru linia po linii z checkboxami postępu.

---

## 7. Diagramy przepływu i decyzyjne (Mermaid)

### 7.1. Architektura hybrydowego systemu Raglan Pattern Studio

```mermaid
flowchart LR
    A["Wejście użytkowniczki (próbka 18×24, włóczka, luzy)"] --> B["Deterministyczny silnik obliczeniowy (engine)"]
    B --> C{"Walidator twardych inwariantów (α_w, α_h, GSR, mod)"}
    C -->|"Niezgodność (np. ΔR mod H ≠ 0)"| D["Korekta automatyczna (offset plisy, mostek U, faux seam)"]
    D --> B
    C -->|"PASS"| E["Struktura JSON (stany stref co rząd)"]
    E --> F["Generator tekstu Zero Prucia (SKILL.md + szablony)"]
    E --> G["Interaktywne Studio WWW (siatka 2D i podgląd 3D WebGL)"]
    F --> H["Gotowy wzór (Pre-Flight, bez skrótów, sumy kontrolne)"]
```

### 7.2. Algorytm synchronizacji GSR oraz fazowania pionowego i poziomego

```mermaid
flowchart TD
    S["Start: dobór N_effective z próbki po praniu"] --> P["Kardigan zintegrowany: N_cast_on = N_effective + B_overlap"]
    P --> B0["Symetria pleców: ustaw N_back_0 = (2m + 1) × W (np. 21 o.)"]
    B0 --> GSR["Wykonaj GSR (R1–R8) w dżerseju gładkim na rękawach i korpusie"]
    GSR --> INC{"Każda przekraczana linia raglanu na RS?"}
    INC -->|"Nie"| FIX1["BŁĄD: powstanie komin! Wymuś M1R przed i M1L po"]
    FIX1 --> GSR
    INC -->|"Tak"| PHV{"ΔR ≡ 0 (mod H_motif) (np. 8 − 4 = 4 rz.)?"}
    PHV -->|"Nie"| FIX2["Doprojektuj pary nawrotów DS do wielokrotności H"]
    FIX2 --> GSR
    PHV -->|"Tak"| R9["Rząd 9 (RS): jednoczesne wejście w motyw 3×4 + harmonogram plis (co 22–24 rz. +4 rz.)"]
    R9 --> SEP["Oddzielenie rękawów pod pachą: sprawdź U ≡ (p_B − p_A − 1) (mod 2W)"]
    SEP -->|"Pasuje"| OK["Mostek bezszwowy (np. U = 3 lub 9 o. dla P→P)"]
    SEP -->|"Wymagane inne U"| FS["Dodaj 1–2 o. bezszwowej ścieżki bocznej (bez szycia)"]
```

### 7.3. Drzewo decyzyjne „Detektyw błędów” (diagnostyka bez prucia)

```mermaid
flowchart TD
    E0["Wykryta rozbieżność oczek na strefie"] --> E1{"Sprawdź sumę sąsiednich stref (Σ_total)"}
    E1 -->|"Σ_total zgodne, obok jest −Δ"| M1["Błąd markera: cofnij marker bez prucia"]
    E1 -->|"Σ_total ≠ oczekiwanemu"| E2{"Jaka jest wielkość błędu?"}
    E2 -->|"+1 o."| P1["Szukaj rozwarstwionej nitki moheru, dziurki (yo) lub kfb"]
    P1 --> P1F["Rozwarstwienie: połącz | yo: spuść | M1 nadmiar: tinking lub ukryte k2tog"]
    E2 -->|"−1 o."| N1["Szukaj uciekającego oczka lub brakującego M1R/M1L"]
    N1 --> N1F["Ucieczka: wciągnij szydełkiem | brak M1: podnieś nitkę poprzeczną z dołu"]
    E2 -->|"+2 o."| P2["Sprawdź podwojone dodawania (WS+RS) lub dziurkę bez k2tog"]
    P2 --> P2F["Cofnij 1 rząd (tinking) lub symetryczne 2× k2tog przy linii raglanu"]
    E2 -->|"+4 o. lub więcej"| P4["Zdublowany cykl dodawań lub nieodłożony rękaw"]
    P4 --> P4F["Załóż nitkę ratunkową (lifeline) i spruj do rzędu sprzed błędu"]
```

---

## 8. Podsumowanie kluczowych parametrów referencyjnych

- **Próbka użytkowniczki (`3×4` na `5 mm`):** `18 o. × 24 rz. = 10 × 10 cm` (`1` kwadracik = `1,67 × 1,67 cm`; `g_s = 1,80 o./cm`, `g_r = 2,40 rz./cm`).
- **Zestaw włóczek:** Pro Lana Italy Wool 150 (`50 g / 150 m`) + Mohair by Canard Brushed Lace (`25 g / 210 m`) → wypadkowo `221,1 m/100 g` (vs oryginał Truffle Sweater `160,7 m/100 g`, `13 o. × 20 rz.` na `8 mm`).
- **Plisa francuska zintegrowana:** `α_h ≈ 1,18` → **`+4 rz.` wyrównujące co `22–24 rz.`** (`~10 cm`), bez zmniejszania drutów.
- **Konstrukcja po karczku i podwójny mankiet (`38 rz.`):** sweter od góry jest **bezszwowy** (3 obwody: korpus + 2 rękawy w kółko). Opcjonalny podwójny mankiet (`7,9 cm` przy `24 rz./10 cm`, `7,3 cm` przy `26 rz./10 cm`, `6,3 cm` przy `30 rz./10 cm`) łączymy **na drutach bez szycia** (lub igłą dziewiarską dla bardzo wąskich rękawów).
- **GSR „Zero Komina” (`R1–R8`):** nabranie `85 o.` (`77 o.` ef.) → po `R8`: `113 o.` (`Tył = 29 o.`, `ΔR = 4 rz. = 1,67 cm`), wejście w szachownicę od **`R9`**.
- **Czapka raglanowa:** luz ujemny **`5–10%`**, 4 kliny z gładkimi paskami (`R = 1–3 o.`), warunek czystego zamknięcia: `N_start ≡ 8` lub `12 (mod 8)`.
