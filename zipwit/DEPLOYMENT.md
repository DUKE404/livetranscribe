# Wdrożenie

## Narzędzia

Flutter 3.50.4, JDK 21, Android SDK 36, Node z Playwright (tylko grafiki), Ruby z `bundle install` (tylko Fastlane).

## Podpis

Klucz wysyłki zostaje u Ciebie. Google trzyma właściwy klucz aplikacji (Play App Signing).

```
keytool -genkeypair -v -keystore ~/zipwit-upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
```

`android/key.properties` (ignorowany przez git):

```
storeFile=/pełna/ścieżka/zipwit-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Zapisz plik i hasła w menedżerze haseł. Zgubiony klucz wysyłki Google może zresetować, ale trwa to kilka dni.

## Konfiguracja produkcyjna

1. `config/prod.json`: AdMob, klucz licencyjny Play, e-mail wsparcia, adres strony.
2. Firebase: nowy projekt → Android `app.zipwit.game` → plik `google-services.json` do `android/app/src/prod/`. Włącz Analytics, Crashlytics i Remote Config. Wczytaj `firebase/remote_config.json` (Remote Config → ⋮ → Publish from file). W Analytics ustaw przechowywanie danych na 14 miesięcy.
3. `tool/release.sh --check` pokaże, czego brakuje.

## Strona

```
python3 site/build.py --release    # site/dist
```

Uzupełnij `site/config.json`: nazwa i adres dewelopera, e-mail, data, wydawca AdMob oraz **odciski SHA-256 klucza aplikacji** z Play Console → Integralność aplikacji (bez nich linki wyzwań otwierają przeglądarkę).

Hosting: Render → New → Static Site → to repozytorium, albo dowolny inny.

| Ustawienie | Wartość |
|---|---|
| Root Directory | `zipwit` |
| Build Command | `python3 site/build.py --release` |
| Publish Directory | `site/dist` |
| Rewrite | `/c/*` → `/c/index.html` |
| Header dla `/.well-known/assetlinks.json` | `Content-Type: application/json` |

Domyślny adres w projekcie to `zipwit.onrender.com`. **Nie jest jeszcze zajęty.** Jeśli usługa dostanie inny, zmień `SITE_HOST` w `config/*.json`, domyślną wartość w `lib/core/env.dart` i `site` w `site/config.json` przed budową aplikacji.

Google sprawdza `app-ads.txt` na domenie podanej w karcie sklepu. Własna domena jest pewniejsza niż subdomena hostingu.

## Wydanie

```
tool/release.sh                                   # podpisany .aab i .apk
bundle exec fastlane internal status:draft        # test wewnętrzny; po pierwszym zatwierdzeniu aplikacji bez status:draft
bundle exec fastlane listing                      # teksty i grafiki w 7 językach
bundle exec fastlane closed                       # test zamknięty
bundle exec fastlane production confirm:publish   # publicznie; przy aktualizacjach można dodać rollout:0.2
```

Pierwszy plik `.aab` Google każe wysłać ręcznie w Play Console. Potem działa Fastlane: `export PLAY_JSON_KEY=/ścieżka/klucz.json` (konto usługi z rolą „Release manager”).

## Aktualizacja

1. Zmień `version` w `pubspec.yaml`: `1.0.1+2`. Liczba po plusie musi rosnąć.
2. Jeśli zmienił się generator rund: podnieś `kGeneratorVersion` w `lib/core/rng.dart` (patrz `CLAUDE.md`).
3. Uzupełnij `fastlane/metadata/android/*/changelogs/default.txt`.
4. `flutter test`, potem kroki z „Wydanie”.
5. Zwiększaj zasięg 20% → 50% → 100%, jeśli w Android vitals odsetek awarii jest poniżej 1,09%.
6. Zachowaj `build/symbols` z każdej wersji, żeby czytać raporty awarii.

## Wycofanie

Play Console → Produkcja → Zatrzymaj wdrażanie. Nie da się wrócić do starszej wersji: trzeba wydać nową z wyższym numerem. Same reklamy wyłączysz od razu w Remote Config (`ads_enabled = false`).
