# Stan projektu

Aktualizacja: 22.12.2026. **Aplikacja nie jest opublikowana.** Kod i materiały są gotowe, dalej potrzebne są konta właściciela (`OWNER_ACTIONS.md`).

## Gotowe

- 15 gier, tryby: wyzwanie dnia, szybka gra, Impossible, 1 na 1 na jednym telefonie, trening, wyzwanie dla znajomego (kod 8 znaków, link, karta 9:16 i 1:1)
- Brain Score 0–1000, rekordy, kalendarz, serie, osiągnięcia, statystyki
- AdMob, UMP, Play Billing, Firebase: kod gotowy, działa dopiero z identyfikatorami właściciela
- 7 języków, jasny i ciemny motyw, tryb dla osób nierozróżniających kolorów, mniej animacji
- Materiały sklepowe, strona, Fastlane, CI, generator 30 filmów

## Sprawdzone

| Co | Jak | Wynik |
|---|---|---|
| Logika, punktacja, limity reklam, zakupy | `flutter test`, sklep i reklamy zastąpione atrapami | przechodzi |
| Wszystkie gry od początku do końca | automat grający dobrze i źle | przechodzi |
| Układ ekranów | 7 języków, mały telefon, duży tekst, tablet | przechodzi |
| Działanie na Androidzie 11 | emulator, wersja release | patrz tabela niżej |
| Podpisany `.aab` i `.apk` | `tool/release.sh --preview`, klucz tymczasowy | buduje się |

@@DEVICE@@

## Niesprawdzone (brak kont lub sprzętu)

- Prawdziwy zakup, zwrot i płatność oczekująca w Google Play
- Wyświetlenie reklamy, także testowej, i formularza zgody: sieć środowiska blokuje serwery reklam
- Firebase: Analytics, Crashlytics, Remote Config
- Fastlane i wysyłka do Google Play
- App Links: wymagają działającej strony i klucza z Play App Signing
- Płynność, bateria i opóźnienie dotyku na prawdziwym telefonie (emulator działał bez akceleracji)
- Tłumaczenia: przygotował je model językowy, nie czytał ich native speaker

## Następny krok

1. Właściciel: sekcje A–C w `OWNER_ACTIONS.md`.
2. Uzupełnić `config/prod.json` i `site/config.json`, uruchomić `tool/release.sh --check`.
3. Test wewnętrzny, a po nim test zamknięty z 12 osobami przez 14 dni.
