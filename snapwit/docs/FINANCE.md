# Model finansowy

**Wszystkie dane wejściowe to założenia, nie pomiary.** Aplikacja nie ma jeszcze użytkowników. Plik generuje `python3 tool/finance.py`; po miesiącu działania podmień założenia na dane z AdMob, Play Console i Firebase.

Kwoty przed podatkiem dochodowym. Kurs 3.60 PLN/USD (założenie). Prowizja Google Play 15% od zakupów. Prowizja AdMob jest już odjęta w eCPM.

## Założenia

| | pesymistyczny | bazowy | optymistyczny |
|---|---:|---:|---:|
| Udział krajów Tier 1 / 2 / 3 | 10% / 30% / 60% | 30% / 35% / 35% | 50% / 30% / 20% |
| Korekta eCPM (nowa aplikacja, sezon) | ×0.70 | ×0.85 | ×1.00 |
| Fill rate | 80% | 90% | 95% |
| Pełnoekranowe na DAU dziennie | 0.5 | 0.9 | 1.4 |
| Z nagrodą na DAU dziennie | 0.1 | 0.2 | 0.4 |
| Banery na DAU dziennie | 1.5 | 2.5 | 3.5 |
| Retencja D1 / D7 / D30 | 18.0% / 3.5% / 0.8% | 25.0% / 7.0% / 2.0% | 32.0% / 12.0% / 5.0% |
| Aktywne dni na instalację (180 dni) | 2.3 | 3.8 | 7.8 |
| Instalacje kończące się zakupem | 0.15% | 0.40% | 1.00% |
| Średnia cena zakupu bez VAT | 2.40 USD | 3.40 USD | 4.00 USD |

eCPM przed korektą (USD, Tier 1 / 2 / 3): interstitial 8.00 / 3.00 / 1.00; rewarded 18.00 / 7.00 / 2.00; banner 0.80 / 0.25 / 0.08. Poziom zgodny z dolną częścią widełek z blogów branżowych (źródła w `RESEARCH.md`).

## Scenariusz pesymistyczny

| DAU | Potrzebne instalacje / mies. | Reklamy USD | Zakupy USD | Koszty USD | Wynik USD / mies. | Wynik PLN / mies. | ARPDAU USD |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 1 310 | 3 | 4 | 1.25 | 6 | **22** | 0.0024 |
| 1 000 | 13 099 | 33 | 40 | 1.25 | 72 | **259** | 0.0024 |
| 5 000 | 65 494 | 165 | 200 | 1.25 | 364 | **1 311** | 0.0024 |
| 10 000 | 130 988 | 330 | 401 | 1.25 | 730 | **2 627** | 0.0024 |
| 50 000 | 654 940 | 1 650 | 2 004 | 11.25 | 3 643 | **13 115** | 0.0024 |
| 100 000 | 1 309 879 | 3 300 | 4 008 | 11.25 | 7 297 | **26 270** | 0.0024 |

## Scenariusz bazowy

| DAU | Potrzebne instalacje / mies. | Reklamy USD | Zakupy USD | Koszty USD | Wynik USD / mies. | Wynik PLN / mies. | ARPDAU USD |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 780 | 14 | 9 | 1.25 | 22 | **78** | 0.0076 |
| 1 000 | 7 801 | 138 | 90 | 1.25 | 227 | **817** | 0.0076 |
| 5 000 | 39 006 | 691 | 451 | 1.25 | 1 140 | **4 105** | 0.0076 |
| 10 000 | 78 012 | 1 381 | 902 | 1.25 | 2 282 | **8 215** | 0.0076 |
| 50 000 | 390 060 | 6 907 | 4 509 | 11.25 | 11 404 | **41 056** | 0.0076 |
| 100 000 | 780 121 | 13 813 | 9 018 | 11.25 | 22 820 | **82 152** | 0.0076 |

## Scenariusz optymistyczny

| DAU | Potrzebne instalacje / mies. | Reklamy USD | Zakupy USD | Koszty USD | Wynik USD / mies. | Wynik PLN / mies. | ARPDAU USD |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 100 | 384 | 38 | 13 | 1.25 | 50 | **181** | 0.0171 |
| 1 000 | 3 842 | 384 | 131 | 1.25 | 513 | **1 847** | 0.0171 |
| 5 000 | 19 209 | 1 918 | 653 | 1.25 | 2 570 | **9 251** | 0.0171 |
| 10 000 | 38 417 | 3 836 | 1 306 | 1.25 | 5 141 | **18 506** | 0.0171 |
| 50 000 | 192 086 | 19 178 | 6 531 | 11.25 | 25 698 | **92 513** | 0.0171 |
| 100 000 | 384 171 | 38 357 | 13 062 | 11.25 | 51 407 | **185 066** | 0.0171 |

## Ile DAU trzeba do celu

| Cel | pesymistyczny | bazowy | optymistyczny |
|---|---:|---:|---:|
| 1 000 PLN / mies. | 3 818 DAU (50 011 instalacji / mies.) | 1 223 DAU (9 541 instalacji / mies.) | 543 DAU (2 086 instalacji / mies.) |
| 10 000 PLN / mies. | 38 025 DAU (498 082 instalacji / mies.) | 12 173 DAU (94 964 instalacji / mies.) | 5 405 DAU (20 764 instalacji / mies.) |

## Wnioski

- Koszty stałe są pomijalne. O wyniku decydują instalacje i retencja, nie infrastruktura.
- Przy małym ruchu wynik jest wrażliwy na kraj użytkownika: ta sama reklama w Tier 1 daje około 8 razy tyle co w Tier 3.
- Retencja działa podwójnie: podnosi DAU z tej samej liczby instalacji i liczbę reklam na instalację. Dlatego limity reklam są łagodne (min. 4 gry i 180 s).
- Jednorazowe opłaty: konto Google Play 25 USD. Domena własna jest opcjonalna (ok. 15 USD rocznie, ujęta w kosztach).
- Model nie zakłada płatnego pozyskiwania użytkowników. Przy tych przychodach na instalację kampanie płatne byłyby stratne w scenariuszu pesymistycznym i bazowym.
