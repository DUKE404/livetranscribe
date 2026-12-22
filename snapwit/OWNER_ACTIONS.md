# Co musisz zrobić Ty

Reszta jest gotowa. Kolejność ma znaczenie. Jednorazowy koszt: 25 USD.

## A. Dzień 1: konta (ok. 1 godziny)

- [ ] **Google Play Console**: [play.google.com/console/signup](https://play.google.com/console/signup), 25 USD, weryfikacja tożsamości i telefonu. Konto osobiste wymaga testu z 12 osobami przez 14 dni, firmowe nie. Google pokaże publicznie nazwę dewelopera, a przy zarabianiu także adres.
- [ ] **Profil płatności** w Play Console (konto bankowe i dane podatkowe).
- [ ] **AdMob**: [admob.google.com](https://admob.google.com), adres i dane do wypłat. Wypłata od 100 USD.
- [ ] **Firebase**: [console.firebase.google.com](https://console.firebase.google.com), plan bezpłatny Spark.
- [ ] Adres e-mail wsparcia. Będzie publiczny, więc najlepiej osobny.

## B. Dzień 1: klucze i identyfikatory (ok. 1 godziny)

- [ ] Klucz podpisujący i `android/key.properties` (`DEPLOYMENT.md` → Podpis). Zrób kopię w menedżerze haseł.
- [ ] `config/prod.json`: identyfikatory AdMob, `SUPPORT_EMAIL`, a po utworzeniu produktów `PLAY_LICENSE_KEY`.
- [ ] `google-services.json` w `android/app/src/prod/`.
- [ ] `site/config.json`: nazwa, adres, e-mail, data, wydawca AdMob, odciski klucza z Play Console.
- [ ] `tool/release.sh --check` nie zgłasza braków.

## C. Decyzje

- [ ] Zgoda na uruchomienie strony (Render, 0 USD) pod adresem `snapwit.onrender.com` albo na własną domenę (ok. 15 USD rocznie).
- [ ] Przeczytaj politykę prywatności i regulamin (`site/src`). Napisałem je na podstawie działania aplikacji, ale nie są poradą prawną.
- [ ] Sprawdź nazwę „Snapwit” w [EUIPO](https://euipo.europa.eu/eSearch/) i [USPTO](https://tmsearch.uspto.gov/).

## D. Play Console (ok. 2 godzin)

- [ ] Utwórz aplikację i wypełnij formularze, przepisując z `docs/PLAY_CONSOLE.md`.
- [ ] Utwórz dwa produkty z `store/products.json`.
- [ ] Wyślij ręcznie pierwszy `.aab` do testu wewnętrznego i przejdź listę z `docs/TESTERS.md` na swoim telefonie. **Zakupów, prawdziwych reklam i formularza zgody nie dało się sprawdzić bez Twoich kont.**
- [ ] AdMob → Prywatność i wiadomości: opublikuj wiadomość dla Europy i stanów USA.

## E. Dni 2–16: test zamknięty

- [ ] Co najmniej 12 osób zapisanych przez 14 dni (`docs/TESTERS.md`).
- [ ] Wniosek o dostęp do produkcji.

## F. Publikacja

- [ ] Twoja zgoda na wydanie publiczne: `bundle exec fastlane production confirm:publish`.
- [ ] Ustaw `playLive: true` w `site/config.json` i zbuduj stronę ponownie.
