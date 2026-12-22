# Google Play Console: gotowe odpowiedzi

Otwórz obok Play Console i przepisuj. Nazwy pól mogą się nieznacznie różnić.

## Utworzenie aplikacji

| Pole | Wartość |
|---|---|
| Nazwa | Snapwit: Quick Brain Games |
| Język domyślny | English (United States) |
| Typ | Gra |
| Płatność | Bezpłatna (nie da się potem zmienić na płatną) |
| Application ID | `app.snapwit.game` |
| Kategoria | Gry → Logiczne (Puzzle) |
| Tagi | Brain games, Puzzle, Casual |
| Strona | adres strony z `site/config.json` |
| Polityka prywatności | `<strona>/privacy` |

## Treść aplikacji

**Dostęp do aplikacji:** wszystkie funkcje dostępne bez logowania.

**Reklamy:** tak, zawiera reklamy.

**Grupa docelowa:** 16–17 i 18+. Na pytanie, czy aplikacja może nieumyślnie przyciągać dzieci: nie. Grafika jest geometryczna, bez postaci. Dzięki temu nie obowiązuje polityka Families. Nie zaznaczaj młodszych grup: aplikacja używa reklam spersonalizowanych i nie jest do tego przygotowana.

**Klasyfikacja treści (IARC):** gra; przemoc, strach, seks, wulgaryzmy, używki, hazard: nie. Interakcja użytkowników i udostępnianie lokalizacji: nie. Zakupy cyfrowe: tak. Spodziewany wynik: PEGI 3 / Everyone.

**Zdrowie:** aplikacja nie ma funkcji zdrowotnych. **Finanse, wiadomości, instytucje publiczne:** nie.

**Identyfikator reklamowy:** tak, do reklam i analityki.

## Bezpieczeństwo danych

Czy zbiera lub udostępnia dane: tak. Szyfrowanie w transmisji: tak. Konta: brak. Prośba o usunięcie danych: tak, przez e-mail na stronie pomocy.

| Typ danych | Zbierane | Udostępniane | Obowiązkowe | Cele |
|---|---|---|---|---|
| Przybliżona lokalizacja (z IP) | tak | tak (AdMob) | tak | reklamy, analityka |
| Identyfikatory urządzenia lub inne | tak | tak (AdMob) | tak | reklamy, analityka, zapobieganie oszustwom |
| Interakcje w aplikacji | tak | tak (AdMob: reklamy) | nie, można wyłączyć | analityka, reklamy |
| Historia zakupów | tak | nie | nie | analityka |
| Dzienniki awarii | tak | nie | nie | analityka (stabilność) |
| Diagnostyka | tak | tak (AdMob) | nie | analityka, reklamy |

Dane przetwarzane tylko na urządzeniu (wyniki, ustawienia) się nie liczą. Przed wysłaniem porównaj z aktualnymi opisami Google dla [AdMob](https://developers.google.com/admob/android/privacy/play-data-disclosure) i [Firebase](https://firebase.google.com/docs/android/play-data-disclosure).

## Produkty

Zarabianie → Produkty jednorazowe. Dane i tłumaczenia: `store/products.json`. Identyfikatory muszą być identyczne, bo są wpisane w aplikacji.

| ID | Cena wyjściowa | Uwaga |
|---|---|---|
| `premium_lifetime` | 4,99 USD | hipoteza do testu |
| `remove_ads` | 2,99 USD | hipoteza do testu |

Po utworzeniu ustaw stan na aktywny. Skopiuj klucz z **Zarabianie → Konfiguracja → Licencjonowanie** do `config/prod.json` jako `PLAY_LICENSE_KEY`.

## Tłumaczenia

Teksty w 7 językach wysyła `fastlane listing` z katalogu `fastlane/metadata/android`.
