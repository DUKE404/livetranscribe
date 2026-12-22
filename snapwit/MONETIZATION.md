# Zarabianie

Model i progi: `docs/FINANCE.md` (same założenia, liczone skryptem `tool/finance.py`).

## Reklamy

| Format | Gdzie | Zasady w kodzie |
|---|---|---|
| Baner adaptacyjny | Trening, Postępy | nigdy w grze ani na stronie głównej |
| Pełnoekranowa | Po zamknięciu ekranu wyniku | nie w pierwszej sesji, min. 4 gry i 180 s od poprzedniej reklamy pełnoekranowej (także z nagrodą) |
| Z nagrodą | Na wyraźne kliknięcie | dodatkowa próba Impossible, 60 minut Premium, dodatkowe wyzwanie dnia, kolor akcentu. Nagroda dopiero po potwierdzeniu z SDK |

Limity zmienisz bez aktualizacji w Remote Config (`firebase/remote_config.json`). Aplikacja przycina je do bezpiecznych zakresów.

**Nigdy nie klikaj własnych reklam i nie proś o to innych.** Grozi to trwałym zamknięciem AdMob. Wersja `dev` używa wyłącznie testowych identyfikatorów Google, a `tool/release.sh` odrzuca je w wersji produkcyjnej.

### Konfiguracja AdMob

1. [admob.google.com](https://admob.google.com) → Aplikacje → Dodaj → Android → `app.snapwit.game`.
2. Utwórz jednostki: Banner, Interstitial, Rewarded. Wpisz identyfikatory do `config/prod.json`.
3. Prywatność i wiadomości → opublikuj wiadomość **European regulations** (z opcją odmowy) oraz US states. Bez tego w EOG nie będzie reklam.
4. Ustawienia → Urządzenia testowe → dodaj swój telefon, **zanim** zainstalujesz wersję produkcyjną.
5. Blokowanie → maksymalna klasyfikacja PG, wyłącz kategorie: hazard, randki, treści seksualne, „get rich quick”.
6. Wydawca (`pub-…`) → `admobPublisherId` w `site/config.json`. Strona sama utworzy `app-ads.txt`.
7. Po publikacji połącz aplikację w AdMob z jej kartą w Google Play.

## Zakupy

| SKU | Cena | Co daje |
|---|---|---|
| `premium_lifetime` | 4,99 USD | brak reklam, Impossible bez limitu, własne miksy i maraton, wszystkie kolory, pełna historia i statystyki |
| `remove_ads` | 2,99 USD | brak banerów i reklam między grami; reklamy z nagrodą zostają dobrowolne |

Obsłużone: ceny lokalne, przywracanie, płatności oczekujące, potwierdzenie zakupu (Google zwraca pieniądze po 3 dniach bez potwierdzenia), zwroty i odebrane zakupy, brak sieci. Podpis zakupu jest sprawdzany na urządzeniu.

## Co mierzyć

Zdarzenia w Firebase Analytics:

| Pytanie | Gdzie |
|---|---|
| DAU, MAU, D1/D7/D30, długość sesji | Firebase → Retention, Engagement |
| Pierwsza gra ukończona | `first_game_done` / `first_open` |
| Popularność i trudność gier | `game_finished` (game, mode, score) |
| Przychód z reklam | `ad_paid` (format, value, currency), a do rozliczeń zawsze AdMob |
| Reklamy z nagrodą | `reward_result` (placement, result) |
| Konwersja Premium | `premium_viewed` → `purchase_start` → `purchase_done` |
| Polecanie | `result_shared`, `challenge_opened` |
| ARPDAU | (AdMob + Play) / DAU |
| Stabilność | Crashlytics; Play Console → Android vitals |

Dane z EOG obejmują tylko osoby, które wyraziły zgodę, więc liczby bezwzględne z Play Console będą wyższe.

## Pierwsze eksperymenty

1. Cena Premium: 3,99 / 4,99 / 5,99 USD.
2. `interstitial_min_games`: 4 kontra 6. Rozstrzyga przychód na użytkownika po 30 dniach, nie przychód z jednego dnia.
3. `impossible_free_attempts`: 3 kontra 5.
